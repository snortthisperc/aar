-- Simple Admin Report (SAR) - Initialization
-- Auto-loads the addon on both client and server

if SERVER then
    include("sar/server/sar_network.lua")

    resource.AddFile("materials/uiicons/bring_icon.png")
    resource.AddFile("materials/uiicons/return_icon.png")
    resource.AddFile("materials/uiicons/spectate_icon.png")
    resource.AddFile("materials/uiicons/close_icon.png")
    resource.AddFile("materials/uiicons/claim_icon.png")

    AddCSLuaFile("sar/shared/sh_config.lua")
    AddCSLuaFile("sar/client/cl_ui.lua")
    AddCSLuaFile("sar/client/cl_main.lua")
    
    include("sar/shared/sh_config.lua")
    include("sar/server/sv_main.lua")
    include("sar/server/sv_admin_systems.lua")
    include("sar/server/sv_staffchat.lua")
else
    include("sar/shared/sh_config.lua")
    include("sar/client/cl_ui.lua")
    include("sar/client/cl_main.lua")
end

print("[SAR] Simple Admin Report loaded successfully!")
