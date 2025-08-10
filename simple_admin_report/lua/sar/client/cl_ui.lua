-- Simple Admin Report - Client UI

SAR.UI = SAR.UI or {}
SAR.UI.Panels = SAR.UI.Panels or {}
SAR.UI.AvatarCache = SAR.UI.AvatarCache or {}

surface.CreateFont("SAR_Header", {
    font = "Roboto",
    size = 18,
    weight = 700,
    antialias = true,
    shadow = true
})

surface.CreateFont("SAR_Normal", {
    font = "Roboto",
    size = 15,
    weight = 500,
    antialias = true
})

surface.CreateFont("SAR_Small", {
    font = "Roboto",
    size = 13,
    weight = 400,
    antialias = true
})

surface.CreateFont("SAR_Badge", {
    font = "Roboto",
    size = 11,
    weight = 800,
    antialias = true
})

SAR.UI.Colors = {
    Background = Color(47, 49, 54),
    Secondary = Color(64, 68, 75),
    Text = Color(255, 255, 255),
    TextDim = Color(185, 187, 190),
    Accent = Color(114, 137, 218),
    Green = Color(67, 181, 129),
    Yellow = Color(250, 166, 26),
    Red = Color(240, 71, 71),
    Hover = Color(79, 84, 92),
    Mention = Color(250, 166, 26, 20),
    Shadow = Color(30, 30, 30, 100),
    Separator = Color(79, 84, 92, 100)
}

local function PreloadIcons()
    SAR.UI.Icons = {
        Bring = Material("materials/uiicons/bring_icon.png", "smooth"),
        Return = Material("materials/uiicons/return_icon.png", "smooth"),
        Spectate = Material("materials/uiicons/spectate_icon.png", "smooth"),
        Close = Material("materials/uiicons/close_icon.png", "smooth"),
        Claim = Material("materials/uiicons/claim_icon.png", "smooth")
    }
end
hook.Add("Initialize", "SAR_PreloadIcons", PreloadIcons)

local blur = Material("pp/blurscreen")
function SAR.UI.DrawBlurredBackground(panel, x, y, w, h, blur_amount)
    local x, y = panel:LocalToScreen(x, y)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(blur)
    
    for i = 1, blur_amount do
        blur:SetFloat("$blur", (i / blur_amount) * 5)
        blur:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(x * -1, y * -1, ScrW(), ScrH())
    end
end

function SAR.UI.CreateButton(parent, icon, text, tooltip, x, y, w, h, color, clickFunc)
    local button = vgui.Create("DButton", parent)
    button:SetPos(x, y)
    button:SetSize(w, h)
    button:SetText("")
    button:SetTooltip(tooltip)
    
    button.HoverAlpha = 0
    button.TargetAlpha = 0
    
    button.Paint = function(self, width, height)
        local bgColor = SAR.UI.Colors.Secondary
        draw.RoundedBox(4, 0, 0, width, height, bgColor)
        
        if self:IsHovered() then
            self.TargetAlpha = 30
        else
            self.TargetAlpha = 0
        end
        
        self.HoverAlpha = Lerp(FrameTime() * 10, self.HoverAlpha, self.TargetAlpha)
        
        if self.HoverAlpha > 0 then
            draw.RoundedBox(4, 0, 0, width, height, Color(255, 255, 255, self.HoverAlpha))
        end
        
        if color then
            surface.SetDrawColor(color)
            surface.DrawRect(0, 0, 3, height)
        end
        
        if self:IsDown() then
            draw.RoundedBox(4, 0, 0, width, height, Color(0, 0, 0, 50))
        end
    end
    
    button.DoClick = function()
        surface.PlaySound("ui/buttonclick.wav")
        if clickFunc then clickFunc() end
    end
    
    if icon then
        local iconSize = 16
        local iconPanel = vgui.Create("DImage", button)
        iconPanel:SetSize(iconSize, iconSize)
        iconPanel:SetPos(8, (h - iconSize) / 2)
        iconPanel:SetMaterial(icon)
        
        if color == SAR.UI.Colors.Yellow or color == SAR.UI.Colors.Red then
            iconPanel.PulseAmount = 0
            iconPanel.Think = function(self)
                self.PulseAmount = (self.PulseAmount + FrameTime() * 2) % 1
                local pulse = math.sin(self.PulseAmount * math.pi * 2) * 0.1 + 0.9
                self:SetAlpha(255 * pulse)
            end
        end
    end
    
    if text then
        local label = vgui.Create("DLabel", button)
        label:SetText(text)
        label:SetFont("SAR_Normal")
        label:SetTextColor(SAR.UI.Colors.Text)
        label:SizeToContents()
        
        local textX = icon and 30 or 10
        label:SetPos(textX, (h - label:GetTall()) / 2)
    end
    
    return button
end

function SAR.UI.CreateBadge(parent, text, x, y, color)
    local badge = vgui.Create("DPanel", parent)
    local textWidth = surface.GetTextSize(text)
    badge:SetSize(textWidth + 12, 16)
    badge:SetPos(x, y)
    
    badge.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, color)
        draw.SimpleText(text, "SAR_Badge", w/2, h/2, SAR.UI.Colors.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    return badge
end
    
function SAR.UI.GetPlayerAvatar(panel, steamID64, size, x, y)
    if not steamID64 or steamID64 == "" then return nil end
    
    local avatarImage = vgui.Create("AvatarImage", panel)
    avatarImage:SetSize(size, size)
    avatarImage:SetPos(x, y)
    avatarImage:SetSteamID(steamID64, size)
    
    -- Create a loading indicator that will be visible until the avatar loads
    local loadingPanel = vgui.Create("DPanel", panel)
    loadingPanel:SetSize(size, size)
    loadingPanel:SetPos(x, y)
    loadingPanel.Paint = function(self, w, h)
        draw.RoundedBox(size/2, 0, 0, w, h, Color(47, 49, 54))
        draw.SimpleText("...", "SAR_Header", w/2, h/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Check if avatar loaded successfully
    timer.Simple(1, function()
        if IsValid(loadingPanel) then
            loadingPanel:Remove()
        end
    end)
    
    return avatarImage
end

function SAR.UI.CreateReportPanel(report)
    local panelWidth = SAR.Config.UI.Width
    local panelHeight = 90 -- Base height
    local messageCount = #report.messages
    
    -- Calculate total message height
    local totalMessageHeight = 0
    local messageHeights = {}
    
    for i, msgData in ipairs(report.messages) do
        surface.SetFont("SAR_Normal")
        local textWidth = panelWidth - 140
        local wrappedText = msgData.text
        local textHeight = draw.GetFontHeight("SAR_Normal")
        
        -- Calculate wrapped height based on text width
        local textLines = 1
        if string.len(wrappedText) > 0 then
            textLines = math.ceil(surface.GetTextSize(wrappedText) / textWidth)
            textLines = math.max(1, textLines)
        end
        
        local msgHeight = math.max(24, textLines * 18) -- Minimum 24px height, 18px per line
        messageHeights[i] = msgHeight
        totalMessageHeight = totalMessageHeight + msgHeight
    end
    
    -- Calculate visible message area height
    local visibleMessageHeight = math.min(totalMessageHeight, SAR.Config.UI.MaxVisibleMessages * 24)
    if visibleMessageHeight > 0 then
        panelHeight = panelHeight + visibleMessageHeight
    end
    
    -- Add height for buttons
    panelHeight = panelHeight + 45
    
    -- Create main panel
    local panel = vgui.Create("DPanel")
    panel:SetSize(panelWidth, panelHeight)
    panel:SetPos(SAR.Config.UI.Margin, SAR.Config.UI.Margin)
    
    panel.Paint = function(self, w, h)
        -- Drop shadow
        local shadowSize = 3
        for i = 1, shadowSize do
            local alpha = 20 - (i * 5)
            draw.RoundedBox(8, -i, i, w + (i * 2), h, Color(0, 0, 0, alpha))
        end
        
        -- Main background
        draw.RoundedBox(6, 0, 0, w, h, SAR.UI.Colors.Background)
        
        -- Header area
        draw.RoundedBoxEx(6, 0, 0, w, 34, SAR.UI.Colors.Secondary, true, true, false, false)
        
        -- Status color
        local statusColor = SAR.UI.Colors.Accent
        if report.claimed then
            if report.hasNewMessages then
                statusColor = SAR.UI.Colors.Yellow -- Show yellow for claimed reports with new messages
            else
                statusColor = SAR.UI.Colors.Green
            end
        elseif report.hasNewMessages then
            statusColor = SAR.UI.Colors.Yellow
        end
        
        -- Left border accent
        surface.SetDrawColor(statusColor)
        surface.DrawRect(0, 0, 3, h)
        
        -- Bottom separator
        surface.SetDrawColor(SAR.UI.Colors.Separator)
        surface.DrawLine(10, h - 40, w - 10, h - 40)
    end
    
    -- Report header
    local headerLabel = vgui.Create("DLabel", panel)
    headerLabel:SetPos(12, 7)
    headerLabel:SetSize(panelWidth - 130, 20)
    headerLabel:SetText("Report #" .. report.id)
    headerLabel:SetTextColor(SAR.UI.Colors.Text)
    headerLabel:SetFont("SAR_Header")
    
    -- New message badge
    if report.hasNewMessages then
        SAR.UI.CreateBadge(panel, "New Message", panelWidth - 120, 7, SAR.UI.Colors.Yellow)
    end
    
    -- Timestamp
    local timeLabel = vgui.Create("DLabel", panel)
    timeLabel:SetPos(panelWidth - 80, 7)
    timeLabel:SetSize(70, 16)
    timeLabel:SetText(os.date("%H:%M", report.time))
    timeLabel:SetTextColor(SAR.UI.Colors.TextDim)
    timeLabel:SetFont("SAR_Small")
    timeLabel:SetContentAlignment(6)
    
    -- Reporter avatar
    local avatarPanel = vgui.Create("DPanel", panel)
    avatarPanel:SetPos(12, 40)
    avatarPanel:SetSize(36, 36)
    
    -- Get player color for avatar background (fallback)
    local playerColor = Color(114, 137, 218) -- Default color
    if IsValid(report.reporter) and report.reporter.GetPlayerColor then
        local vecColor = report.reporter:GetPlayerColor()
        playerColor = Color(vecColor.x * 255, vecColor.y * 255, vecColor.z * 255)
    end
    
    -- Try to get Steam avatar
    local avatarImage = nil
    if IsValid(report.reporter) then
        local steamID64 = report.reporter:SteamID64()
        if steamID64 and steamID64 ~= "" then
            avatarImage = vgui.Create("AvatarImage", avatarPanel)
            avatarImage:SetSize(36, 36)
            avatarImage:SetPos(0, 0)
            avatarImage:SetSteamID(steamID64, 36)
        end
    end
    
    -- Fallback avatar if Steam avatar fails
    avatarPanel.Paint = function(self, w, h)
        -- Only paint if no avatar image or avatar failed to load
        if not avatarImage or not IsValid(avatarImage) then
            -- Outer circle
            draw.RoundedBox(w/2, 0, 0, w, h, Color(30, 30, 30, 100))
            
            -- Inner circle with player color
            draw.RoundedBox(w/2, 2, 2, w-4, h-4, playerColor)
            
            -- Text (initial)
            local initial = string.upper(string.sub((IsValid(report.reporter) and report.reporter:Nick() or "?"), 1, 1))
            draw.SimpleText(initial, "SAR_Header", w/2, h/2, SAR.UI.Colors.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        
        -- Online status indicator
        if IsValid(report.reporter) then
            draw.RoundedBox(5, w-8, h-8, 10, 10, SAR.UI.Colors.Green)
            draw.RoundedBox(5, w-7, h-7, 8, 8, Color(67, 181, 129))
        else
            draw.RoundedBox(5, w-8, h-8, 10, 10, SAR.UI.Colors.Red)
            draw.RoundedBox(5, w-7, h-7, 8, 8, Color(240, 71, 71))
        end
    end
    
    -- Reporter name
    local reporterLabel = vgui.Create("DLabel", panel)
    reporterLabel:SetPos(55, 40)
    reporterLabel:SetSize(panelWidth - 70, 18)
    reporterLabel:SetText(IsValid(report.reporter) and report.reporter:Nick() or "Disconnected")
    reporterLabel:SetTextColor(SAR.UI.Colors.Text)
    reporterLabel:SetFont("SAR_Header")
    
    -- Reporter status
    local statusLabel = vgui.Create("DLabel", panel)
    statusLabel:SetPos(55, 58)
    statusLabel:SetSize(panelWidth - 70, 16)
    
    local statusText = IsValid(report.reporter) and " " or "Offline"
    if IsValid(report.reporter) and report.reporter.GetUserGroup then
        statusText = statusText .. " • " .. report.reporter:GetUserGroup()
    end
    
    statusLabel:SetText(statusText)
    statusLabel:SetTextColor(SAR.UI.Colors.TextDim)
    statusLabel:SetFont("SAR_Small")
    
    -- Messages panel
    local messagesPanel = vgui.Create("DScrollPanel", panel)
    messagesPanel:SetPos(55, 80)
    messagesPanel:SetSize(panelWidth - 70, visibleMessageHeight)
    
    -- Custom scrollbar
    local sbar = messagesPanel:GetVBar()
    sbar:SetWide(6)
    function sbar:Paint(w, h) draw.RoundedBox(3, 0, 0, w, h, Color(47, 49, 54, 100)) end
    function sbar.btnUp:Paint(w, h) draw.RoundedBox(3, 0, 0, w, h, SAR.UI.Colors.Secondary) end
    function sbar.btnDown:Paint(w, h) draw.RoundedBox(3, 0, 0, w, h, SAR.UI.Colors.Secondary) end
    function sbar.btnGrip:Paint(w, h) draw.RoundedBox(3, 0, 0, w, h, SAR.UI.Colors.Accent) end
    
    -- Add messages
    local yOffset = 0
    for i, msgData in ipairs(report.messages) do
        local msgHeight = messageHeights[i]
        
        -- Message container
        local msgContainer = vgui.Create("DPanel", messagesPanel)
        msgContainer:SetPos(0, yOffset)
        msgContainer:SetSize(panelWidth - 80, msgHeight)
        msgContainer.Paint = function(self, w, h)
            -- Highlight newest message
            if i == messageCount and report.hasNewMessages then
                draw.RoundedBox(4, -5, 0, w + 5, h, SAR.UI.Colors.Mention)
            end
        end
        
        -- Message text
        local msgText = vgui.Create("DTextEntry", msgContainer)
        msgText:SetPos(0, 1)
        msgText:SetSize(panelWidth - 140, msgHeight - 2)
        msgText:SetText(msgData.text)
        msgText:SetFont("SAR_Normal")
        msgText:SetTextColor(i == messageCount and report.hasNewMessages and SAR.UI.Colors.Yellow or SAR.UI.Colors.Text)
        msgText:SetMultiline(true)
        msgText:SetEditable(false)
        msgText:SetDrawBorder(false)
        msgText:SetDrawBackground(false)
        msgText:SetCursorColor(Color(0, 0, 0, 0))
        msgText:SetHighlightColor(Color(0, 0, 0, 0))
        
        -- Message timestamp
        local msgTime = vgui.Create("DLabel", msgContainer)
        msgTime:SetPos(panelWidth - 130, 3)
        msgTime:SetSize(50, 16)
        msgTime:SetText(os.date("%H:%M", msgData.time))
        msgTime:SetTextColor(SAR.UI.Colors.TextDim)
        msgTime:SetFont("SAR_Small")
        msgTime:SetContentAlignment(6)
        
        -- Update y offset for next message
        yOffset = yOffset + msgHeight
    end
    
    -- Action buttons
    local buttonY = panelHeight - 35
    local buttonHeight = 30
    
    if not report.claimed then
        -- Claim button
        local claimBtn = SAR.UI.CreateButton(
            panel, 
            SAR.UI.Icons.Claim, 
            "Claim Report", 
            "Claim this report", 
            12, 
            buttonY, 
            panelWidth - 24, 
            buttonHeight, 
            SAR.UI.Colors.Green, 
            function() SAR.ClaimReport(report.id) end
        )
    else
        -- Claimed label
        local claimerLabel = vgui.Create("DLabel", panel)
        claimerLabel:SetPos(12, buttonY - 20)
        claimerLabel:SetSize(panelWidth - 24, 16)
        claimerLabel:SetText("Claimed")
        claimerLabel:SetTextColor(SAR.UI.Colors.Green)
        claimerLabel:SetFont("SAR_Badge")
        
        -- Action buttons for claimer
        if report.claimer == LocalPlayer() then
            local buttonWidth = (panelWidth - 36) / 4
            
            -- Close button
            SAR.UI.CreateButton(
                panel, 
                SAR.UI.Icons.Close, 
                "Close", 
                "Close this report", 
                12, 
                buttonY, 
                buttonWidth, 
                buttonHeight, 
                SAR.UI.Colors.Red, 
                function() SAR.CloseReport(report.id) end
            )
            
            -- Bring button
            SAR.UI.CreateButton(
                panel, 
                SAR.UI.Icons.Bring, 
                "Bring", 
                "Bring player to you", 
                15 + buttonWidth, 
                buttonY, 
                buttonWidth, 
                buttonHeight, 
                SAR.UI.Colors.Yellow, 
                function() SAR.BringPlayer(report.id) end
            )
            
            -- Return button
            SAR.UI.CreateButton(
                panel, 
                SAR.UI.Icons.Return, 
                "Return", 
                "Return player to previous position", 
                18 + buttonWidth * 2, 
                buttonY, 
                buttonWidth, 
                buttonHeight, 
                SAR.UI.Colors.Accent, 
                function() SAR.ReturnPlayer(report.id) end
            )
            
            -- Spectate button
            SAR.UI.CreateButton(
                panel, 
                SAR.UI.Icons.Spectate, 
                "Spectate", 
                "Spectate this player", 
                21 + buttonWidth * 3, 
                buttonY, 
                buttonWidth, 
                buttonHeight, 
                SAR.UI.Colors.Secondary, 
                function() SAR.SpectatePlayer(report.id) end
            )
        else
            -- Claimed by someone else
            SAR.UI.CreateButton(
                panel, 
                nil, 
                "Claimed by " .. (IsValid(report.claimer) and report.claimer:Nick() or "Unknown"), 
                "This report is being handled", 
                12, 
                buttonY, 
                panelWidth - 24, 
                buttonHeight, 
                SAR.UI.Colors.Green, 
                function() end
            )
        end
    end
    
    -- Hover and animation effects
    panel.OriginalHeight = panelHeight
    panel.TargetHeight = panelHeight
    panel.AnimationSpeed = 8
    panel.HoverAlpha = 0
    panel.TargetAlpha = 0
    
    panel.Think = function(self)
        if self:IsHovered() then
            self.TargetHeight = self.OriginalHeight + 5
            self.TargetAlpha = 20
        else
            self.TargetHeight = self.OriginalHeight
            self.TargetAlpha = 0
        end
        
        local currentHeight = self:GetTall()
        if currentHeight ~= self.TargetHeight then
            local newHeight = Lerp(FrameTime() * self.AnimationSpeed, currentHeight, self.TargetHeight)
            self:SetTall(newHeight)
        end
        
        self.HoverAlpha = Lerp(FrameTime() * 5, self.HoverAlpha, self.TargetAlpha)
    end
    
    -- Pulse effect for new messages
    if report.hasNewMessages and not report.claimed then
        panel.PulseAmount = 0
        panel.OldPaint = panel.Paint
        
        panel.Paint = function(self, w, h)
            self.OldPaint(self, w, h)
            
            self.PulseAmount = (self.PulseAmount + FrameTime() * 2) % 1
            local pulse = math.sin(self.PulseAmount * math.pi * 2) * 0.5 + 0.5
            local pulseColor = Color(
                SAR.UI.Colors.Yellow.r,
                SAR.UI.Colors.Yellow.g,
                SAR.UI.Colors.Yellow.b,
                20 + (20 * pulse)
            )
            
            draw.RoundedBox(6, 0, 0, w, h, pulseColor)
        end
    end
    
    return panel
end

function SAR.UI.UpdateReports()
    for _, panel in pairs(SAR.UI.Panels) do
        if IsValid(panel) then
            panel:AlphaTo(0, 0.2, 0, function()
                if IsValid(panel) then
                    panel:Remove()
                end
            end)
        end
    end
    
    SAR.UI.Panels = {}
    
    if not SAR.IsStaff(LocalPlayer()) then return end
    
    local sortedReports = {}
    for _, report in pairs(SAR.ClientReports or {}) do
        table.insert(sortedReports, report)
    end
    
    table.sort(sortedReports, function(a, b)
        if not a.claimed and a.hasNewMessages and (b.claimed or not b.hasNewMessages) then
            return true
        end
        if not b.claimed and b.hasNewMessages and (a.claimed or not a.hasNewMessages) then
            return false
        end
        
        if not a.claimed and b.claimed then
            return true
        end
        if a.claimed and not b.claimed then
            return false
        end
        
        return (a.lastUpdate or a.time) > (b.lastUpdate or b.time)
    end)
    
    local yOffset = SAR.Config.UI.Margin
    local visibleCount = 0
    
    for _, report in ipairs(sortedReports) do
        if visibleCount >= SAR.Config.MaxReportsOnScreen then
            break
        end
        
        local panel = SAR.UI.CreateReportPanel(report)
        panel:SetPos(SAR.Config.UI.Margin, yOffset)
        
        table.insert(SAR.UI.Panels, panel)
        
        yOffset = yOffset + panel:GetTall() + SAR.Config.UI.Margin
        visibleCount = visibleCount + 1
    end
end

local lastNotificationTime = 0
hook.Add("Think", "SAR_NewMessageNotification", function()
    if not SAR.IsStaff(LocalPlayer()) then return end
    if CurTime() - lastNotificationTime < 600 then return end
    
    for _, report in pairs(SAR.ClientReports or {}) do
        if report.hasNewMessages and not report.claimed then
            surface.PlaySound(SAR.Config.ReportCreateSound)
            lastNotificationTime = CurTime()
            break
        end
    end
end)

hook.Add("InitPostEntity", "SAR_InitUI", function()
    timer.Simple(1, function()
        SAR.UI.UpdateReports()
    end)
end)

function SAR.UI.AnimateNewReport(panel)
    panel:SetAlpha(0)
    panel:SetPos(panel:GetX() - 20, panel:GetY())
    
    panel:AlphaTo(255, 0.3, 0)
    panel:MoveTo(panel:GetX() + 20, panel:GetY(), 0.3, 0, -1)
end

local originalUpdateReports = SAR.UI.UpdateReports
function SAR.UI.UpdateReports()
    local oldPanelCount = #SAR.UI.Panels
    originalUpdateReports()
    
    if #SAR.UI.Panels > oldPanelCount then
        for i = oldPanelCount + 1, #SAR.UI.Panels do
            if IsValid(SAR.UI.Panels[i]) then
                SAR.UI.AnimateNewReport(SAR.UI.Panels[i])
            end
        end
    end
end

hook.Add("Think", "SAR_KeyboardShortcuts", function()
    if not SAR.IsStaff(LocalPlayer()) or not input.IsKeyDown(KEY_LALT) then return end
    
    if input.IsKeyDown(KEY_C) and not SAR.KeyPressed then
        SAR.KeyPressed = true
        
        for _, report in pairs(SAR.ClientReports or {}) do
            if not report.claimed then
                SAR.ClaimReport(report.id)
                break
            end
        end
        
        timer.Simple(0.5, function() SAR.KeyPressed = false end)
    end
end)
