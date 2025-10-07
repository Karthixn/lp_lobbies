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
