-- Community Database System for PvP Ratings
-- This works around WoW's HTTP limitations using guild/addon communication
local addonName, addon = ...

PvPRankTracker.CommunityDB = {}
PvPRankTracker.CommunityDB.data = {}
PvPRankTracker.CommunityDB.version = "1.0"

-- Communication channels
local ADDON_MESSAGE_PREFIX = "PvPRankTracker"
local CHANNEL_GUILD = "GUILD"
local CHANNEL_RAID = "RAID"
local CHANNEL_PARTY = "PARTY"
local CHANNEL_WHISPER = "WHISPER"

-- Data sharing configuration
PvPRankTracker.CommunityDB.config = {
    shareData = true,
    acceptData = true,
    maxEntries = 1000,
    dataTimeout = 7200, -- 2 hours
    autoShare = true,
    shareChannels = {
        guild = true,
        raid = false,
        party = false
    },
    trustedPlayers = {}, -- Players we trust data from
    rateLimitSharing = 30 -- seconds between shares
}

-- Initialize community database
function PvPRankTracker:InitializeCommunityDB()
    -- Register addon communication
    C_ChatInfo.RegisterAddonMessagePrefix(ADDON_MESSAGE_PREFIX)
    
    -- Load saved community data
    if PvPRankTrackerDB and PvPRankTrackerDB.communityData then
        self.CommunityDB.data = PvPRankTrackerDB.communityData
        self:CleanOldCommunityData()
    end
    
    -- Register events for communication
    self:RegisterEvent("CHAT_MSG_ADDON")
    self:RegisterEvent("GROUP_ROSTER_UPDATE")
    self:RegisterEvent("GUILD_ROSTER_UPDATE")
    
    self:Print("Community database initialized. " .. self:GetCommunityDataStats())
end

-- Clean old data from community database
function PvPRankTracker:CleanOldCommunityData()
    local now = GetTime()
    local cleaned = 0
    
    for playerKey, data in pairs(self.CommunityDB.data) do
        if data.timestamp and (now - data.timestamp) > self.CommunityDB.config.dataTimeout then
            self.CommunityDB.data[playerKey] = nil
            cleaned = cleaned + 1
        end
    end
    
    if cleaned > 0 then
        self:Debug(string.format("Cleaned %d old community entries", cleaned))
    end
end

-- Get community data statistics
function PvPRankTracker:GetCommunityDataStats()
    local count = 0
    for _ in pairs(self.CommunityDB.data) do count = count + 1 end
    return string.format("Community DB: %d player entries", count)
end

-- Get player rating from community database
function PvPRankTracker:GetPlayerRatingFromCommunity(playerName, realm)
    if not self.CommunityDB.config.acceptData then
        return nil
    end
    
    local key = (playerName .. "-" .. (realm or GetRealmName())):lower()
    local data = self.CommunityDB.data[key]
    
    if not data then return nil end
    
    -- Check if data is still valid
    local now = GetTime()
    if data.timestamp and (now - data.timestamp) > self.CommunityDB.config.dataTimeout then
        self.CommunityDB.data[key] = nil
        return nil
    end
    
    -- Return highest rating
    local highestRating = 0
    if data.ratings then
        for bracket, info in pairs(data.ratings) do
            if info.rating and info.rating > highestRating then
                highestRating = info.rating
            end
        end
    end
    
    return highestRating
end

-- Share your own ratings with the community
function PvPRankTracker:SharePersonalRatings()
    if not self.CommunityDB.config.shareData or not self.CommunityDB.config.autoShare then
        return
    end
    
    -- Rate limit sharing
    if self.lastShareTime and (GetTime() - self.lastShareTime) < self.CommunityDB.config.rateLimitSharing then
        return
    end
    
    local ratings = self:GetPersonalRatings()
    if not ratings then return end
    
    local playerName = UnitName("player")
    local realm = GetRealmName()
    
    -- Prepare data to share
    local shareData = {
        name = playerName,
        realm = realm,
        ratings = {},
        timestamp = GetTime(),
        version = self.CommunityDB.version
    }
    
    -- Only share brackets with actual ratings
    for bracket, data in pairs(ratings) do
        if data.rating and data.rating > 0 then
            shareData.ratings[bracket] = {
                rating = data.rating,
                played = data.played,
                won = data.won
            }
        end
    end
    
    -- Only share if we have meaningful data
    if next(shareData.ratings) then
        self:BroadcastRatingData(shareData)
        self.lastShareTime = GetTime()
        
        -- Also store in our own database
        local key = (playerName .. "-" .. realm):lower()
        self.CommunityDB.data[key] = shareData
        self:SaveCommunityData()
    end
end

-- Broadcast rating data to appropriate channels
function PvPRankTracker:BroadcastRatingData(data)
    local message = self:EncodeRatingData(data)
    if not message or #message > 250 then -- WoW message limit
        self:Debug("Message too long for sharing: " .. (#message or 0) .. " chars")
        return
    end
    
    -- Share to enabled channels
    if self.CommunityDB.config.shareChannels.guild and IsInGuild() then
        C_ChatInfo.SendAddonMessage(ADDON_MESSAGE_PREFIX, message, CHANNEL_GUILD)
        self:Debug("Shared ratings to guild")
    end
    
    if self.CommunityDB.config.shareChannels.raid and IsInRaid() then
        C_ChatInfo.SendAddonMessage(ADDON_MESSAGE_PREFIX, message, CHANNEL_RAID)
        self:Debug("Shared ratings to raid")
    end
    
    if self.CommunityDB.config.shareChannels.party and IsInGroup() and not IsInRaid() then
        C_ChatInfo.SendAddonMessage(ADDON_MESSAGE_PREFIX, message, CHANNEL_PARTY)
        self:Debug("Shared ratings to party")
    end
end

-- Encode rating data for transmission
function PvPRankTracker:EncodeRatingData(data)
    -- Simple encoding: NAME|REALM|BRACKET:RATING:WON:PLAYED|...
    local parts = {
        "RATING", -- Message type
        data.name,
        data.realm,
        tostring(data.timestamp)
    }
    
    for bracket, info in pairs(data.ratings) do
        if info.rating and info.rating > 0 then
            table.insert(parts, string.format("%s:%d:%d:%d", 
                bracket, info.rating, info.won or 0, info.played or 0))
        end
    end
    
    return table.concat(parts, "|")
end

-- Decode received rating data
function PvPRankTracker:DecodeRatingData(message)
    local parts = {strsplit("|", message)}
    
    if #parts < 4 or parts[1] ~= "RATING" then
        return nil
    end
    
    local data = {
        name = parts[2],
        realm = parts[3],
        timestamp = tonumber(parts[4]) or GetTime(),
        ratings = {}
    }
    
    -- Parse rating data
    for i = 5, #parts do
        local ratingParts = {strsplit(":", parts[i])}
        if #ratingParts >= 2 then
            local bracket = ratingParts[1]
            local rating = tonumber(ratingParts[2])
            local won = tonumber(ratingParts[3]) or 0
            local played = tonumber(ratingParts[4]) or 0
            
            if bracket and rating then
                data.ratings[bracket] = {
                    rating = rating,
                    won = won,
                    played = played
                }
            end
        end
    end
    
    return data
end

-- Handle addon messages
function PvPRankTracker:CHAT_MSG_ADDON(event, prefix, message, channel, sender)
    if prefix ~= ADDON_MESSAGE_PREFIX then return end
    if sender == UnitName("player") .. "-" .. GetRealmName() then return end -- Ignore own messages
    
    if not self.CommunityDB.config.acceptData then return end
    
    local data = self:DecodeRatingData(message)
    if not data then
        self:Debug("Failed to decode message from: " .. sender)
        return
    end
    
    -- Validate data
    if not self:ValidateRatingData(data, sender) then
        return
    end
    
    -- Store in community database
    local key = (data.name .. "-" .. data.realm):lower()
    local existing = self.CommunityDB.data[key]
    
    -- Only update if this data is newer
    if not existing or not existing.timestamp or data.timestamp > existing.timestamp then
        self.CommunityDB.data[key] = data
        self:SaveCommunityData()
        self:Debug(string.format("Updated community data for %s-%s from %s", 
            data.name, data.realm, sender))
        
        -- Update any visible nameplates for this player
        self:UpdateNameplateForPlayer(data.name, data.realm)
    end
end

-- Validate incoming rating data
function PvPRankTracker:ValidateRatingData(data, sender)
    -- Basic validation
    if not data.name or not data.realm or not data.ratings then
        return false
    end
    
    -- Check if sender is trusted (if we have trust system enabled)
    if self.CommunityDB.config.trustedPlayers and next(self.CommunityDB.config.trustedPlayers) then
        local senderName = strsplit("-", sender)
        if not self.CommunityDB.config.trustedPlayers[senderName] then
            self:Debug("Ignored data from untrusted sender: " .. sender)
            return false
        end
    end
    
    -- Validate rating ranges (sanity check)
    for bracket, info in pairs(data.ratings) do
        if info.rating then
            if info.rating < 0 or info.rating > 5000 then -- Reasonable bounds
                self:Debug("Invalid rating detected: " .. info.rating)
                return false
            end
        end
    end
    
    return true
end

-- Update nameplate for specific player
function PvPRankTracker:UpdateNameplateForPlayer(playerName, realm)
    -- This would trigger nameplate updates for the specific player
    -- Implementation depends on your nameplate system
    if self.activeNameplates then
        for nameplate, unit in pairs(self.activeNameplates) do
            if UnitExists(unit) then
                local name, unitRealm = UnitName(unit)
                if name == playerName and (not realm or unitRealm == realm) then
                    self:CreateRankIcon(nameplate, unit)
                end
            end
        end
    end
end

-- Save community data to saved variables
function PvPRankTracker:SaveCommunityData()
    if not PvPRankTrackerDB then
        PvPRankTrackerDB = {}
    end
    PvPRankTrackerDB.communityData = self.CommunityDB.data
end

-- Manual data request system
function PvPRankTracker:RequestPlayerData(playerName, realm)
    if not IsInGuild() and not IsInGroup() then
        return false -- No way to communicate
    end
    
    local message = "REQUEST|" .. playerName .. "|" .. (realm or GetRealmName())
    
    -- Send request to available channels
    if IsInGuild() then
        C_ChatInfo.SendAddonMessage(ADDON_MESSAGE_PREFIX, message, CHANNEL_GUILD)
    elseif IsInRaid() then
        C_ChatInfo.SendAddonMessage(ADDON_MESSAGE_PREFIX, message, CHANNEL_RAID)
    elseif IsInGroup() then
        C_ChatInfo.SendAddonMessage(ADDON_MESSAGE_PREFIX, message, CHANNEL_PARTY)
    end
    
    return true
end

-- Handle data requests from other players
function PvPRankTracker:HandleDataRequest(requestedName, requestedRealm, requester)
    -- Only respond if we have data for the requested player
    local key = (requestedName .. "-" .. requestedRealm):lower()
    local data = self.CommunityDB.data[key]
    
    if data and data.ratings and next(data.ratings) then
        -- Send data back to requester
        local message = self:EncodeRatingData(data)
        if message and #message <= 250 then
            -- Try to whisper back (if possible)
            C_ChatInfo.SendAddonMessage(ADDON_MESSAGE_PREFIX, message, CHANNEL_WHISPER, requester)
        end
    end
end

-- Community database slash commands
function PvPRankTracker:HandleCommunityCommands(args)
    local command, param1, param2 = strsplit(" ", args, 3)
    
    if command == "share" then
        if param1 == "on" then
            self.CommunityDB.config.shareData = true
            self:Print("Data sharing enabled")
        elseif param1 == "off" then
            self.CommunityDB.config.shareData = false
            self:Print("Data sharing disabled")
        else
            self:SharePersonalRatings()
            self:Print("Shared personal ratings to community")
        end
        
    elseif command == "trust" then
        if param1 and param2 then
            if param2 == "add" then
                self.CommunityDB.config.trustedPlayers[param1] = true
                self:Print("Added " .. param1 .. " to trusted players")
            elseif param2 == "remove" then
                self.CommunityDB.config.trustedPlayers[param1] = nil
                self:Print("Removed " .. param1 .. " from trusted players")
            end
        else
            self:Print("Usage: /pvprank trust <player> <add|remove>")
        end
        
    elseif command == "community" then
        if param1 == "stats" then
            self:Print(self:GetCommunityDataStats())
        elseif param1 == "clean" then
            self:CleanOldCommunityData()
            self:Print("Cleaned old community data")
        elseif param1 == "clear" then
            self.CommunityDB.data = {}
            self:SaveCommunityData()
            self:Print("Cleared all community data")
        else
            self:Print("Community DB Commands:")
            self:Print("/pvprank community stats - Show database statistics")
            self:Print("/pvprank community clean - Clean old entries")
            self:Print("/pvprank community clear - Clear all data")
        end
        
    else
        return false
    end
    
    return true
end

-- Group events for auto-sharing
function PvPRankTracker:GROUP_ROSTER_UPDATE()
    -- Share ratings when joining a group
    C_Timer.After(5, function() 
        self:SharePersonalRatings() 
    end)
end

function PvPRankTracker:GUILD_ROSTER_UPDATE()
    -- Share ratings periodically with guild
    if self.CommunityDB.config.autoShare then
        C_Timer.After(10, function() 
            self:SharePersonalRatings() 
        end)
    end
end