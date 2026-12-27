fx_version 'cerulean'
game 'gta5'
name 'rsg-vehicledamage'
author 'RexShack'
version '1.0.0'
repository 'https://github.com/Rexshack-FiveM/rsg-vehicledamage'
description 'RSG realistic crash damage for FiveM for GTA V Enhanced: engines lose power and stall, tyres burst and the steering pulls after hard impacts'
shared_scripts { '@rsg-core/shared/locale.lua', 'shared/config.lua' }
client_scripts { 'client/main.lua' }
files { 'locales/*.json' }
dependencies { 'rsg-core' }
