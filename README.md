# 🎮 LP Lobbies

A lightweight and feature-rich lobby system for FiveM servers with bucket isolation, spawn selection, and invite code support.

## 📋 Features

- **🔒 Bucket Isolation** - Each lobby operates in its own routing bucket for complete player separation
- **🎯 Spawn Selector** - Choose from predefined spawn locations within your lobby
- **🔑 Invite Codes** - Generate temporary invite codes to share with friends
- **🔐 Private Lobbies** - Create password-protected lobbies for exclusive access
- **👥 Player Management** - Owner-based lobby control with automatic ownership transfer
- **⚙️ Configurable** - Customize lobby limits, spawn points, and invite expiration
- **🚑 Revive Support** - Built-in revive event passthrough for cross-bucket compatibility
- **🤖 NPC Toggle** - Enable or disable NPCs per lobby

## 📦 Dependencies

- [ox_lib](https://github.com/overextended/ox_lib) - Required for UI components and callbacks

## 🚀 Installation

1. Download or clone this repository into your FiveM resources folder
2. Ensure `ox_lib` is installed and started before this resource
3. Add `ensure lp_lobbies` to your `server.cfg`
4. Configure settings in `shared/config.lua` (optional)
5. Restart your server

## ⚙️ Configuration

Edit `shared/config.lua` to customize the lobby system:

```lua
Config = {}

-- How long (seconds) an invite code stays valid
Config.InviteTTL = 180

-- Max lobbies a single owner can create (simultaneous)
Config.MaxLobbiesPerOwner = 2

-- Default lobby limits
Config.DefaultMaxPlayers = 30

-- Default spawn presets
Config.DefaultSpawns = {
  { label = 'Legion Square',   coords = vec3(215.76, -810.12, 30.73), heading = 160.0 },
  { label = 'Sandy Airfield',  coords = vec3(1734.67, 3296.00, 41.23), heading = 104.0 },
  { label = 'Paleto Bay',      coords = vec3(-123.45, 6396.21, 31.37), heading = 225.0 },
  { label = 'LSIA Hangar',     coords = vec3(-1132.0, -2887.1, 13.95), heading = 330.0 },
}

-- Optional: lobby-specific spawns
Config.LobbySpawns = {
  -- ["SnipersOnly"] = {
  --   { label = "Sniper Hill", coords = vec3(1000.0, 2000.0, 50.0), heading = 90.0 }
  -- }
}
```

## 🎮 Usage

### In-Game Commands

- **`/lobby`** - Open the lobby menu (Default keybind: **F6**)

### Lobby Menu Options

#### When Not in a Lobby:
- **Create Lobby** - Set up a new lobby with custom settings
  - Lobby name
  - Private/Public toggle
  - Optional password
  - Max players (1-64)
  - NPC toggle
- **Join by Code** - Enter an invite code to join a private lobby
- **Browse Lobbies** - View and join available public lobbies

#### When in a Lobby:
- **Leave Current Lobby** - Exit your current lobby
- **Invite → Create Code** - Generate a shareable invite code (auto-copied to clipboard)
- **Spawn Selector** - Choose your spawn location from available points

### For Developers

#### Server Events

```lua
-- Revive a player in any lobby bucket
TriggerEvent('lp_lobbies:revivePlayer', targetPlayerId)
```

#### Client Events

```lua
-- Triggered when player joins a lobby
RegisterNetEvent('lp_lobbies:onJoinedLobby', function(lobby)
  -- lobby = { id, name, owner, isPrivate, maxPlayers, npc, bucket, players }
end)

-- Triggered when player leaves a lobby
RegisterNetEvent('lp_lobbies:onLeftLobby', function(lobbyId, reason)
  -- reason = 'left', 'kicked', 'dropped'
end)

-- Spawn player at coordinates
RegisterNetEvent('lp_lobbies:clientSpawn', function(pos, heading)
  -- pos = vector3, heading = float
end)
```

#### Server Callbacks

```lua
-- List all lobbies
lib.callback.await('lp_lobbies:list', false)

-- Create a lobby
lib.callback.await('lp_lobbies:create', false, {
  name = "My Lobby",
  isPrivate = false,
  password = "optional",
  maxPlayers = 30,
  npc = true
})

-- Join a lobby
lib.callback.await('lp_lobbies:join', false, {
  id = "L-12345",
  password = "optional"
})

-- Leave current lobby
lib.callback.await('lp_lobbies:leave', false)

-- Kick a player (owner only)
lib.callback.await('lp_lobbies:kick', false, targetPlayerId)

-- Create invite code
lib.callback.await('lp_lobbies:invite:create', false)

-- Use invite code
lib.callback.await('lp_lobbies:invite:use', false, "ABC123")
```

## 🏗️ File Structure

```
lp_lobbies/
├── client/
│   └── main.lua          # Client-side lobby menu and events
├── server/
│   └── main.lua          # Server-side lobby management and callbacks
├── shared/
│   ├── config.lua        # Configuration settings
│   └── utils.lua         # Shared utility functions
├── fxmanifest.lua        # Resource manifest
└── README.md             # This file
```

## 🔧 How It Works

1. **Bucket Isolation**: Each lobby is assigned a unique routing bucket, ensuring players in different lobbies cannot see or interact with each other
2. **Ownership Transfer**: If a lobby owner leaves, ownership automatically transfers to another player in the lobby
3. **Auto-Cleanup**: Empty lobbies are automatically destroyed to free up resources
4. **Invite System**: Temporary invite codes expire after the configured TTL (default: 3 minutes)
5. **Spawn Management**: Players can choose spawn points from default or lobby-specific locations

## 📝 Notes

- Players are automatically removed from lobbies when they disconnect
- Lobby owners can create multiple lobbies (up to `Config.MaxLobbiesPerOwner`)
- Private lobbies require a password to join (unless using an invite code)
- NPCs can be toggled per lobby for different gameplay experiences
- All lobby data is stored in memory and resets on server restart

## 👤 Author

**Spidey**

## 📄 License

This resource is provided as-is for FiveM servers.

## 🐛 Issues & Support

For bug reports or feature requests, please contact the author or create an issue in your repository.

---

**Version**: 1.1.0  
**FiveM Version**: Cerulean  
**Lua Version**: 5.4
