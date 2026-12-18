--[[
"Mạng lưới Về Làng": what a group of players shares (multiplayer-plan.md §3).
Each player plays in their own world; these RPCs keep the group's sums on the server:
  vl_board      {group_id, keys[]}            -> {week, quests{key: {total, by{user: n}, names{user: name}}}, claims[]}
  vl_contribute {group_id, key, amount}       -> {total, mine}      (members only, rate-capped)
  vl_claim      {group_id, key, step}         -> {ok}               (each player once per step)
  vl_gift_send  {to, item, count}             -> {ok, left}         (friends only, daily cap)
  vl_gift_take  {}                            -> {gifts[]}          (and they are gone)
  vl_help_share {to, item, count}             -> {ok}               (a crop a friend helped grow; daily cap)
  vl_fish_report{group_id, grams}             -> {total}            (the fishing contest)
  vl_fish_board {}                            -> {groups[]}
Quest goals and rewards live in the game (NetworkDB); the server only sums, caps and remembers.
]]
local nk = require("nakama")

local SYSTEM = "00000000-0000-0000-0000-000000000000"
local PROGRESS = "vl_progress"
local CLAIMS = "vl_claims"
local CAPS = "vl_caps"
local GIFTS = "vl_gifts"
local FISH_BOARD = "vl_fish_contest"
local PER_CALL = 100       -- at most this much in one contribution
local PER_DAY = 300        -- per player, per quest, per real day
local GIFTS_PER_DAY = 5    -- gift parcels a player may send a day
local SHARES_PER_DAY = 40  -- crop shares a player may send helpers a day
local SHARE_MAX_COUNT = 3
local GIFT_MAX_COUNT = 99
local FISH_MAX_GRAMS = 50000 -- one report (a whole catch) can't weigh more

pcall(nk.leaderboard_create, FISH_BOARD, true, "desc", "incr", "", {})

local function decode(payload)
  if payload == nil or payload == "" then return {} end
  local ok, v = pcall(nk.json_decode, payload)
  if not ok or type(v) ~= "table" then error({"bad payload", 3}) end
  return v
end

local function week_now()
  local secs = math.floor(nk.time() / 1000)
  return math.floor((secs + 3 * 86400) / 604800) -- weeks start on Monday
end

local function day_now()
  return math.floor(nk.time() / 1000 / 86400)
end

-- Only this week's quests ("w<week>:<id>") and the long projects ("proj:<id>") take contributions.
local function key_open(key)
  if type(key) ~= "string" or #key > 64 then return false end
  local w = key:match("^w(%d+):[%w_]+$")
  if w then return tonumber(w) == week_now() end
  return key:match("^proj:[%w_]+$") ~= nil
end

local function is_member(user_id, group_id)
  if type(group_id) ~= "string" or group_id == "" then return false end
  local groups = nk.user_groups_list(user_id, 100, nil, nil)
  for _, g in ipairs(groups or {}) do
    if g.group.id == group_id and g.state <= 2 then return true end
  end
  return false
end

local function read_one(collection, key, user_id)
  local objs = nk.storage_read({{collection = collection, key = key, user_id = user_id}})
  if #objs == 0 then return nil, nil end
  return objs[1].value, objs[1].version
end

-- Read-modify-write with the storage version, retried if someone else wrote in between.
local function update(collection, key, user_id, fn, read_perm)
  for _ = 1, 8 do
    local value, version = read_one(collection, key, user_id)
    local new = fn(value or {})
    local ok = pcall(nk.storage_write, {{collection = collection, key = key, user_id = user_id,
      value = new, version = version or "*", permission_read = read_perm or 0, permission_write = 0}})
    if ok then return new end
  end
  error({"busy, try again", 10})
end

local function board(context, payload)
  local p = decode(payload)
  if not is_member(context.user_id, p.group_id) then error({"not in this group", 7}) end
  local out = {week = week_now(), quests = {}, claims = {}}
  local reads = {}
  for _, key in ipairs(p.keys or {}) do
    if type(key) == "string" and #key <= 64 then
      table.insert(reads, {collection = PROGRESS, key = p.group_id .. ":" .. key, user_id = SYSTEM})
      table.insert(reads, {collection = CLAIMS, key = p.group_id .. ":" .. key, user_id = context.user_id})
    end
  end
  if #reads > 0 then
    for _, o in ipairs(nk.storage_read(reads)) do
      local key = o.key:sub(#p.group_id + 2)
      if o.collection == PROGRESS then
        out.quests[key] = o.value
      else
        out.claims[key] = o.value.steps or {}
      end
    end
  end
  return nk.json_encode(out)
end

local function contribute(context, payload)
  local p = decode(payload)
  local amount = math.floor(tonumber(p.amount) or 0)
  if not is_member(context.user_id, p.group_id) then error({"not in this group", 7}) end
  if not key_open(p.key) then error({"this quest is not open", 9}) end
  if amount < 1 or amount > PER_CALL then error({"amount out of range", 3}) end
  local today = day_now()
  update(CAPS, p.group_id .. ":" .. p.key, context.user_id, function(v)
    local used = (v.day == today) and (v.used or 0) or 0
    if used + amount > PER_DAY then error({"daily limit reached", 8}) end
    return {day = today, used = used + amount}
  end)
  local name = context.username or ""
  local result = update(PROGRESS, p.group_id .. ":" .. p.key, SYSTEM, function(v)
    v.total = (v.total or 0) + amount
    v.by = v.by or {}
    v.names = v.names or {}
    v.by[context.user_id] = (v.by[context.user_id] or 0) + amount
    v.names[context.user_id] = name
    return v
  end)
  return nk.json_encode({total = result.total, mine = result.by[context.user_id]})
end

local function claim(context, payload)
  local p = decode(payload)
  local step = math.floor(tonumber(p.step) or -1)
  if not is_member(context.user_id, p.group_id) then error({"not in this group", 7}) end
  if type(p.key) ~= "string" or #p.key > 64 or step < 0 or step > 9 then error({"bad claim", 3}) end
  local fresh = false
  update(CLAIMS, p.group_id .. ":" .. p.key, context.user_id, function(v)
    v.steps = v.steps or {}
    for _, s in ipairs(v.steps) do
      if s == step then fresh = false return v end
    end
    table.insert(v.steps, step)
    fresh = true
    return v
  end, 1)
  return nk.json_encode({ok = fresh})
end

local function are_friends(a, b)
  local friends = nk.friends_list(a, 1000, 0, nil) -- state 0: mutual friends
  for _, f in ipairs(friends or {}) do
    if f.user.user_id == b then return true end
  end
  return false
end

-- The name a parcel is signed with: the player's display name (their ERP name), else username.
local function sender_name(context)
  local users = nk.users_get_id({context.user_id})
  if users[1] ~= nil and users[1].display_name ~= nil and users[1].display_name ~= "" then
    return users[1].display_name
  end
  return context.username or ""
end

local function post(to, from, item, count)
  update(GIFTS, "inbox", to, function(v)
    v.gifts = v.gifts or {}
    table.insert(v.gifts, {from = from, item = item, count = count})
    return v
  end)
end

local function check_item(item)
  if type(item) ~= "string" or #item > 40 or not item:match("^[%w_]+$") then error({"bad item", 3}) end
end

local function gift_send(context, payload)
  local p = decode(payload)
  local count = math.floor(tonumber(p.count) or 0)
  check_item(p.item)
  if count < 1 or count > GIFT_MAX_COUNT then error({"bad count", 3}) end
  if type(p.to) ~= "string" or not are_friends(context.user_id, p.to) then error({"not friends", 7}) end
  local today = day_now()
  local sent = update(CAPS, "gifts", context.user_id, function(v)
    local used = (v.day == today) and (v.used or 0) or 0
    if used >= GIFTS_PER_DAY then error({"daily limit reached", 8}) end
    return {day = today, used = used + 1}
  end)
  post(p.to, sender_name(context), p.item, count)
  return nk.json_encode({ok = true, left = GIFTS_PER_DAY - sent.used})
end

-- A host thanks the friend who sowed or watered a crop with a share of it (no friendship needed:
-- a code was enough to come and help). Capped a day, so it cannot become a free item pump.
local function help_share(context, payload)
  local p = decode(payload)
  local count = math.floor(tonumber(p.count) or 0)
  check_item(p.item)
  if count < 1 or count > SHARE_MAX_COUNT then error({"bad count", 3}) end
  if type(p.to) ~= "string" or p.to == "" or p.to == context.user_id then error({"bad helper", 3}) end
  local today = day_now()
  update(CAPS, "shares", context.user_id, function(v)
    local used = (v.day == today) and (v.used or 0) or 0
    if used >= SHARES_PER_DAY then error({"daily limit reached", 8}) end
    return {day = today, used = used + 1}
  end)
  post(p.to, sender_name(context), p.item, count)
  return nk.json_encode({ok = true})
end

local function gift_take(context, _)
  local got = {}
  update(GIFTS, "inbox", context.user_id, function(v)
    got = v.gifts or {}
    return {gifts = {}}
  end)
  return nk.json_encode({gifts = got})
end

local function fish_report(context, payload)
  local p = decode(payload)
  local grams = math.floor(tonumber(p.grams) or 0)
  if not is_member(context.user_id, p.group_id) then error({"not in this group", 7}) end
  if grams < 1 or grams > FISH_MAX_GRAMS then error({"bad weight", 3}) end
  local rec = nk.leaderboard_record_write(FISH_BOARD, p.group_id, "", grams, 0, {}, nil)
  return nk.json_encode({total = rec.score})
end

local function fish_board(_, _)
  local records = nk.leaderboard_records_list(FISH_BOARD, nil, 20, nil, 0)
  local out = {}
  for _, r in ipairs(records or {}) do
    local g = nk.groups_get_id({r.owner_id})
    table.insert(out, {group_id = r.owner_id, name = (g[1] and g[1].name) or "?", grams = r.score})
  end
  return nk.json_encode({groups = out})
end

nk.register_rpc(board, "vl_board")
nk.register_rpc(contribute, "vl_contribute")
nk.register_rpc(claim, "vl_claim")
nk.register_rpc(gift_send, "vl_gift_send")
nk.register_rpc(gift_take, "vl_gift_take")
nk.register_rpc(help_share, "vl_help_share")
nk.register_rpc(fish_report, "vl_fish_report")
nk.register_rpc(fish_board, "vl_fish_board")
