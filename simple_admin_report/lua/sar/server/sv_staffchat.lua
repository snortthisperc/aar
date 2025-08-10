-- Simple Admin Report - Staff Chat System

net.Receive("SAR_StaffChat", function(len, ply)
    if not SAR.IsStaff(ply) then return end
    
    local message = net.ReadString()
    if message == "" then return end
    
    SAR.SendStaffChatMessage(ply, message)
end)

hook.Add("PlayerSay", "SAR_StaffChatCommand", function(ply, text, team)
    if string.sub(text, 1, 2) == "@@" then
        if not SAR.IsStaff(ply) then
            ply:ChatPrint("You don't have permission to use staff chat.")
            return ""
        end
        
        local message = string.sub(text, 3)
        message = string.Trim(message)
        
        if message ~= "" then
            SAR.SendStaffChatMessage(ply, message)
        end
        
        return ""
    end
    
    if string.sub(text, 1, 7) == "!staff " then
        if not SAR.IsStaff(ply) then
            ply:ChatPrint("You don't have permission to use staff chat.")
            return ""
        end
        
        local message = string.sub(text, 8)
        message = string.Trim(message)
        
        if message ~= "" then
            SAR.SendStaffChatMessage(ply, message)
        end
        
        return ""
    end
end)
