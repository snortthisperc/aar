-- Simple Admin Report - Client Main

SAR.ClientReports = SAR.ClientReports or {}

net.Receive("SAR_UpdateReports", function()
    SAR.ClientReports = net.ReadTable()
    
    if SAR.UI and SAR.UI.UpdateReports then
        SAR.UI.UpdateReports()
    end

    surface.PlaySound(SAR.Config.ReportCreateSound)
end)

net.Receive("SAR_StaffChat", function()
    local sender = net.ReadEntity()
    local message = net.ReadString()
    
    if not IsValid(sender) then return end
    
    local formattedMsg = {
        SAR.Config.StaffChatColor, "[Admin Chat] ",
        SAR.Config.StaffChatUserColor, sender:Nick(),
        Color(200, 200, 200), ": ",
        SAR.Config.StaffChatMessageColor, message
    }
    
    chat.AddText(unpack(formattedMsg))
    if SAR.Config.EnableStaffChatNotif then
    surface.PlaySound(SAR.Config.NotificationSound)
    end
end)

net.Receive("SAR_NotifyNewMessage", function()
    local reportId = net.ReadInt(32)
    
    -- Play a notification sound
    surface.PlaySound("friends/message.wav")
    
    -- Show a notification
    notification.AddLegacy("New message in report #" .. reportId, NOTIFY_HINT, 4)
end)

function SAR.ClaimReport(reportId)
    net.Start("SAR_ClaimReport")
    net.WriteInt(reportId, 32)
    net.SendToServer()
end

function SAR.CloseReport(reportId)
    net.Start("SAR_CloseReport")
    net.WriteInt(reportId, 32)
    net.SendToServer()
end

function SAR.BringPlayer(reportId)
    net.Start("SAR_BringPlayer")
    net.WriteInt(reportId, 32)
    net.SendToServer()
end

function SAR.ReturnPlayer(reportId)
    net.Start("SAR_ReturnPlayer")
    net.WriteInt(reportId, 32)
    net.SendToServer()
end

function SAR.SpectatePlayer(reportId)
    net.Start("SAR_SpectatePlayer")
    net.WriteInt(reportId, 32)
    net.SendToServer()
end
