-- PvP Rank Tracker Core (Simple Version - No Ace3)
local addonName, addon = ...

-- Create main addon object
PvPRankTracker = {}
PvPRankTracker.events = {}

-- Default settings
PvPRankTracker.db = {
    enabled = true,
    showRankIcons = true,
    showPersonalFrame = true,
    framePosition = {
        point = "TOPLEFT",
        x = 10,
        y = -10
    },
    iconScale = 1.0,
    updateInterval = 5,
    showUnranked = false
}

-- Event frame
local eventFrame = CreateFrame("Frame")

function PvPRankTracker:RegisterEvent(event)
    eventFrame:RegisterEvent(event)
    self.events[event] = true
end

function PvPRankTracker:UnregisterEvent(event)
    eventFrame:UnregisterEvent(event)
    self.events[event] = nil
end

function PvPRankTracker:UnregisterAllEvents()
    for event in pairs(self.events) do
        eventFrame:UnregisterEvent(event)
    end
    self.events = {}
end

-- Event handler
eventFrame:SetScript("OnEvent", function(self, event, ...)
    if PvPRankTracker[event] then
        PvPRankTracker[event](PvPRankTracker, event, ...)
    end
end)

-- Timer system
PvPRankTracker.timers = {}

function PvPRankTracker:ScheduleRepeatingTimer(funcName, interval)
    if self.timers[funcName] then
        self.timers[funcName]:Cancel()
    end
    
    self.timers[funcName] = C_Timer.NewTicker(interval, function()
        if self[funcName] then
            self[funcName](self)
        end
    end)
end

function PvPRankTracker:CancelAllTimers()
    for name, timer in pairs(self.timers) do
        timer:Cancel()
    end
    self.timers = {}
end

-- Initialization
function PvPRankTracker:Initialize()
    -- Load saved variables (simplified)
    if PvPRankTrackerDB then
        for k, v in pairs(PvPRankTrackerDB) do
            self.db[k] = v
        end
    end
    
    self:Print("PvP Rank Tracker loaded! Use /pvprank to configure.")
    
    -- Register slash commands
    SLASH_PVPRANK1 = "/pvprank"
    SlashCmdList["PVPRANK"] = function(msg) self:SlashCommand(msg) end
end

function PvPRankTracker:OnEnable()
    -- Register events
    self:RegisterEvent("ADDON_LOADED")
    self:RegisterEvent("PLAYER_LOGIN")
    self:RegisterEvent("PLAYER_ENTERING_WORLD")
    self:RegisterEvent("NAME_PLATE_UNIT_ADDED")
    self:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
    self:RegisterEvent("PVP_RATED_STATS_UPDATE")
    self:RegisterEvent("PLAYER_REGEN_DISABLED")
    self:RegisterEvent("PLAYER_REGEN_ENABLED")
    self:RegisterEvent("PLAYER_TARGET_CHANGED")
    
    -- Start update timer
    self:ScheduleRepeatingTimer("UpdateRatings", self.db.updateInterval)
    
    -- Initialize nameplate hooks
    self:HookNameplateEvents()
    
    -- Initialize components
    if self.db.showPersonalFrame then
        self:CreatePersonalRatingFrame()
    end
end

function PvPRankTracker:OnDisable()
    self:UnregisterAllEvents()
    self:CancelAllTimers()
    self:CleanupNameplates()
end

-- Event handlers
function PvPRankTracker:ADDON_LOADED(event, loadedAddonName)
    if loadedAddonName == "PvPRankTracker" then
        self:InitializeRankSystem()
        if self.InitializeAPI then self:InitializeAPI() end
        if self.InitializeCommunityDB then self:InitializeCommunityDB() end
    end
end

function PvPRankTracker:PLAYER_LOGIN()
    self:UpdatePersonalRatings()
end

function PvPRankTracker:PLAYER_ENTERING_WORLD()
    self:UpdatePersonalRatings()
end

function PvPRankTracker:PVP_RATED_STATS_UPDATE()
    self:UpdatePersonalRatings()
end

function PvPRankTracker:PLAYER_REGEN_DISABLED()
    self:ToggleFrameMode()
end

function PvPRankTracker:PLAYER_REGEN_ENABLED()
    self:ToggleFrameMode()
end

function PvPRankTracker:PLAYER_TARGET_CHANGED()
    self:UpdateTargetRank()
end

-- Slash command handler
function PvPRankTracker:SlashCommand(input)
    if not input or input:trim() == "" then
        self:ShowHelp()
    else
        local args = input:lower()
        local handled = false
        
        -- Try API commands first
        if self.HandleAPICommands then
            handled = self:HandleAPICommands(args)
        end
        
        -- Try community commands if not handled
        if not handled and self.HandleCommunityCommands then
            handled = self:HandleCommunityCommands(args)
        end
        
        -- Handle basic commands if not handled by other systems
        if not handled then
            local command = strsplit(" ", args)
            if command == "toggle" then
                self.db.enabled = not self.db.enabled
                self:Print("PvP Rank Tracker " .. (self.db.enabled and "enabled" or "disabled"))
            elseif command == "frame" then
                self.db.showPersonalFrame = not self.db.showPersonalFrame
                if self.db.showPersonalFrame then
                    self:CreatePersonalRatingFrame()
                else
                    self:HidePersonalRatingFrame()
                end
            elseif command == "reset" then
                self.db = {
                    enabled = true,
                    showRankIcons = true,
                    showPersonalFrame = true,
                    framePosition = { point = "TOPLEFT", x = 10, y = -10 },
                    iconScale = 1.0,
                    updateInterval = 5,
                    showUnranked = false
                }
                self:Print("Settings reset to defaults")
            else
                self:ShowHelp()
            end
        end
    end
    
    -- Save settings
    PvPRankTrackerDB = self.db
end

function PvPRankTracker:ShowHelp()
    self:Print("PvP Rank Tracker Commands:")
    self:Print("/pvprank toggle - Enable/disable the addon")
    self:Print("/pvprank frame - Show/hide personal rating frame")
    self:Print("/pvprank reset - Reset all settings")
end

-- Utility functions
function PvPRankTracker:Print(msg)
    print("|cff00ff00[PvP Rank Tracker]|r " .. msg)
end

function PvPRankTracker:Debug(msg)
    if self.db.debug then
        print("|cffff0000[PvP Debug]|r " .. msg)
    end
end

-- Initialize when loaded
PvPRankTracker:Initialize()
PvPRankTracker:OnEnable()