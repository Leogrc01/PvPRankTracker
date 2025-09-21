-- PvP Rank System
local addonName, addon = ...

-- PvP Rank definitions for War Within Season
PvPRankTracker.RANK_THRESHOLDS = {
    [1] = { rating = 0,    rank = "Unranked",     icon = "Interface\\PvPRankBadges\\PvPRank01", color = {0.5, 0.5, 0.5} },
    [2] = { rating = 1000, rank = "Combatant I",  icon = "Interface\\PvPRankBadges\\PvPRank02", color = {0.42, 0.23, 0.13} },
    [3] = { rating = 1200, rank = "Combatant II", icon = "Interface\\PvPRankBadges\\PvPRank03", color = {0.42, 0.23, 0.13} },
    [4] = { rating = 1400, rank = "Challenger I", icon = "Interface\\PvPRankBadges\\PvPRank04", color = {0.71, 0.43, 0.18} },
    [5] = { rating = 1600, rank = "Challenger II",icon = "Interface\\PvPRankBadges\\PvPRank05", color = {0.71, 0.43, 0.18} },
    [6] = { rating = 1800, rank = "Rival I",      icon = "Interface\\PvPRankBadges\\PvPRank06", color = {0.75, 0.75, 0.75} },
    [7] = { rating = 2000, rank = "Rival II",     icon = "Interface\\PvPRankBadges\\PvPRank07", color = {0.75, 0.75, 0.75} },
    [8] = { rating = 2200, rank = "Duelist",      icon = "Interface\\PvPRankBadges\\PvPRank08", color = {0.0, 0.44, 0.87} },
    [9] = { rating = 2400, rank = "Elite",        icon = "Interface\\PvPRankBadges\\PvPRank09", color = {0.64, 0.21, 0.93} },
    [10]= { rating = 2700, rank = "Gladiator",    icon = "Interface\\PvPRankBadges\\PvPRank10", color = {0.95, 0.95, 0.32} },
    [11]= { rating = 3000, rank = "Legend",       icon = "Interface\\PvPRankBadges\\PvPRank11", color = {1.0, 0.5, 0.0} }
}

-- Bracket types
PvPRankTracker.BRACKET_TYPES = {
    ["2v2"] = 1,
    ["3v3"] = 2,
    ["rbg"] = 3,
    ["solo-shuffle"] = 4
}

-- Cache for player ratings
PvPRankTracker.playerRatings = {}
PvPRankTracker.lastUpdate = 0

function PvPRankTracker:InitializeRankSystem()
    self.playerRatings = {}
    self:Debug("Rank system initialized")
end

-- Get rank information from rating
function PvPRankTracker:GetRankFromRating(rating)
    if not rating or rating == 0 then
        return self.RANK_THRESHOLDS[1]
    end
    
    for i = #self.RANK_THRESHOLDS, 1, -1 do
        local threshold = self.RANK_THRESHOLDS[i]
        if rating >= threshold.rating then
            return threshold
        end
    end
    
    return self.RANK_THRESHOLDS[1]
end

-- Get player's highest rating across all brackets
function PvPRankTracker:GetPlayerHighestRating(playerGUID)
    if not playerGUID then return 0 end
    
    local cached = self.playerRatings[playerGUID]
    if cached and (GetTime() - cached.timestamp) < 300 then -- 5 minute cache
        return cached.rating
    end
    
    -- Try to get rating from inspect or other methods
    local rating = self:GetRatingFromInspect(playerGUID) or 0
    
    -- Cache the result
    self.playerRatings[playerGUID] = {
        rating = rating,
        timestamp = GetTime()
    }
    
    return rating
end

-- Get rating from multiple sources (inspect, community DB, APIs)
function PvPRankTracker:GetRatingFromInspect(playerGUID)
    if not playerGUID then return 0 end
    
    -- Get player name and realm from GUID
    local _, _, _, _, _, _, name, realm = GetPlayerInfoByGUID(playerGUID)
    if not name then return 0 end
    
    -- Try community database first (fastest)
    local communityRating = self:GetPlayerRatingFromCommunity(name, realm)
    if communityRating and communityRating > 0 then
        return communityRating
    end
    
    -- Try API integration (if enabled)
    if self.API and self.API.config.enabled then
        self:GetPlayerRatingFromAPI(name, realm, function(data)
            if data and data.ratings then
                -- Update cache and nameplate if successful
                local highestRating = 0
                for bracket, info in pairs(data.ratings) do
                    if info.rating and info.rating > highestRating then
                        highestRating = info.rating
                    end
                end
                
                if highestRating > 0 then
                    -- Update the cached rating
                    self.playerRatings[playerGUID] = {
                        rating = highestRating,
                        timestamp = GetTime()
                    }
                    
                    -- Update nameplate if visible
                    self:UpdateNameplateForPlayer(name, realm)
                end
            end
        end)
    end
    
    -- Fallback to basic inspection (very limited)
    if UnitExists("target") and UnitGUID("target") == playerGUID then
        -- Some basic PvP info might be available
        return 0
    end
    
    return 0
end

-- Get personal ratings for all brackets
function PvPRankTracker:GetPersonalRatings()
    local ratings = {}
    
    -- Get current season ratings
    local currentSeason = GetCurrentArenaSeason()
    
    -- 2v2 Arena
    local rating2v2, played2v2, won2v2 = GetPersonalRatedInfo(1)
    ratings["2v2"] = {
        rating = rating2v2 or 0,
        played = played2v2 or 0,
        won = won2v2 or 0,
        rank = self:GetRankFromRating(rating2v2 or 0)
    }
    
    -- 3v3 Arena
    local rating3v3, played3v3, won3v3 = GetPersonalRatedInfo(2)
    ratings["3v3"] = {
        rating = rating3v3 or 0,
        played = played3v3 or 0,
        won = won3v3 or 0,
        rank = self:GetRankFromRating(rating3v3 or 0)
    }
    
    -- Rated Battlegrounds
    local ratingRBG, playedRBG, wonRBG = GetPersonalRatedInfo(3)
    ratings["rbg"] = {
        rating = ratingRBG or 0,
        played = playedRBG or 0,
        won = wonRBG or 0,
        rank = self:GetRankFromRating(ratingRBG or 0)
    }
    
    -- Solo Shuffle (if available)
    local ratingSolo, playedSolo, wonSolo = GetPersonalRatedInfo(7) -- Solo Shuffle bracket
    ratings["solo-shuffle"] = {
        rating = ratingSolo or 0,
        played = playedSolo or 0,
        won = wonSolo or 0,
        rank = self:GetRankFromRating(ratingSolo or 0)
    }
    
    return ratings
end

-- Update personal ratings
function PvPRankTracker:UpdatePersonalRatings()
    if GetTime() - self.lastUpdate < 5 then return end -- Throttle updates
    
    self.personalRatings = self:GetPersonalRatings()
    self.lastUpdate = GetTime()
    
    -- Update the personal frame if it exists
    if self.personalFrame and self.personalFrame:IsShown() then
        self:UpdatePersonalRatingFrame()
    end
    
    self:Debug("Personal ratings updated")
end

-- Get formatted rating string with color
function PvPRankTracker:GetFormattedRating(bracketData)
    if not bracketData or bracketData.rating == 0 then
        return "|cff808080Unranked|r"
    end
    
    local rank = bracketData.rank
    local color = rank.color
    local colorString = string.format("|cff%02x%02x%02x", 
        math.floor(color[1] * 255), 
        math.floor(color[2] * 255), 
        math.floor(color[3] * 255))
    
    return string.format("%s%d|r (%s)", colorString, bracketData.rating, rank.rank)
end

-- Check if player is in PvP combat/zone
function PvPRankTracker:IsInPvPZone()
    local inInstance, instanceType = IsInInstance()
    return inInstance and (instanceType == "arena" or instanceType == "pvp")
end