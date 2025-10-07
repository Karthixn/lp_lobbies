local currentLobby = nil

local function openMainMenu()
  local lobbies, myLobby = lib.callback.await('lp_lobbies:list', false)
  local options = {}

  if myLobby then
    options[#options+1] = { title = 'Leave Current Lobby', description = myLobby, icon = 'door-open', onSelect = function()
      local ok, err = lib.callback.await('lp_lobbies:leave', false)
      if ok then lib.notify({description='You left the lobby', type='success'}) else lib.notify({description=err, type='error'}) end
    end}
    options[#options+1] = { title = 'Invite → Create Code', icon='ticket', onSelect = function()
      local ok, code = lib.callback.await('lp_lobbies:invite:create', false)
      if ok then lib.setClipboard(code); lib.notify({description='Code copied: '..code, type='inform'}) else lib.notify({description=code, type='error'}) end
    end}
    options[#options+1] = { title = 'Spawn Selector', icon='map-pin', onSelect = function()
      local spawnList = Config.DefaultSpawns
      if currentLobby and Config.LobbySpawns[currentLobby.name] then
        spawnList = Config.LobbySpawns[currentLobby.name]
      end
      local list = {}
      for i,s in ipairs(spawnList) do
        list[#list+1] = { title = s.label, onSelect = function()
          TriggerServerEvent('lp_lobbies:serverSpawn', s.coords, s.heading or 0.0)
        end }
      end
      lib.registerContext({ id='lp_spawns', title='Spawn Selector', options=list })
      lib.showContext('lp_spawns')
    end}
  else
    options[#options+1] = { title = 'Create Lobby', icon='plus', onSelect = function()
      local input = lib.inputDialog('Create Lobby', {
        { type='input', label='Lobby Name', placeholder='My Lobby' },
        { type='checkbox', label='Private?' },
        { type='input', label='Password (if private)', placeholder='optional' },
        { type='number', label='Max Players', default=Config.DefaultMaxPlayers, min=1, max=64 },
        { type='checkbox', label='NPCs Enabled?' },
      })
      if not input then return end
      local ok, res = lib.callback.await('lp_lobbies:create', false, {
        name = input[1], isPrivate = input[2], password = input[3], maxPlayers = input[4], npc = input[5]
      })
      if ok then
        lib.notify({description='Lobby created & joined!', type='success'})
        currentLobby = res
      else
        lib.notify({description=res, type='error'})
      end
    end}

    options[#options+1] = { title = 'Join by Code', icon='key', onSelect = function()
      local input = lib.inputDialog('Join by Invite Code', {
        { type='input', label='Code', placeholder='ABC123', required=true },
      })
      if not input then return end
      local ok, err = lib.callback.await('lp_lobbies:invite:use', false, input[1])
      if ok then lib.notify({description='Joined via code', type='success'}) else lib.notify({description=err, type='error'}) end
    end}
  end

  for _,lb in ipairs(lobbies or {}) do
    local line = (lb.private and '🔒' or '🌐') .. (' %s  (%d/%d)'):format(lb.name, lb.count, lb.max)
    options[#options+1] = {
      title = line,
      onSelect = function()
        local password = nil
        if lb.private then
          local input = lib.inputDialog('Enter Password', { { type='input', label='Password', password=true } })
          if not input then return end
          password = input[1]
        end
        local ok, err = lib.callback.await('lp_lobbies:join', false, { id = lb.id, password = password })
        if ok then lib.notify({description='Joined lobby', type='success'}) else lib.notify({description=err, type='error'}) end
      end
    }
  end

  lib.registerContext({ id='lp_menu', title='Lobby Menu', options=options })
  lib.showContext('lp_menu')
end

-- Events

RegisterNetEvent('lp_lobbies:onJoinedLobby', function(lobby)
  currentLobby = lobby
  lib.notify({description=('Lobby: %s'):format(lobby.name), type='success'})
end)

RegisterNetEvent('lp_lobbies:onLeftLobby', function(lobbyId, reason)
  currentLobby = nil
  lib.notify({description='Left lobby ('..(reason or 'unknown')..')', type='inform'})
end)

RegisterNetEvent('lp_lobbies:clientSpawn', function(pos, heading)
  local p = PlayerPedId()
  RequestCollisionAtCoord(pos.x, pos.y, pos.z)
  SetEntityCoordsNoOffset(p, pos.x, pos.y, pos.z, false, false, false)
  SetEntityHeading(p, heading or 0.0)
  FreezeEntityPosition(p, true)
  Wait(500)
  FreezeEntityPosition(p, false)
end)

-- Command + keybind
RegisterCommand('lobby', function() openMainMenu() end, false)
RegisterKeyMapping('lobby', 'Open Lobby Menu', 'keyboard', 'F6')
