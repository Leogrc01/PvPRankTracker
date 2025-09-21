-- Personal Rating Frame
local addonName, addon = ...

function PvPRankTracker:CreatePersonalRatingFrame()
    if self.personalFrame then
        self.personalFrame:Show()
        return
    end
    
    -- Create main frame
    local frame = CreateFrame("Frame", "PvPRankTrackerFrame", UIParent, "BackdropTemplate")
    frame:SetSize(250, 160)
    frame:SetPoint(
        self.db.profile.framePosition.point, 
        UIParent, 
        self.db.profile.framePosition.point, 
        self.db.profile.framePosition.x, 
        self.db.profile.framePosition.y
    )
    
    -- Set backdrop
    frame:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true,
        tileSize = 32,
        edgeSize = 32,
        insets = { left = 8, right = 8, top = 8, bottom = 8 }
    })
    frame:SetBackdropColor(0, 0, 0, 0.8)
    frame:SetBackdropBorderColor(0.4, 0.4, 0.4, 1)
    
    -- Make frame movable
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self) self:StartMoving() end)
    frame:SetScript("OnDragStop", function(self) 
        self:StopMovingOrSizing()
        PvPRankTracker:SaveFramePosition()
    end)
    
    -- Create title
    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", frame, "TOP", 0, -12)
    title:SetText("PvP Ratings")
    title:SetTextColor(1, 1, 1)
    frame.title = title
    
    -- Create close button
    local closeButton = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    closeButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -5, -5)
    closeButton:SetScript("OnClick", function() frame:Hide() end)
    
    -- Create rating displays
    local yOffset = -35
    local brackets = {"2v2", "3v3", "rbg", "solo-shuffle"}
    local bracketNames = {
        ["2v2"] = "2v2 Arena",
        ["3v3"] = "3v3 Arena", 
        ["rbg"] = "Rated BGs",
        ["solo-shuffle"] = "Solo Shuffle"
    }
    
    frame.ratingLabels = {}
    frame.ratingTexts = {}
    frame.ratingIcons = {}
    
    for _, bracket in ipairs(brackets) do
        -- Create bracket label
        local label = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        label:SetPoint("TOPLEFT", frame, "TOPLEFT", 15, yOffset)
        label:SetText(bracketNames[bracket] .. ":")
        label:SetTextColor(0.9, 0.9, 0.9)
        
        -- Create rating text
        local ratingText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        ratingText:SetPoint("LEFT", label, "RIGHT", 10, 0)
        ratingText:SetText("0 (Unranked)")
        
        -- Create rank icon
        local iconFrame = CreateFrame("Frame", nil, frame)
        iconFrame:SetSize(18, 18)
        iconFrame:SetPoint("LEFT", ratingText, "RIGHT", 5, 0)
        
        local iconTexture = iconFrame:CreateTexture(nil, "OVERLAY")
        iconTexture:SetAllPoints(iconFrame)
        iconTexture:SetTexture("Interface\\PvPRankBadges\\PvPRank01")
        iconTexture:SetTexCoord(0.1, 0.9, 0.1, 0.9)
        
        iconFrame.texture = iconTexture
        
        frame.ratingLabels[bracket] = label
        frame.ratingTexts[bracket] = ratingText
        frame.ratingIcons[bracket] = iconFrame
        
        yOffset = yOffset - 25
    end
    
    -- Create refresh button
    local refreshButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    refreshButton:SetSize(80, 22)
    refreshButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -10, 10)
    refreshButton:SetText("Refresh")
    refreshButton:SetScript("OnClick", function()
        PvPRankTracker:UpdatePersonalRatings()
        PvPRankTracker:UpdatePersonalRatingFrame()
    end)
    
    -- Store frame reference
    self.personalFrame = frame
    
    -- Initial update
    self:UpdatePersonalRatings()
    self:UpdatePersonalRatingFrame()
    
    frame:Show()
end

function PvPRankTracker:UpdatePersonalRatingFrame()
    if not self.personalFrame or not self.personalRatings then
        return
    end
    
    local frame = self.personalFrame
    local brackets = {"2v2", "3v3", "rbg", "solo-shuffle"}
    
    for _, bracket in ipairs(brackets) do
        local bracketData = self.personalRatings[bracket]
        if bracketData then
            -- Update rating text
            local ratingText = self:GetFormattedRating(bracketData)
            frame.ratingTexts[bracket]:SetText(ratingText)
            
            -- Update rank icon
            local rankData = bracketData.rank
            if rankData and rankData.icon then
                frame.ratingIcons[bracket].texture:SetTexture(rankData.icon)
                
                -- Add tooltip to icon
                frame.ratingIcons[bracket]:SetScript("OnEnter", function(self)
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:SetText(rankData.rank, 1, 1, 1)
                    
                    if bracketData.played > 0 then
                        local winRate = math.floor((bracketData.won / bracketData.played) * 100)
                        GameTooltip:AddLine(string.format("Games: %d-%d (%d%%)", 
                            bracketData.won, 
                            bracketData.played - bracketData.won, 
                            winRate), 1, 1, 0)
                    else
                        GameTooltip:AddLine("No games played this season", 0.7, 0.7, 0.7)
                    end
                    
                    GameTooltip:Show()
                end)
                
                frame.ratingIcons[bracket]:SetScript("OnLeave", function(self)
                    GameTooltip:Hide()
                end)
            end
        end
    end
end

function PvPRankTracker:HidePersonalRatingFrame()
    if self.personalFrame then
        self.personalFrame:Hide()
    end
end

function PvPRankTracker:SaveFramePosition()
    if not self.personalFrame then return end
    
    local point, _, _, xOfs, yOfs = self.personalFrame:GetPoint()
    self.db.profile.framePosition.point = point
    self.db.profile.framePosition.x = xOfs
    self.db.profile.framePosition.y = yOfs
end

-- Create a mini version for in-combat
function PvPRankTracker:CreateMiniRatingFrame()
    if self.miniFrame then
        return
    end
    
    local frame = CreateFrame("Frame", "PvPRankTrackerMiniFrame", UIParent, "BackdropTemplate")
    frame:SetSize(150, 80)
    frame:SetPoint("TOP", UIParent, "TOP", 0, -100)
    
    -- Set backdrop
    frame:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    })
    frame:SetBackdropColor(0, 0, 0, 0.9)
    frame:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)
    
    -- Show only highest rating
    local ratingText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    ratingText:SetPoint("CENTER", frame, "CENTER", 0, 10)
    ratingText:SetText("Highest: 0")
    
    local rankText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    rankText:SetPoint("CENTER", frame, "CENTER", 0, -10)
    rankText:SetText("Unranked")
    
    frame.ratingText = ratingText
    frame.rankText = rankText
    
    self.miniFrame = frame
    
    -- Auto-hide after 10 seconds
    C_Timer.After(10, function()
        if frame:IsShown() then
            frame:Hide()
        end
    end)
    
    return frame
end

function PvPRankTracker:UpdateMiniRatingFrame()
    if not self.miniFrame or not self.personalRatings then
        return
    end
    
    -- Find highest rating
    local highestRating = 0
    local highestBracket = ""
    
    for bracket, data in pairs(self.personalRatings) do
        if data.rating > highestRating then
            highestRating = data.rating
            highestBracket = bracket
        end
    end
    
    local rankData = self:GetRankFromRating(highestRating)
    local color = rankData.color
    
    self.miniFrame.ratingText:SetText(string.format("Highest: %d", highestRating))
    self.miniFrame.rankText:SetText(rankData.rank)
    self.miniFrame.rankText:SetTextColor(color[1], color[2], color[3])
end

-- Toggle between normal and mini frame based on combat status
function PvPRankTracker:ToggleFrameMode()
    if InCombatLockdown() then
        if self.personalFrame and self.personalFrame:IsShown() then
            self.personalFrame:Hide()
        end
        if not self.miniFrame then
            self:CreateMiniRatingFrame()
        end
        self:UpdateMiniRatingFrame()
        self.miniFrame:Show()
    else
        if self.miniFrame and self.miniFrame:IsShown() then
            self.miniFrame:Hide()
        end
        if self.db.profile.showPersonalFrame and self.personalFrame then
            self.personalFrame:Show()
        end
    end
end