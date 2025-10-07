local lobbies = {}            
local playerLobby = {}        
local playerName = {}         
local inviteCodes = {}        

local function now() return os.time() end
local function cleanInvites()
  local t = now()
  for code,info in pairs(inviteCodes) do
    if info.expireAt <= t then inviteCodes[code] = nil end
  end
end

local function getLobby(id) return lobbies[id] end

local function removeFromLobby(src, lobbyId, reason)
  local lb = getLobby(lobbyId); if not lb then return end
  lb.players[src] = nil
  playerLobby[src] = nil
  SetPlayerRoutingBucket(src, 0)
  TriggerClientEvent('lp_lobbies:onLeftLobby', src, lobbyId, reason)

  -- If owner left, assign new one
  if lb.owner == src then
    local newOwner = next(lb.players)
    lb.owner = newOwner
    if newOwner then
      TriggerClientEvent('ox_lib:notify', newOwner, {
        description = "You are now the lobby owner!",
        type = "inform"
      })
    end
  end

  -- Destroy only when empty
  if next(lb.players) == nil then
    lobbies[lobbyId] = nil
  end
end

local function addToLobby(src, lobbyId)
  local lb = getLobby(lobbyId); if not lb then return false, 'Lobby not found' end
  if playerLobby[src] then return false, 'Already in a lobby' end
  local count = 0
  for _ in pairs(lb.players) do count = count + 1 end
  if count >= lb.maxPlayers then return false, 'Lobby full' end

  lb.players[src] = true
  playerLobby[src] = lobbyId
  SetPlayerRoutingBucket(src, lb.bucket)
  TriggerClientEvent('lp_lobbies:onJoinedLobby', src, lb)
  return true
end

local function ownerLobbyCount(owner)
  local n=0; for _,lb in pairs(lobbies) do if lb.owner == owner then n=n+1 end end
  return n
end

local function newLobbyId()
  return ('L-%05d'):format(math.random(99999))
end

-- Callbacks

lib.callback.register('lp_lobbies:list', function(src)
  cleanInvites()
  local list = {}
  for _,lb in pairs(lobbies) do
    list[#list+1] = {
      id = lb.id, name = lb.name, private = lb.isPrivate, npc = lb.npc,
      count = (function() local c=0; for _ in pairs(lb.players) do c=c+1 end; return c end)(),
      max = lb.maxPlayers
    }
  end
  return list, playerLobby[src]
end)

lib.callback.register('lp_lobbies:create', function(src, data)
  if ownerLobbyCount(src) >= (Config.MaxLobbiesPerOwner or 1/0) then
    return false, ('You can own only %d lobby/lobbies at once.'):format(Config.MaxLobbiesPerOwner)
  end

  local id = newLobbyId()
  local bucket = Utils.NextBucket()
  lobbies[id] = {
    id = id,
    name = data.name or ('Lobby %s'):format(id),
    owner = src,
    isPrivate = data.isPrivate or false,
    password = (data.password and data.password ~= '' and data.password or nil),
    maxPlayers = math.max(1, math.min(64, tonumber(data.maxPlayers) or Config.DefaultMaxPlayers)),
    npc = data.npc == true,
    bucket = bucket,
    players = {},
    invites = {},
    createAt = now()
  }
  local ok, err = addToLobby(src, id)
  if not ok then lobbies[id] = nil; return false, err end
  return true, lobbies[id]
end)

lib.callback.register('lp_lobbies:join', function(src, data)
  local lb = lobbies[data.id]; if not lb then return false, 'Lobby not found' end
  if lb.isPrivate and (lb.password or '') ~= (data.password or '') then
    return false, 'Wrong password'
  end
  return addToLobby(src, data.id)
end)

lib.callback.register('lp_lobbies:leave', function(src)
  local lid = playerLobby[src]; if not lid then return false, 'Not in a lobby' end
  removeFromLobby(src, lid, 'left')
  return true
end)

lib.callback.register('lp_lobbies:kick', function(src, target)
  local lid = playerLobby[src]; if not lid then return false, 'Not in a lobby' end
  local lb = lobbies[lid]; if not lb or lb.owner ~= src then return false, 'Only owner' end
  if not lb.players[target] then return false, 'Player not in lobby' end
  removeFromLobby(target, lid, 'kicked')
  return true
end)

lib.callback.register('lp_lobbies:invite:create', function(src)
  local lid = playerLobby[src]; if not lid then return false, 'Join a lobby first' end
  local code = Utils.CreateCode(6)
  inviteCodes[code] = { lobbyId = lid, expireAt = now() + (Config.InviteTTL or 180) }
  return true, code
end)

lib.callback.register('lp_lobbies:invite:use', function(src, code)
  cleanInvites()
  local info = inviteCodes[code or '']; if not info then return false, 'Invalid/expired code' end
  return addToLobby(src, info.lobbyId)
end)

-- Player drops/logins
AddEventHandler('playerConnecting', function(name, _, _)
  local src = source
  playerName[src] = name
end)

AddEventHandler('playerDropped', function()
  local src = source
  local lid = playerLobby[src]
  if lid then removeFromLobby(src, lid, 'dropped') end
  playerName[src] = nil
end)

-- Spawn player at chosen point inside their lobby bucket
RegisterNetEvent('lp_lobbies:serverSpawn', function(spawn, heading)
  local src = source
  local lid = playerLobby[src]; if not lid then return end
  TriggerClientEvent('lp_lobbies:clientSpawn', src, spawn, heading)
end)

-- 🔥 Revive passthrough so revive scripts work across buckets
RegisterNetEvent("lp_lobbies:revivePlayer", function(target)
    local src = source
    if not target then return end
    TriggerClientEvent("revive", target, src)
end)
