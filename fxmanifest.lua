server_script "1KEJ1TL1C.lua"
client_script "1KEJ1TL1C.lua"
-- Resource Metadata
fx_version 'cerulean'
games {'rdr3', 'gta5'}
lua54 'yes'

author 'Vector#8054'
description 'VenuxzDM BATTLES'
version '1.0.0'

dependencies {'es_extended'}
shared_scripts {'@es_extended/imports.lua', '@es_extended/locale.lua'}

server_scripts {'@oxmysql/lib/MySQL.lua', 'config.lua', 'server/server.lua'}
client_scripts {'config.lua', 'client/client.lua', 'client/nui.lua'}

ui_page "html/index.html"
files {'html/index.html', 'html/index.js', 'html/index.css', 'html/reset.css'}

