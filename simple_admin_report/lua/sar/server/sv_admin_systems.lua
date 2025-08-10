-- Simple Admin Report - Admin System Integration

SAR.AdminSystems = {}

function SAR.DetectAdminSystem()
    if ulx and ULib then
        return "ULX"
    elseif FAdmin then
        return "FAdmin"
    elseif sam then
        return "SAM"
    elseif serverguard then
        return "ServerGuard"
    elseif evolve then
        return "Evolve"
    elseif xAdmin then
        return "xAdmin"
    elseif maestro then
        return "Maestro"
    elseif sAdmin then
        return "sAdmin"
    else
        return "None"
    end
end

function SAR.BringPlayer(admin, target)
    if not IsValid(admin) or not IsValid(target) then return end
    
    if admin == target then
        admin:ChatPrint("You cannot bring yourself.")
        return
    end
    
    local adminSystem = SAR.DetectAdminSystem()
    print("[SAR] Using admin system: " .. adminSystem)
    
    if adminSystem == "ULX" then
        -- ULX
        admin:ConCommand("ulx bring \"" .. target:Nick() .. "\"")
    elseif adminSystem == "FAdmin" then
        -- FAdmin
        admin:ConCommand("fadmin bring " .. target:SteamID())
    elseif adminSystem == "SAM" then
        -- SAM
        admin:ConCommand("sam bring " .. target:SteamID())
    elseif adminSystem == "ServerGuard" then
        -- ServerGuard
        admin:ConCommand("sg bring " .. target:SteamID())
    elseif adminSystem == "Evolve" then
        -- Evolve
        admin:ConCommand("ev bring " .. target:SteamID())
    elseif adminSystem == "xAdmin" then
        -- xAdmin
        admin:ConCommand("xadmin bring " .. target:SteamID())
    elseif adminSystem == "Maestro" then
        -- Maestro
        admin:ConCommand("ma bring " .. target:SteamID())
    elseif adminSystem == "sAdmin" then
        -- sAdmin
        admin:ConCommand("sa bring " .. target:SteamID())
    else
        -- No admin system found
        admin:ChatPrint("[SAR] No compatible admin system found. Cannot bring player.")
        return
    end
end

function SAR.ReturnPlayer(admin, target)
    if not IsValid(admin) or not IsValid(target) then return end
    
    local adminSystem = SAR.DetectAdminSystem()
    
    if adminSystem == "ULX" then
        -- ULX
        admin:ConCommand("ulx return \"" .. target:Nick() .. "\"")
    elseif adminSystem == "FAdmin" then
        -- FAdmin
        admin:ConCommand("fadmin return " .. target:SteamID())
    elseif adminSystem == "SAM" then
        -- SAM
        admin:ConCommand("sam return " .. target:SteamID())
    elseif adminSystem == "ServerGuard" then
        -- ServerGuard
        admin:ConCommand("sg return " .. target:SteamID())
    elseif adminSystem == "Evolve" then
        -- Evolve
        admin:ConCommand("ev return " .. target:SteamID())
    elseif adminSystem == "xAdmin" then
        -- xAdmin
        admin:ConCommand("xadmin return " .. target:SteamID())
    elseif adminSystem == "Maestro" then
        -- Maestro
        admin:ConCommand("ma return " .. target:SteamID())
    elseif adminSystem == "sAdmin" then
        -- sAdmin
        admin:ConCommand("sa return " .. target:SteamID())
    else
        -- No admin system found
        admin:ChatPrint("[SAR] No compatible admin system found. Cannot return player.")
        return
    end
end

function SAR.SpectatePlayer(admin, target)
    if not IsValid(admin) or not IsValid(target) then return end
    
    if admin == target then
        admin:ChatPrint("You cannot spectate yourself.")
        return
    end
    
    local adminSystem = SAR.DetectAdminSystem()
    
    if adminSystem == "ULX" then
        -- ULX
        admin:ConCommand("ulx spectate \"" .. target:Nick() .. "\"")
    elseif adminSystem == "FAdmin" then
        -- FAdmin
        admin:ConCommand("fadmin spectate " .. target:SteamID())
    elseif adminSystem == "SAM" then
        -- SAM
        admin:ConCommand("sam spectate " .. target:SteamID())
    elseif adminSystem == "ServerGuard" then
        -- ServerGuard
        admin:ConCommand("sg spectate " .. target:SteamID())
    elseif adminSystem == "Evolve" then
        -- Evolve
        admin:ConCommand("ev spectate " .. target:SteamID())
    elseif adminSystem == "xAdmin" then
        -- xAdmin
        admin:ConCommand("xadmin spectate " .. target:SteamID())
    elseif adminSystem == "Maestro" then
        -- Maestro
        admin:ConCommand("ma spectate " .. target:SteamID())
    elseif adminSystem == "sAdmin" then
        -- sAdmin
        admin:ConCommand("sa spectate " .. target:SteamID())
    else
        -- No admin system found
        admin:ChatPrint("[SAR] No compatible admin system found. Cannot spectate player.")
        return
    end
end

net.Receive("SAR_BringPlayer", function(len, ply)
    if not SAR.IsStaff(ply) then return end
    
    local reportId = net.ReadInt(32)
    local report = SAR.Reports[reportId]
    
    if report and IsValid(report.reporter) then
        -- Check if trying to bring yourself
        if ply == report.reporter then
            ply:ChatPrint("[SAR] You cannot bring yourself.")
            return
        end
        
        SAR.BringPlayer(ply, report.reporter)
    else
        ply:ChatPrint("[SAR] Could not bring player - they may have disconnected.")
    end
end)

net.Receive("SAR_ReturnPlayer", function(len, ply)
    if not SAR.IsStaff(ply) then return end
    
    local reportId = net.ReadInt(32)
    local report = SAR.Reports[reportId]
    
    if report and IsValid(report.reporter) then
        SAR.ReturnPlayer(ply, report.reporter)
    else
        ply:ChatPrint("[SAR] Could not return player")
    end
end)

net.Receive("SAR_SpectatePlayer", function(len, ply)
    if not SAR.IsStaff(ply) then return end
    
    local reportId = net.ReadInt(32)
    local report = SAR.Reports[reportId]
    
    if report and IsValid(report.reporter) then
        if ply == report.reporter then
            ply:ChatPrint("[SAR] You cannot spectate yourself.")
            return
        end
        
        SAR.SpectatePlayer(ply, report.reporter)
    else
        ply:ChatPrint("[SAR] Could not spectate player")
    end
end)

hook.Add("Initialize", "SAR_AdminSystemInfo", function()
    timer.Simple(5, function()
        local adminSystem = SAR.DetectAdminSystem()
        print("[SAR] Detected admin system: " .. adminSystem)
        
        if adminSystem == "None" then
            print("[SAR] Warning: No compatible admin system detected. Bring, Return, and Spectate functions will not work.")
        else
            print("[SAR] Successfully integrated with " .. adminSystem .. " admin system.")
        end
    end)
end)
