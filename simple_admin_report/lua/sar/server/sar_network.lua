-- Simple Admin Report - Network Strings
-- This file ensures all network strings are registered properly

-- Report system
util.AddNetworkString("SAR_SendReport")
util.AddNetworkString("SAR_UpdateReports")
util.AddNetworkString("SAR_ClaimReport")
util.AddNetworkString("SAR_CloseReport")
util.AddNetworkString("SAR_AddMessage") 
util.AddNetworkString("SAR_NotifyNewMessage")

-- Admin actions
util.AddNetworkString("SAR_BringPlayer")
util.AddNetworkString("SAR_ReturnPlayer")
util.AddNetworkString("SAR_SpectatePlayer")

-- Staff chat
util.AddNetworkString("SAR_StaffChat")
util.AddNetworkString("SAR_StaffChatMessage")

-- Other possible network strings
util.AddNetworkString("SAR_Notification")
util.AddNetworkString("SAR_ReportUpdate")
util.AddNetworkString("SAR_ReportAction")

print("[SAR] Network strings registered successfully")
