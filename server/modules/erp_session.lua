--[[
EVSELab ERP sign-in: one ERP account = one player.
The ERP's own server (Next route /api/farm/session) calls this RPC with the runtime http_key,
after checking the user's ERP session cookie, so the browser never picks its account:
  erp_session {erp_id, name}  -> {token, user_id, username, created}
The player's account is the custom id "erp:<erp_id>"; every lab player is a friend of every
other one (so they can visit each other) and a member of the lab's group (shared quests).
With the runtime env ERP_ONLY=1 (the ERP's server), clients cannot log in by themselves:
custom and device logins from the game are refused, so no one can claim "erp:<id>" with the
public server key.
]]
local nk = require("nakama")

local SYSTEM = "00000000-0000-0000-0000-000000000000"
local LAB = "erp_lab"       -- storage: system-owned record of the lab's players and group
local LAB_KEY = "members"
local GROUP_NAME = "EVSELab"
local TOKEN_SECS = 12 * 3600

local function erp_only(context)
  return context.env ~= nil and context.env["ERP_ONLY"] == "1"
end

local function read_lab()
  local objs = nk.storage_read({{collection = LAB, key = LAB_KEY, user_id = SYSTEM}})
  if #objs > 0 then return objs[1].value end
  return {members = {}, group_id = ""}
end

local function write_lab(lab)
  nk.storage_write({{collection = LAB, key = LAB_KEY, user_id = SYSTEM, value = lab,
    permission_read = 0, permission_write = 0}})
end

-- A newcomer befriends every lab player both ways and joins the lab group (made on first use).
local function join_lab(user_id, username)
  local lab = read_lab()
  for _, id in ipairs(lab.members) do
    if id == user_id then return end
  end
  if #lab.members > 0 then
    nk.friends_add(user_id, username, lab.members, nil)
    for _, u in ipairs(nk.users_get_id(lab.members)) do
      nk.friends_add(u.user_id, u.username, {user_id}, nil) -- accepting makes it two-way
    end
  end
  if lab.group_id == "" then
    local group = nk.group_create(user_id, GROUP_NAME, user_id, "", "Cả lab EVSELab", "", true, {}, 200)
    lab.group_id = group.id
  else
    pcall(nk.group_user_join, lab.group_id, user_id, username)
  end
  table.insert(lab.members, user_id)
  write_lab(lab)
end

local function erp_session(context, payload)
  if context.user_id ~= nil and context.user_id ~= "" then
    error({"server only", 7}) -- a player's own session may not mint sessions
  end
  local ok, args = pcall(nk.json_decode, payload or "")
  if not ok or type(args) ~= "table" or type(args.erp_id) ~= "string" or args.erp_id == "" then
    error({"erp_id required", 3})
  end
  local name = type(args.name) == "string" and args.name ~= "" and args.name or args.erp_id
  local user_id, username, created = nk.authenticate_custom("erp:" .. args.erp_id, nil, true)
  nk.account_update_id(user_id, nil, nil, string.sub(name, 1, 64))
  join_lab(user_id, username)
  local token = nk.authenticate_token_generate(user_id, username, math.floor(nk.time() / 1000) + TOKEN_SECS)
  return nk.json_encode({token = token, user_id = user_id, username = username, created = created})
end

nk.register_rpc(erp_session, "erp_session")

local function refuse_on_erp(context, payload)
  if erp_only(context) then return nil end
  return payload
end

nk.register_req_before(refuse_on_erp, "AuthenticateCustom")
nk.register_req_before(refuse_on_erp, "AuthenticateDevice")

-- A farm save that exists is only overwritten by a write naming the version it was read at: a
-- session left open (another tab, an older release of the game) never writes its old farm over
-- the play saved since. The game sends that version (Backend.push_save); Nakama checks it.
local function guard_saves(context, payload)
  for _, obj in ipairs(payload.objects or {}) do
    if obj.collection == "saves" and (obj.version == nil or obj.version == "") then
      local found = nk.storage_read({{collection = "saves", key = obj.key, user_id = context.user_id}})
      if #found > 0 then return nil end
    end
  end
  return payload
end

nk.register_req_before(guard_saves, "WriteStorageObjects")
