--[[
"Việc làng hôm nay": one job a real day on the đình's board, done by players together.
  cl_board {}                -> {day, total, by{user: n}, names{user: name}, claimed}
  cl_give  {amount}          -> {total, mine}   (rate-capped; never past the goal)
  cl_claim {}                -> {ok}            (givers only, once, when the goal is in from 2+ givers)
The jobs (CoopDB.TASKS in the game) rotate by day; the goals here must match the game's list.
]]
local nk = require("nakama")

local SYSTEM = "00000000-0000-0000-0000-000000000000"
local BOARD = "cl_board"
local CLAIMS = "cl_claims"
local GOALS = {80, 80, 60, 30, 40} -- CoopDB.TASKS goals, in order
local PER_CALL = 100
local MIN_GIVERS = 2

local function decode(payload)
  if payload == nil or payload == "" then return {} end
  local ok, v = pcall(nk.json_decode, payload)
  if not ok or type(v) ~= "table" then error({"bad payload", 3}) end
  return v
end

local function day_now()
  return math.floor(nk.time() / 1000 / 86400)
end

local function goal(day)
  return GOALS[(day % #GOALS) + 1]
end

local function read_one(collection, key, user_id)
  local objs = nk.storage_read({{collection = collection, key = key, user_id = user_id}})
  if #objs == 0 then return nil, nil end
  return objs[1].value, objs[1].version
end

local function update(collection, key, user_id, fn)
  for _ = 1, 8 do
    local value, version = read_one(collection, key, user_id)
    local new = fn(value or {})
    local ok = pcall(nk.storage_write, {{collection = collection, key = key, user_id = user_id,
      value = new, version = version or "*", permission_read = 0, permission_write = 0}})
    if ok then return new end
  end
  error({"busy, try again", 10})
end

local function count(t)
  local n = 0
  for _ in pairs(t or {}) do n = n + 1 end
  return n
end

local function display_name(context)
  local users = nk.users_get_id({context.user_id})
  if users[1] ~= nil and users[1].display_name ~= nil and users[1].display_name ~= "" then
    return users[1].display_name
  end
  return context.username or ""
end

local function cl_board(context, _)
  local day = day_now()
  local b = read_one(BOARD, tostring(day), SYSTEM) or {}
  local c = read_one(CLAIMS, tostring(day), context.user_id)
  return nk.json_encode({day = day, total = b.total or 0, by = b.by or {}, names = b.names or {},
    claimed = c ~= nil})
end

local function cl_give(context, payload)
  local p = decode(payload)
  local amount = math.floor(tonumber(p.amount) or 0)
  if amount < 1 or amount > PER_CALL then error({"bad amount", 3}) end
  local day = day_now()
  local g = goal(day)
  local name = display_name(context)
  local b = update(BOARD, tostring(day), SYSTEM, function(v)
    v.total = v.total or 0
    v.by = v.by or {}
    v.names = v.names or {}
    if v.total >= g then error({"already done", 9}) end
    local add = math.min(amount, g - v.total)
    v.total = v.total + add
    v.by[context.user_id] = (v.by[context.user_id] or 0) + add
    v.names[context.user_id] = name
    return v
  end)
  return nk.json_encode({total = b.total, mine = b.by[context.user_id]})
end

local function cl_claim(context, _)
  local day = day_now()
  local b = read_one(BOARD, tostring(day), SYSTEM) or {}
  if (b.total or 0) < goal(day) then error({"not done yet", 9}) end
  if count(b.by) < MIN_GIVERS then error({"needs two givers", 9}) end
  if (b.by or {})[context.user_id] == nil then error({"you did not give", 7}) end
  local ok = pcall(nk.storage_write, {{collection = CLAIMS, key = tostring(day), user_id = context.user_id,
    value = {at = nk.time()}, version = "*", permission_read = 0, permission_write = 0}})
  if not ok then error({"already claimed", 6}) end
  return nk.json_encode({ok = true})
end

nk.register_rpc(cl_board, "cl_board")
nk.register_rpc(cl_give, "cl_give")
nk.register_rpc(cl_claim, "cl_claim")
