local _G = GLOBAL

local tostring = _G.tostring
local rawget = _G.rawget
local rawset = _G.rawset
local print = _G.print

local MOD_VERSION = "1.0.0"
local DEBUG_MODE = GetModConfigData("debug_mode") == true
local preferences = {
    bone_helm = GetModConfigData("bone_helm") ~= false,
    enlightened_crown = GetModConfigData("enlightened_crown") ~= false,
    -- Keep the existing key so v0.2.0 users retain their choice. The option
    -- now controls DST's shared decorative goggle frame for every item that
    -- grants goggle vision.
    goggle_frame = GetModConfigData("brightshade_helm") ~= false,
    purple_amulet = GetModConfigData("purple_amulet") ~= false,
    mole_hat = GetModConfigData("mole_hat") ~= false,
    nutrient_goggles = GetModConfigData("nutrient_goggles") ~= false,
    scrap_monocle = GetModConfigData("scrap_monocle") ~= false,
    rose_glasses = GetModConfigData("rose_glasses") ~= false,
    inspectacles = GetModConfigData("inspectacles") ~= false,
}
local last_equipment_signature = nil

local function DebugLog(...)
    if not DEBUG_MODE or print == nil then
        return
    end

    local values = {...}
    for index, value in _G.ipairs(values) do
        values[index] = tostring(value)
    end
    print("[Clear Vision] " .. _G.table.concat(values, " "))
end

local function IsGameplayClient()
    return _G.TheNet == nil
        or _G.TheNet.IsDedicated == nil
        or not _G.TheNet:IsDedicated()
end

local function GetLocalInventory()
    local player = _G.ThePlayer
    return player ~= nil and player.replica ~= nil
        and player.replica.inventory or nil
end

local function GetEquippedItems()
    local inventory = GetLocalInventory()
    if inventory == nil then
        return {}
    end

    if inventory.GetEquips ~= nil then
        return inventory:GetEquips() or {}
    end

    if inventory.GetEquippedItem ~= nil and _G.EQUIPSLOTS ~= nil then
        local items = {}
        for _, slot in _G.pairs(_G.EQUIPSLOTS) do
            local item = inventory:GetEquippedItem(slot)
            if item ~= nil then
                items[slot] = item
            end
        end
        return items
    end

    return {}
end

local function FindEquippedPrefab(prefab)
    for _, item in _G.pairs(GetEquippedItems()) do
        if item ~= nil and item.prefab == prefab then
            return item
        end
    end
    return nil
end

local function GetEquipmentSignature()
    local prefabs = {}
    for slot, item in _G.pairs(GetEquippedItems()) do
        prefabs[#prefabs + 1] = tostring(slot) .. "="
            .. tostring(item ~= nil and item.prefab or "none")
    end
    _G.table.sort(prefabs)
    return #prefabs > 0 and _G.table.concat(prefabs, ",") or "none"
end

local function ShouldSuppress(kind)
    if kind == "insanity" then
        return (preferences.bone_helm
                and FindEquippedPrefab("skeletonhat") ~= nil)
            or (preferences.purple_amulet
                and FindEquippedPrefab("purpleamulet") ~= nil)
    elseif kind == "lunacy" then
        return preferences.enlightened_crown
            and FindEquippedPrefab("alterguardianhat") ~= nil
    elseif kind == "vignette" then
        return (preferences.bone_helm
                and FindEquippedPrefab("skeletonhat") ~= nil)
            or (preferences.purple_amulet
                and FindEquippedPrefab("purpleamulet") ~= nil)
    elseif kind == "mole_colourcube" then
        return preferences.mole_hat
            and FindEquippedPrefab("molehat") ~= nil
    end
    return false
end

local function IsColourCubeCaller()
    local debug_library = _G.debug
    if debug_library == nil or debug_library.getinfo == nil then
        return false
    end

    for level = 2, 4 do
        local info = debug_library.getinfo(level, "S")
        local source = info ~= nil and info.source or ""
        if _G.string.find(source, "components/colourcube.lua", 1, true) ~= nil then
            return true
        end
    end
    return false
end

-- Induced insanity/lunacy is intentionally left untouched on the server and
-- in the replicated player state. Only reads made by DST's colour-cube visual
-- component are neutralized. Other consumers (badge, combat, creatures, and
-- gameplay checks) continue to see the real sanity state.
AddClassPostConstruct("components/sanity_replica", function(self)
    if rawget(self, "_clear_vision_original_get_percent") ~= nil then
        return
    end

    local original_get_percent = self.GetPercent
    local original_is_lunacy_mode = self.IsLunacyMode
    rawset(self, "_clear_vision_original_get_percent", original_get_percent)
    rawset(self, "_clear_vision_original_is_lunacy_mode",
        original_is_lunacy_mode)

    self.GetPercent = function(replica)
        if replica.inst == _G.ThePlayer and IsColourCubeCaller()
            and (ShouldSuppress("insanity") or ShouldSuppress("lunacy")) then
            return 1
        end
        return original_get_percent(replica)
    end

    self.IsLunacyMode = function(replica)
        if replica.inst == _G.ThePlayer and IsColourCubeCaller()
            and ShouldSuppress("lunacy") then
            return false
        end
        return original_is_lunacy_mode(replica)
    end
end)

-- Mole Hat night vision has two independent presentation layers: ambient
-- brightness and a colour-cube filter. Suppress only the colour cube so the
-- player can still see in darkness exactly as the item intends.
AddClassPostConstruct("components/playervision", function(self)
    if rawget(self, "_clear_vision_original_update_cc") ~= nil then
        return
    end

    local original_update_cc = self.UpdateCCTable
    local original_get_cc = self.GetCCTable
    local original_get_cc_phase = self.GetCCPhaseFn
    rawset(self, "_clear_vision_original_update_cc", original_update_cc)

    self.UpdateCCTable = function(component)
        original_update_cc(component)
        if component.inst == _G.ThePlayer
            and ShouldSuppress("mole_colourcube") then
            component.inst:PushEvent("ccoverrides", nil)
            component.inst:PushEvent("ccphasefn", nil)
        end
    end

    self.GetCCTable = function(component)
        if component.inst == _G.ThePlayer
            and ShouldSuppress("mole_colourcube") then
            return nil
        end
        return original_get_cc(component)
    end

    self.GetCCPhaseFn = function(component)
        if component.inst == _G.ThePlayer
            and ShouldSuppress("mole_colourcube") then
            return nil
        end
        return original_get_cc_phase(component)
    end
end)

local function ForceVisualRefresh(reason)
    local player = _G.ThePlayer
    local sanity = player ~= nil and player.replica ~= nil
        and player.replica.sanity or nil
    if player ~= nil and sanity ~= nil then
        local percent = sanity:GetPercent()
        player:PushEvent("sanitydelta", {
            oldpercent = percent,
            newpercent = percent,
            overtime = true,
            sanitymode = sanity:GetSanityMode(),
        })
    end
end

local function RemoveLegacyPostProcessorHooks()
    local state = rawget(_G, "CLEAR_VISION_POSTPROCESSOR_HOOK_STATE")
    if state == nil then
        return
    end

    local target = state.hooked_method_table
    local methods = {
        "SetColourCubeLerp",
        "SetDistortionFactor",
        "SetOverlayBlend",
        "SetLunacyEnabled",
        "SetLunacyIntensity",
    }
    if target ~= nil then
        for _, name in _G.ipairs(methods) do
            local wrapper = state["ClearVision" .. name]
            if wrapper ~= nil and target[name] == wrapper then
                target[name] = state[name]
            end
        end
    end
    rawset(_G, "CLEAR_VISION_POSTPROCESSOR_HOOK_STATE", nil)
end

AddClassPostConstruct("screens/playerhud", function(self)
    local original_on_update = self.OnUpdate
    self.OnUpdate = function(hud, dt)
        original_on_update(hud, dt)
        if hud.vig ~= nil and ShouldSuppress("vignette") then
            hud.vig:Hide()
        end
    end
end)

-- These widgets draw decorative full-screen frames. Their underlying vision
-- events are intentionally left untouched, so storm clearing, highlights,
-- camera range, and world information continue to work.
local function AddHiddenOverlay(path, toggle_method, preference_name)
    AddClassPostConstruct(path, function(self)
        local marker = "_clear_vision_original_" .. toggle_method
        if rawget(self, marker) ~= nil then
            return
        end

        local original_toggle = self[toggle_method]
        if original_toggle == nil then
            return
        end
        rawset(self, marker, original_toggle)

        self[toggle_method] = function(widget, ...)
            original_toggle(widget, ...)
            if preferences[preference_name] then
                widget:Hide()
            end
        end

        if preferences[preference_name] then
            self:Hide()
        end
    end)
end

AddHiddenOverlay("widgets/gogglesover", "ToggleGoggles", "goggle_frame")
AddHiddenOverlay("widgets/nutrientsover", "ToggleNutrients",
    "nutrient_goggles")
AddHiddenOverlay("widgets/scrapmonocleover", "Toggle", "scrap_monocle")
AddHiddenOverlay("widgets/roseglassesover", "Toggle", "rose_glasses")

-- Inspectacles' radar pinger is a child widget and conveys useful direction
-- information. Make only the parent frame animation transparent instead of
-- hiding the widget tree, which keeps the radar fully functional.
AddClassPostConstruct("widgets/inspectaclesover", function(self)
    if not preferences.inspectacles then
        return
    end

    local function HideFrame(widget)
        local animstate = widget.GetAnimState ~= nil
            and widget:GetAnimState() or nil
        if animstate ~= nil and animstate.SetMultColour ~= nil then
            animstate:SetMultColour(1, 1, 1, 0)
        end
    end

    local original_toggle = self.Toggle
    if original_toggle ~= nil then
        self.Toggle = function(widget, ...)
            original_toggle(widget, ...)
            HideFrame(widget)
        end
    end
    HideFrame(self)
end)

AddPlayerPostInit(function(inst)
    if not IsGameplayClient() then
        return
    end

    inst:DoPeriodicTask(0.2, function(player)
        if player ~= _G.ThePlayer then
            return
        end

        local equipment_signature = GetEquipmentSignature()
        if equipment_signature ~= last_equipment_signature then
            DebugLog("version=", MOD_VERSION, "equips=",
                equipment_signature, "suppress=",
                tostring(ShouldSuppress("insanity")) .. ","
                    .. tostring(ShouldSuppress("lunacy")) .. ","
                    .. tostring(ShouldSuppress("vignette")) .. ","
                    .. tostring(ShouldSuppress("mole_colourcube")))
            last_equipment_signature = equipment_signature
            ForceVisualRefresh("equipment changed")
        end
    end)
end)

RemoveLegacyPostProcessorHooks()
DebugLog("loaded version", MOD_VERSION, "menu configuration only")
