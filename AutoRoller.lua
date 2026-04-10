-- AutoRoller.lua - Native AddOns Panel Integration (Retail 11.1+ Compatible)
-- This addon automatically rolls on loot based on your preferences and integrates with the native AddOns panel for easy configuration.
local ADDON_NAME = ...
local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("START_LOOT_ROLL")

-- Saved toggle check
local function IsEnabled()
    return AutoRollerEnabled == true
end

-- Create panel
local panel = CreateFrame("Frame")
panel.name = "AutoRoller"

panel.title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
panel.title:SetPoint("TOPLEFT", 16, -16)
panel.title:SetText("AutoRoller Settings")

local checkbox = CreateFrame("CheckButton", nil, panel, "InterfaceOptionsCheckButtonTemplate")
checkbox:SetPoint("TOPLEFT", panel.title, "BOTTOMLEFT", 0, -10)
checkbox.Text:SetText("Enable AutoRolling")
-- checkbox state will be set after ADDON_LOADED

checkbox:SetScript("OnClick", function(self)
    AutoRollerEnabled = self:GetChecked()
    print("AutoRoller is now " .. (AutoRollerEnabled and "ENABLED" or "DISABLED"))
end)

-- Register in the Retail Settings UI (like your example addon does)
Settings.RegisterAddOnCategory(Settings.RegisterCanvasLayoutCategory(panel, "AutoRoller"))

-- Event handler
f:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        if AutoRollerEnabled == nil then AutoRollerEnabled = true end
        checkbox:SetChecked(IsEnabled())
        print("AutoRoller loaded. Use /autoroller or check ESC → Options → AddOns → AutoRoller.")

    elseif event == "START_LOOT_ROLL" then
        if not IsEnabled() then return end

        local rollID = arg1
        local _, name, _, _, _, canNeed, canGreed = GetLootRollItemInfo(rollID)
        local itemLink = GetLootRollItemLink(rollID)

        if canNeed then
                RollOnLoot(rollID, 1)
                print("AutoRoller: Rolled NEED on " .. (itemLink or name))
        elseif canGreed then
            
                RollOnLoot(rollID, 2)
                print("AutoRoller: Rolled GREED on " .. (itemLink or name))
        else
                RollOnLoot(rollID, 4)
                print("AutoRoller: Rolled Transmog on " .. (itemLink or name))

        end
    end
end)

-- Slash command
SLASH_AUTOROLLER1 = "/autoroller"
SlashCmdList["AUTOROLLER"] = function(msg)
    msg = string.lower(msg or "")
    if msg == "on" then
        AutoRollerEnabled = true
        print("AutoRoller is now ENABLED")
    elseif msg == "off" then
        AutoRollerEnabled = false
        print("AutoRoller is now DISABLED")
    elseif msg == "config" then
        Settings.OpenToCategory("AutoRoller")
    else
        AutoRollerEnabled = not IsEnabled()
        print("AutoRoller is now " .. (IsEnabled() and "ENABLED" or "DISABLED"))
    end
end
