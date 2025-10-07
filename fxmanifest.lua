fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Spidey'
description 'Lightweight lobby system with bucket isolation + spawn selector + revive support'
version '1.1.0'

shared_scripts {
  '@ox_lib/init.lua',
  'shared/config.lua',
  'shared/utils.lua'
}

client_scripts {
  'client/main.lua'
}

server_scripts {
  'server/main.lua'
}

dependencies {
  'ox_lib'
}
