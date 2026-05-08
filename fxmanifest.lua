fx_version 'cerulean'
game 'gta5'

author 'Seu Nome'
description 'Sistema de Multas Policial - QBCore + ox_inventory + ox_target'
version '1.0.0'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/multa.png'
}

dependencies {
    'qb-core',
    'ox_lib',
    'ox_inventory',
    'ox_target'
}

lua54 'yes'