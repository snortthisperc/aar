-- Simple Admin Report - Server Main

SAR.Reports = SAR.Reports or {}
SAR.StaffClaims = SAR.StaffClaims or {}
SAR.ReportCounter = SAR.ReportCounter or 0
SAR.PlayerCooldowns = SAR.PlayerCooldowns or {}

hook.Add("PlayerSay", "SAR_OverrideAdminChat", function(ply, text, team)
    if string.sub(text, 1, 1) == "@" and string.len(text) > 1 then
        local message = string.sub(text, 2)
        message = string.Trim(message)
        
        if message == "" then
            ply:ChatPrint("[SAR] Please provide a message with your report.")
            return ""
        end
        
        -- Check if player is staff
        if SAR.IsStaff(ply) then
            -- If staff chat is enabled and staff can't make sits or explicitly wants staff chat
            if SAR.Config.StaffChatEnabled and (not SAR.Config.AllowStaffToMakeSits or string.sub(message, 1, 1) == "@") then
                -- This is a staff chat message
                if string.sub(message, 1, 1) == "@" then
                    message = string.sub(message, 2) -- Remove the second @ if it exists
                end
                
                SAR.SendStaffChatMessage(ply, message)
                return ""
            end
        end
        
        -- Check cooldown
        local steamID = ply:SteamID()
        local currentTime = CurTime()
        
        if SAR.PlayerCooldowns[steamID] and (currentTime - SAR.PlayerCooldowns[steamID]) < SAR.Config.ReportCooldown then
            local remaining = math.ceil(SAR.Config.ReportCooldown - (currentTime - SAR.PlayerCooldowns[steamID]))
            ply:ChatPrint("[SAR] Please wait " .. remaining .. " seconds before sending another message.")
            return ""
        end
        
        SAR.PlayerCooldowns[steamID] = currentTime
        
        -- If player is staff and staff can't make sits, send to staff chat instead
        if SAR.IsStaff(ply) and not SAR.Config.AllowStaffToMakeSits then
            SAR.SendStaffChatMessage(ply, message)
            return ""
        end
        
        -- Check if player has an existing report (claimed or unclaimed)
        local existingReport = SAR.FindPlayerReport(ply)
        
        if existingReport and SAR.Config.AllowMultipleMessages then
            SAR.AddMessageToReport(existingReport.id, ply, message)
        else
            SAR.CreateReport(ply, message)
        end
        
        return ""
    end
end, HOOK_HIGH)

function SAR.SendStaffChatMessage(sender, message)
    print(string.format("[SAR Staff Chat] %s: %s", sender:Nick(), message))
    
    for _, staffPly in pairs(player.GetAll()) do
        if SAR.IsStaff(staffPly) then
            net.Start("SAR_StaffChat")
            net.WriteEntity(sender)
            net.WriteString(message)
            net.Send(staffPly)
        end
    end
end

function SAR.FindPlayerReport(ply)
    for _, report in pairs(SAR.Reports) do
        if report.reporter == ply and not report.claimed then
            return report
        end
    end
    
    for _, report in pairs(SAR.Reports) do
        if report.reporter == ply and report.claimed then
            return report
        end
    end
    
    return nil
end

function SAR.AddMessageToReport(reportId, ply, message)
    local report = SAR.Reports[reportId]
    if not report then return end
    
    -- Check message limit
    if #report.messages >= SAR.Config.MaxMessagesPerReport then
        ply:ChatPrint("[SAR] Maximum messages reached for this report. Please wait for staff response.")
        return
    end
    
    local messageData = {
        text = message,
        time = os.time(),
        sender = ply
    }
    
    table.insert(report.messages, messageData)
    report.lastUpdate = os.time()
    report.hasNewMessages = true
    
    -- Send to reporter
    if report.claimed then
        ply:ChatPrint("[SAR] Message added to your report (#" .. reportId .. "). Staff member " .. 
            (IsValid(report.claimer) and report.claimer:Nick() or "Unknown") .. " is handling your report.")
    else
        ply:ChatPrint("[SAR] Message added to your existing report (#" .. reportId .. ").")
    end
    
    -- Send to all staff
    for _, staffPly in pairs(player.GetAll()) do
        if SAR.IsStaff(staffPly) then
            net.Start("SAR_UpdateReports")
            net.WriteTable(SAR.Reports)
            net.Send(staffPly)
        end
    end
    
    -- Notify the claimer specifically if report is claimed
    if report.claimed and IsValid(report.claimer) then
        report.claimer:ChatPrint("[SAR] New message in report #" .. reportId .. " from " .. ply:Nick() .. ": " .. message)
        
        -- Play notification sound for the claimer
        net.Start("SAR_NotifyNewMessage")
        net.WriteInt(reportId, 32)
        net.Send(report.claimer)
    end
    
    -- Log the message
    print(string.format("[SAR] Message added to report #%d from %s: %s", reportId, ply:Nick(), message))
end

function SAR.CreateReport(reporter, message)
    if SAR.Config.AutoCloseOldReports and table.Count(SAR.Reports) >= SAR.Config.MaxReportsOnScreen then
        SAR.RemoveOldestReport()
    end
    
    SAR.ReportCounter = SAR.ReportCounter + 1
    
    local messageData = {
        text = message,
        time = os.time(),
        sender = reporter
    }
    
    local report = {
        id = SAR.ReportCounter,
        reporter = reporter,
        messages = {messageData}, 
        time = os.time(),
        lastUpdate = os.time(),
        claimed = false,
        claimer = nil,
        hasNewMessages = false
    }
    
    SAR.Reports[SAR.ReportCounter] = report
    
    reporter:ChatPrint("Your report has been sent to staff members.")
    
    for _, ply in pairs(player.GetAll()) do
        if SAR.IsStaff(ply) then
            net.Start("SAR_UpdateReports")
            net.WriteTable(SAR.Reports)
            net.Send(ply)
        end
    end
end

function SAR.RemoveOldestReport()
    local oldestTime = math.huge
    local oldestId = nil
    
    for id, report in pairs(SAR.Reports) do
        if not report.claimed and report.time < oldestTime then
            oldestTime = report.time
            oldestId = id
        end
    end
    
    if oldestId then
        local report = SAR.Reports[oldestId]
        SAR.Reports[oldestId] = nil
        
        if IsValid(report.reporter) then
            report.reporter:ChatPrint("[SAR] Your report has expired. Please re-create it if you're having issues")
        end
        
        print("[SAR] Maximum Reports reached. Deleting Report #" .. oldestId)
    end
end

net.Receive("SAR_ClaimReport", function(len, ply)
    if not SAR.IsStaff(ply) then return end
    
    local reportId = net.ReadInt(32)
    local report = SAR.Reports[reportId]
    
    if not report then return end
    
    if report.claimed then
        ply:ChatPrint("[SAR] This report has already been claimed by " .. report.claimer:Nick())
        return
    end
    
    local steamID = ply:SteamID()
    if SAR.StaffClaims[steamID] then
        local existingReportId = SAR.StaffClaims[steamID]
        local existingReport = SAR.Reports[existingReportId]
        
        if existingReport then
            ply:ChatPrint("You have already claimed report #" .. existingReportId .. ". Please finish this one before claiming another.")
            return
        else
            SAR.StaffClaims[steamID] = nil
        end
    end
    
    report.claimed = true
    report.claimer = ply
    report.hasNewMessages = false 
    report.claimTime = os.time() 
    
    SAR.StaffClaims[steamID] = reportId

    for _, staffPly in pairs(player.GetAll()) do
        if SAR.IsStaff(staffPly) then
            net.Start("SAR_UpdateReports")
            net.WriteTable(SAR.Reports)
            net.Send(staffPly)
        end
    end
    
    ply:ChatPrint(string.format("[SAR] You have claimed report #%d made by %s.", 
    reportId, 
    IsValid(report.reporter) and report.reporter:Nick() or "Unknown"))
    if IsValid(report.reporter) then
        report.reporter:ChatPrint("Your report has been claimed by " .. ply:Nick())
    end
end)

net.Receive("SAR_CloseReport", function(len, ply)
    if not SAR.IsStaff(ply) then return end
    
    local reportId = net.ReadInt(32)
    local report = SAR.Reports[reportId]
    
    if not report then return end
    
    if report.claimed and report.claimer ~= ply then
        ply:ChatPrint("This is not your case")
        return
    end
    
    if report.claimed and report.claimer == ply then
        local steamID = ply:SteamID()
        if SAR.StaffClaims[steamID] == reportId then
            SAR.StaffClaims[steamID] = nil
        end
    end
    
    SAR.Reports[reportId] = nil
    
    for _, staffPly in pairs(player.GetAll()) do
        if SAR.IsStaff(staffPly) then
            net.Start("SAR_UpdateReports")
            net.WriteTable(SAR.Reports)
            net.Send(staffPly)
        end
    end
    
    ply:ChatPrint("Report #" .. reportId .. " has been closed.")
    if IsValid(report.reporter) then
        report.reporter:ChatPrint("Your report has been closed.")
    end
end)

hook.Add("PlayerDisconnected", "SAR_CleanupStaffClaims", function(ply)
    local steamID = ply:SteamID()
    
    if SAR.StaffClaims[steamID] then
        local reportId = SAR.StaffClaims[steamID]
        local report = SAR.Reports[reportId]
        
        if report then
            report.claimed = false
            report.claimer = nil
            
            for _, staffPly in pairs(player.GetAll()) do
                if SAR.IsStaff(staffPly) then
                    net.Start("SAR_UpdateReports")
                    net.WriteTable(SAR.Reports)
                    net.Send(staffPly)
                    
                    staffPly:ChatPrint("Report #" .. reportId .. " has been unclaimed because " .. ply:Nick() .. " disconnected.")
                end
            end
        end
        
        SAR.StaffClaims[steamID] = nil
    end
end)

hook.Add("PlayerDisconnected", "SAR_CleanupReports", function(ply)
    local steamID = ply:SteamID()
    
    SAR.PlayerCooldowns[steamID] = nil

    for id, report in pairs(SAR.Reports) do
        if report.reporter == ply then
            SAR.Reports[id] = nil
        end
    end
    
    timer.Simple(1, function()
        for _, staffPly in pairs(player.GetAll()) do
            if SAR.IsStaff(staffPly) then
                net.Start("SAR_UpdateReports")
                net.WriteTable(SAR.Reports)
                net.Send(staffPly)
            end
        end
    end)
end)

concommand.Add("sar_list_reports", function(ply, cmd, args)
    if IsValid(ply) and not SAR.IsStaff(ply) then return end
    
    local target = IsValid(ply) and ply or nil
    local count = table.Count(SAR.Reports)
    
    if count == 0 then
        if target then
            target:ChatPrint("[SAR] No active reports.")
        else
            print("[SAR] No active reports.")
        end
        return
    end
    
    local message = "[SAR] Active reports (" .. count .. "/" .. SAR.Config.MaxReportsOnScreen .. "):"
    if target then
        target:ChatPrint(message)
    else
        print(message)
    end
    
    for id, report in pairs(SAR.Reports) do
        local status = report.claimed and ("Claimed" .. report.claimer:Nick()) or "Unclaimed"
        local reporterName = IsValid(report.reporter) and report.reporter:Nick() or "Disconnected"
        local messageCount = #report.messages
        
        local info = string.format("  #%d - %s (%d messages) - %s", id, reporterName, messageCount, status)
        
        if target then
            target:ChatPrint(info)
        else
            print(info)
        end
    end
end)
