-- Nameplate Handler for PvP Rank Icons
local addonName, addon = ...

-- Nameplate storage
PvPRankTracker.activeNameplates = {}

function PvPRankTracker:NAME_PLATE_UNIT_ADDED(event, unit)
    if not self.db.profile.enabled or not self.db.profile.showRankIcons then
        return
    end
    
    -- Get the nameplate frame
    local nameplate = C_NamePlate.GetNamePlateForUnit(unit)
    if not nameplate then return end
    
    -- Only handle enemy player nameplates
    if not UnitIsPlayer(unit) or UnitIsFriend("player", unit) then
        return
    end
    
    -- Create or update the rank icon
    self:CreateRankIcon(nameplate, unit)
    self.activeNameplates[nameplate] = unit
end

function PvPRankTracker:NAME_PLATE_UNIT_REMOVED(event, unit)
    local nameplate = C_NamePlate.GetNamePlateForUnit(unit)
    if nameplate and self.activeNameplates[nameplate] then
        self:RemoveRankIcon(nameplate)
        self.activeNameplates[nameplate] = nil
    end
end

function PvPRankTracker:CreateRankIcon(nameplate, unit)
    if not nameplate or not nameplate.UnitFrame then return end
    
    local unitFrame = nameplate.UnitFrame
    
    -- Remove existing rank icon if present
    if unitFrame.pvpRankIcon then
        unitFrame.pvpRankIcon:Hide()
        unitFrame.pvpRankIcon = nil
    end
    
    -- Get player GUID and rating
    local playerGUID = UnitGUID(unit)
    if not playerGUID then return end
    
    local rating = self:GetPlayerHighestRating(playerGUID)
    local rankData = self:GetRankFromRating(rating)
    
    -- Don't show icon for unranked players (optional)
    if rating == 0 and not self.db.profile.showUnranked then
        return
    end
    
    -- Create the rank icon frame
    local rankIcon = CreateFrame("Frame", nil, unitFrame)
    rankIcon:SetSize(20 * self.db.profile.iconScale, 20 * self.db.profile.iconScale)
    
    -- Create the icon texture
    local texture = rankIcon:CreateTexture(nil, "OVERLAY")
    texture:SetAllPoints(rankIcon)
    texture:SetTexture(rankData.icon)
    texture:SetTexCoord(0.1, 0.9, 0.1, 0.9) -- Crop the texture slightly
    
    rankIcon.texture = texture
    rankIcon.unit = unit
    rankIcon.playerGUID = playerGUID
    
    -- Position the icon relative to the health bar
    self:PositionRankIcon(rankIcon, unitFrame)
    
    -- Store reference
    unitFrame.pvpRankIcon = rankIcon
    
    -- Create tooltip
    self:SetupRankIconTooltip(rankIcon, rankData, rating)
    
    rankIcon:Show()
end

function PvPRankTracker:PositionRankIcon(rankIcon, unitFrame)
    -- Position the icon to the right of the health bar
    local healthBar = unitFrame.healthBar or unitFrame.HealthBar
    
    if healthBar then
        rankIcon:SetPoint("LEFT", healthBar, "RIGHT", 5, 0)
    else
        -- Fallback positioning
        rankIcon:SetPoint("TOPLEFT", unitFrame, "TOPRIGHT", 5, -5)
    end
end

function PvPRankTracker:SetupRankIconTooltip(rankIcon, rankData, rating)
    rankIcon:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("PvP Rank", 1, 1, 1)
        
        if rating > 0 then
            local color = rankData.color
            GameTooltip:AddLine(string.format("%s (%d rating)", 
                rankData.rank, rating), color[1], color[2], color[3])
        else
            GameTooltip:AddLine("Unranked", 0.5, 0.5, 0.5)
        end
        
        GameTooltip:Show()
    end)
    
    rankIcon:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
    end)
end

function PvPRankTracker:RemoveRankIcon(nameplate)
    if nameplate and nameplate.UnitFrame and nameplate.UnitFrame.pvpRankIcon then
        nameplate.UnitFrame.pvpRankIcon:Hide()
        nameplate.UnitFrame.pvpRankIcon = nil
    end
end

-- Update all visible nameplate icons
function PvPRankTracker:UpdateAllNameplateIcons()
    if not self.db.profile.enabled or not self.db.profile.showRankIcons then
        return
    end
    
    for nameplate, unit in pairs(self.activeNameplates) do
        if nameplate and nameplate.UnitFrame and UnitExists(unit) then
            self:CreateRankIcon(nameplate, unit)
        end
    end
end

-- Hook into nameplate updates
function PvPRankTracker:HookNameplateEvents()
    -- Hook CompactUnitFrame updates if needed
    hooksecurefunc("CompactUnitFrame_UpdateHealthBorder", function(frame)
        if frame and frame:GetParent() and frame:GetParent().pvpRankIcon then
            -- Reposition icon if health bar changes
            local rankIcon = frame:GetParent().pvpRankIcon
            self:PositionRankIcon(rankIcon, frame:GetParent())
        end
    end)
end

-- Combat log event handler for more accurate rating detection
function PvPRankTracker:COMBAT_LOG_EVENT_UNFILTERED()
    local timestamp, subevent, _, sourceGUID, sourceName, sourceFlags, sourceRaidFlags = CombatLogGetCurrentEventInfo()
    
    -- Track PvP kills/deaths for rating estimation
    if subevent == "PARTY_KILL" and sourceGUID then
        -- This could be used to track PvP performance for rating estimation
        -- Implementation would depend on specific tracking requirements
    end
end

-- Alternative method using target inspection
function PvPRankTracker:UpdateTargetRank()
    if not UnitExists("target") or not UnitIsPlayer("target") or UnitIsFriend("player", "target") then
        return
    end
    
    local targetGUID = UnitGUID("target")
    if not targetGUID then return end
    
    -- Try to get more accurate rating data when targeting a player
    -- This is where you might integrate with external rating APIs
    local nameplate = C_NamePlate.GetNamePlateForUnit("target")
    if nameplate then
        self:CreateRankIcon(nameplate, "target")
    end
end

-- Clean up on disable
function PvPRankTracker:CleanupNameplates()
    for nameplate, unit in pairs(self.activeNameplates) do
        self:RemoveRankIcon(nameplate)
    end
    self.activeNameplates = {}
end