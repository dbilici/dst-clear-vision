package.path = "./scripts/?.lua;./scripts/?/init.lua;" .. package.path

GLOBAL = _G
EQUIPSLOTS = {HEAD = "head"}

local host_print = print
local mod_logs = {}
GLOBAL.print = function(...)
    local values = {...}
    for index, value in ipairs(values) do
        values[index] = tostring(value)
    end
    mod_logs[#mod_logs + 1] = table.concat(values, " ")
end

local hud_postconstruct = nil
local sanity_postconstruct = nil
local playervision_postconstruct = nil
local class_postconstructors = {}
local player_postinit = nil
local player_periodic = nil
local current_head = nil
local current_equips = {}
local calls = {}

function GetModConfigData(name)
    return name ~= "debug_mode"
end

function AddClassPostConstruct(path, callback)
    class_postconstructors[path] = callback
    if path == "screens/playerhud" then
        hud_postconstruct = callback
    elseif path == "components/sanity_replica" then
        sanity_postconstruct = callback
    elseif path == "components/playervision" then
        playervision_postconstruct = callback
    end
end

function AddPlayerPostInit(callback)
    player_postinit = callback
end

TheNet = {IsDedicated = function() return false end}
TheSim = nil

local PostProcessorMethods = {
    SetColourCubeLerp = function(_, channel, amount)
        calls.colour_channel = channel
        calls.colour_amount = amount
    end,
    SetDistortionFactor = function(_, amount) calls.distortion = amount end,
    SetOverlayBlend = function(_, amount) calls.overlay = amount end,
    SetLunacyEnabled = function(_, enabled) calls.lunacy_enabled = enabled end,
    SetLunacyIntensity = function(_, amount) calls.lunacy_intensity = amount end,
}
PostProcessor = setmetatable({}, {__index = PostProcessorMethods})

ThePlayer = {
    replica = {
        inventory = {
            GetEquippedItem = function() return current_head end,
            GetEquips = function() return current_equips end,
        },
        sanity = {
            GetPercent = function() return 1 end,
            GetSanityMode = function() return 0 end,
        },
    },
    components = {},
    PushEvent = function(_, event, data)
        calls.events = calls.events or {}
        calls.events[event] = {count = (calls.events[event] ~= nil
            and calls.events[event].count or 0) + 1, data = data}
    end,
    DoPeriodicTask = function(_, _, callback) player_periodic = callback end,
    HUD = {},
}

local function head(prefab, tags)
    return {
        prefab = prefab,
        HasTag = function(_, tag) return tags ~= nil and tags[tag] == true end,
    }
end

local function expect_equal(actual, expected, message)
    if actual ~= expected then
        error((message or "values differ") .. ": expected "
            .. tostring(expected) .. ", got " .. tostring(actual), 2)
    end
end

dofile("modmain.lua")

expect_equal(type(hud_postconstruct), "function", "HUD hook registered")
expect_equal(type(sanity_postconstruct), "function", "sanity replica hook registered")
expect_equal(type(playervision_postconstruct), "function", "player vision hook registered")
expect_equal(type(player_postinit), "function", "player hook registered")
expect_equal(type(class_postconstructors["widgets/gogglesover"]), "function",
    "goggle frame hook registered")
expect_equal(type(class_postconstructors["widgets/nutrientsover"]), "function",
    "nutrient overlay hook registered")
expect_equal(type(class_postconstructors["widgets/scrapmonocleover"]), "function",
    "scrap monocle hook registered")
expect_equal(type(class_postconstructors["widgets/roseglassesover"]), "function",
    "rose glasses hook registered")
expect_equal(type(class_postconstructors["widgets/inspectaclesover"]), "function",
    "Inspectacles hook registered")
expect_equal(calls.hotkey, nil, "no in-game settings hotkey")

local sanity_lunacy_mode = false
local sanity_replica = {
    inst = ThePlayer,
    GetPercent = function() return 0.25 end,
    GetSanityMode = function() return 0 end,
    IsLunacyMode = function() return sanity_lunacy_mode end,
}
sanity_postconstruct(sanity_replica)
ThePlayer.replica.sanity = sanity_replica

local colourcube_read = assert(loadstring([[
    return function(sanity)
        return sanity:GetPercent(), sanity:IsLunacyMode()
    end
]], "@scripts/components/colourcube.lua"))()

expect_equal(sanity_replica:GetPercent(), 0.25,
    "normal sanity consumer keeps real percent")

current_head = head("skeletonhat")
current_equips = {head = current_head}
local visual_percent, visual_lunacy = colourcube_read(sanity_replica)
expect_equal(visual_percent, 1, "Bone Helm gives colourcube neutral percent")
expect_equal(visual_lunacy, false, "Bone Helm keeps real sanity mode")
current_head = head("alterguardianhat", {lunarseedmaxed = true})
current_equips = {head = current_head}
sanity_lunacy_mode = true
visual_percent, visual_lunacy = colourcube_read(sanity_replica)
expect_equal(visual_percent, 1, "Crown gives colourcube neutral percent")
expect_equal(visual_lunacy, false, "Crown gives colourcube neutral mode")
expect_equal(sanity_replica:IsLunacyMode(), true,
    "normal sanity consumer keeps real lunacy mode")
current_head = head("alterguardianhat")
current_equips = {head = current_head}
visual_percent, visual_lunacy = colourcube_read(sanity_replica)
expect_equal(visual_percent, 1,
    "Crown filtering does not depend on a transient tag")
expect_equal(visual_lunacy, false,
    "Crown neutral mode does not depend on a transient tag")

local vignette_hidden = false
local hud = {
    vig = {Hide = function() vignette_hidden = true end},
    OnUpdate = function() calls.hud_updated = true end,
}
hud_postconstruct(hud)

local playervision = {
    inst = ThePlayer,
    UpdateCCTable = function(component)
        component.inst:PushEvent("ccoverrides", "mole_colourcube")
        component.inst:PushEvent("ccphasefn", "mole_phase")
    end,
    GetCCTable = function() return "mole_colourcube" end,
    GetCCPhaseFn = function() return "mole_phase" end,
}
ThePlayer.components.playervision = playervision
playervision_postconstruct(playervision)

current_head = head("molehat")
current_equips = {head = current_head}
calls.events = {}
playervision:UpdateCCTable()
expect_equal(calls.events.ccoverrides.count, 2,
    "Mole Hat vanilla colour override is followed by neutral override")
expect_equal(calls.events.ccoverrides.data, nil,
    "Mole Hat colour override neutralized")
expect_equal(playervision:GetCCTable(), nil,
    "Mole Hat colour cube hidden on activation")
expect_equal(playervision:GetCCPhaseFn(), nil,
    "Mole Hat colour phase hidden on activation")

local function TestHiddenOverlay(path, toggle_method, description)
    local widget = {
        hidden = false,
        original_toggle_calls = 0,
        Hide = function(self) self.hidden = true end,
    }
    widget[toggle_method] = function(self)
        self.original_toggle_calls = self.original_toggle_calls + 1
        self.hidden = false
    end

    class_postconstructors[path](widget)
    widget.hidden = false
    widget[toggle_method](widget, true)
    expect_equal(widget.original_toggle_calls, 1,
        description .. " preserves vanilla toggle")
    expect_equal(widget.hidden, true, description .. " frame hidden")
end

TestHiddenOverlay("widgets/gogglesover", "ToggleGoggles", "goggle")
TestHiddenOverlay("widgets/nutrientsover", "ToggleNutrients", "nutrient")
TestHiddenOverlay("widgets/scrapmonocleover", "Toggle", "scrap monocle")
TestHiddenOverlay("widgets/roseglassesover", "Toggle", "rose glasses")

local inspectacles_alpha = 1
local inspectacles_hidden = false
local inspectacles_toggle_calls = 0
local inspectacles_animstate = {
    SetMultColour = function(_, _, _, _, alpha)
        inspectacles_alpha = alpha
    end,
}
local inspectacles_widget = {
    pinger = {},
    GetAnimState = function() return inspectacles_animstate end,
    Hide = function() inspectacles_hidden = true end,
    Toggle = function() inspectacles_toggle_calls = inspectacles_toggle_calls + 1 end,
}
class_postconstructors["widgets/inspectaclesover"](inspectacles_widget)
inspectacles_widget:Toggle(true)
expect_equal(inspectacles_toggle_calls, 1,
    "Inspectacles preserves vanilla toggle and radar state")
expect_equal(inspectacles_alpha, 0, "Inspectacles frame transparent")
expect_equal(inspectacles_hidden, false,
    "Inspectacles parent stays visible for radar pings")

current_head = head("lunarplanthat")
current_equips = {head = current_head}
vignette_hidden = false
hud:OnUpdate(0.1)
expect_equal(calls.hud_updated, true, "original HUD update")
expect_equal(vignette_hidden, false, "Brightshade does not alter HUD vignette")

player_postinit(ThePlayer)
expect_equal(type(player_periodic), "function", "equipment visual task")
player_periodic(ThePlayer)
expect_equal(#mod_logs, 0, "debug-disabled build stays silent")

local purple_amulet = head("purpleamulet")
current_head = nil
current_equips = {body = purple_amulet}
sanity_lunacy_mode = false
visual_percent, visual_lunacy = colourcube_read(sanity_replica)
expect_equal(visual_percent, 1,
    "Nightmare Amulet gives colourcube neutral percent")
expect_equal(visual_lunacy, false,
    "Nightmare Amulet keeps real sanity mode")
vignette_hidden = false
hud:OnUpdate(0.1)
expect_equal(vignette_hidden, true, "Nightmare Amulet vignette")

host_print("Clear Vision modmain smoke tests passed")
