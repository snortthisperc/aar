-- Simple Admin Report - Shared Configuration

SAR = SAR or {}
SAR.Config = {}

-- Staff groups that can see and handle reports
SAR.Config.StaffGroups = {
    "superadmin",
    "your_staff_rank",
    "your_staff_rank",
    "your_staff_rank",
    "your_staff_rank"
}

-- Report Settings
SAR.Config.MaxReportsOnScreen = 5 -- Maximum number of reports visible at once
SAR.Config.AllowMultipleMessages = true -- Allow players to add messages to existing reports
SAR.Config.AutoCloseOldReports = false -- Automatically close oldest reports when limit is reached
SAR.Config.ReportCooldown = 2 -- Seconds between messages from same player
SAR.Config.MaxMessagesPerReport = 10 -- Maximum messages per report
SAR.Config.ReportCreateSound = "friends/message.wav" -- Notification for when reports are made

-- Staff Chat Settings
SAR.Config.AllowStaffToMakeSits = true -- Allow staff to create reports/sits
SAR.Config.StaffChatEnabled = true -- Enable staff chat system
SAR.Config.EnableStaffChatNotif = true -- Enable staff chat notifications (sound)
SAR.Config.StaffChatPrefix = "@" -- Prefix for staff chat messages (same as reports)
SAR.Config.StaffChatColor = Color(114, 137, 218) -- [Admin Chat] prefix color
SAR.Config.StaffChatUserColor = Color(255, 255, 255) -- Admin user color
SAR.Config.StaffChatMessageColor = Color(255, 255, 255) -- Message color
SAR.Config.NotificationSound = "friends/message.wav" -- Notification sound

-- Colors
SAR.Config.Colors = {
    Primary = Color(52, 152, 219),
    Success = Color(46, 204, 113),
    Warning = Color(241, 196, 15),
    Danger = Color(231, 76, 60),
    Dark = Color(52, 73, 94),
    Light = Color(236, 240, 241),
    White = Color(255, 255, 255),
    NewMessage = Color(155, 89, 182)
}

-- UI Settings
SAR.Config.UI = {
    Width = 400,
    Height = 400, 
    Margin = 10,
    AnimationTime = 0.3,
    MessageHeight = 15,
    MaxVisibleMessages = 4
}

function SAR.IsStaff(ply)
    if not IsValid(ply) then return false end
    
    for _, group in pairs(SAR.Config.StaffGroups) do
        if ply:IsUserGroup(group) then
            return true
        end
    end
    
    return false
end
