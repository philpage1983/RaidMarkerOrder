local addonName = ...
local RMO = CreateFrame("Frame", "RaidMarkerOrderFrame", UIParent)

local MAX_SELECTIONS = 5
local selected = {}

local MARKERS = {
    { id = 1, name = "Star"     },
    { id = 2, name = "Circle"   },
    { id = 3, name = "Diamond"  },
    { id = 4, name = "Triangle" },
    { id = 5, name = "Moon"     },
    { id = 6, name = "Square"   },
    { id = 7, name = "Cross"    },
    { id = 8, name = "Skull"    },
}

local function BuildMessage()
    local parts = {}
    for i = 1, #selected do
        parts[#parts + 1] = string.format("{rt%d}", selected[i])
    end
    return table.concat(parts, " ")
end

local function RefreshPreview()
    if RMO.previewText then
        if #selected == 0 then
            RMO.previewText:SetText("Selected order: (none)")
        else
            RMO.previewText:SetText("Selected order: " .. BuildMessage())
        end
    end
end

local function ClearSelection()
    wipe(selected)
    RefreshPreview()
end

local function AddMarker(markerID)
    if #selected >= MAX_SELECTIONS then
        print("|cffff4040RaidMarkerOrder:|r You already selected 5 markers.")
        return
    end

    selected[#selected + 1] = markerID
    RefreshPreview()
end

local function SendToRaid()
    if #selected == 0 then
        print("|cffff4040RaidMarkerOrder:|r No markers selected.")
        return
    end

    if not IsInRaid() then
        print("|cffff4040RaidMarkerOrder:|r You are not in a raid group.")
        return
    end

    local msg = BuildMessage()
    SendChatMessage(msg, "RAID")
end

local function CreateButton(parent, width, height, text, onClick)
    local btn = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    btn:SetSize(width, height)
    btn:SetText(text)
    btn:SetScript("OnClick", onClick)
    return btn
end

local function CreateMarkerButton(parent, markerInfo, index)
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    btn:SetSize(36, 36)

    btn:SetBackdrop({
        bgFile = "Interface/Tooltips/UI-Tooltip-Background",
        edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    btn:SetBackdropColor(0, 0, 0, 0.8)

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetSize(24, 24)
    icon:SetPoint("CENTER")
    SetRaidTargetIconTexture(icon, markerInfo.id)

    local cols = 4
    local row = math.floor((index - 1) / cols)
    local col = (index - 1) % cols
    btn:SetPoint("TOPLEFT", 16 + col * 44, -34 - row * 44)

    btn:SetScript("OnClick", function()
        AddMarker(markerInfo.id)
    end)

    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(markerInfo.name)
        GameTooltip:AddLine("Click to add to order", 1, 1, 1)
        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    return btn
end

local function CreateUI()
    RMO:SetSize(220, 170)
    RMO:SetPoint("CENTER")
    RMO:SetMovable(true)
    RMO:EnableMouse(true)
    RMO:RegisterForDrag("LeftButton")
    RMO:SetClampedToScreen(true)

    RMO:SetBackdrop({
        bgFile = "Interface/DialogFrame/UI-DialogBox-Background",
        edgeFile = "Interface/DialogFrame/UI-DialogBox-Border",
        tile = true,
        tileSize = 32,
        edgeSize = 32,
        insets = { left = 8, right = 8, top = 8, bottom = 8 },
    })

    RMO:SetScript("OnDragStart", RMO.StartMoving)
    RMO:SetScript("OnDragStop", RMO.StopMovingOrSizing)

    local title = RMO:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    title:SetPoint("TOP", 0, -12)
    title:SetText("Raid Marker Order")

    local closeButton = CreateFrame("Button", nil, RMO, "UIPanelCloseButton")
    closeButton:SetPoint("TOPRIGHT", -4, -4)

    for i, marker in ipairs(MARKERS) do
        CreateMarkerButton(RMO, marker, i)
    end

    RMO.previewText = RMO:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    RMO.previewText:SetPoint("BOTTOM", 0, 38)
    RMO.previewText:SetWidth(180)
    RMO.previewText:SetJustifyH("CENTER")
    RMO.previewText:SetText("Selected order: (none)")

    local sendBtn = CreateButton(RMO, 80, 22, "Send", SendToRaid)
    sendBtn:SetPoint("BOTTOMLEFT", 20, 12)

    local clearBtn = CreateButton(RMO, 80, 22, "Clear", ClearSelection)
    clearBtn:SetPoint("BOTTOMRIGHT", -20, 12)

    RMO:Hide()
end

SLASH_RAIDMARKERORDER1 = "/rmo"
SLASH_RAIDMARKERORDER2 = "/raidmarkerorder"
SlashCmdList["RAIDMARKERORDER"] = function()
    if RMO:IsShown() then
        RMO:Hide()
    else
        RMO:Show()
    end
end

RMO:SetScript("OnEvent", function(self, event)
    if event == "ADDON_LOADED" then
        CreateUI()
        RefreshPreview()
        self:UnregisterEvent("ADDON_LOADED")
    end
end)

RMO:RegisterEvent("ADDON_LOADED")
