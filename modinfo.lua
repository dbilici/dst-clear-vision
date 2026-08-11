name = "Clear Vision"
description = [[
Client-only controls for intrusive equipment screen effects.

Clear Vision can hide:
- Bone Helm insanity screen effect toggle
- Enlightened Crown lunacy screen effect toggle
- Nightmare Amulet forced insanity screen effect toggle
- Mole Hat colour-filter toggle; night vision stays functional
- Decorative goggle, nutrient, monocle, rose-glass, and Inspectacles frame toggles
- Storm vision, highlights, and Inspectacles radar remain functional
- Equipment models and gameplay behavior remain unchanged
- All options live in the standard Mods configuration menu
]]
author = "k0za1ak"
version = "1.0.0"
api_version = 10

icon_atlas = "modicon.xml"
icon = "modicon.tex"

client_only_mod = true
all_clients_require_mod = false

dont_starve_compatible = false
reign_of_giants_compatible = false
shipwrecked_compatible = false
dst_compatible = true

local effect_options = {
    {description = "Hidden", data = true},
    {description = "Vanilla", data = false},
}

configuration_options = {
    {
        name = "bone_helm",
        label = "Bone Helm Screen FX",
        hover = "Hide forced-insanity colour, distortion, and vignette while keeping gameplay unchanged.",
        options = effect_options,
        default = true,
    },
    {
        name = "enlightened_crown",
        label = "Enlightened Crown FX",
        hover = "Hide forced-enlightenment colour and lunacy post-processing.",
        options = effect_options,
        default = true,
    },
    {
        name = "brightshade_helm",
        label = "Goggle Screen Frame",
        hover = "Hide the decorative frame used by Brightshade Helm, Desert Goggles, Moonstorm Goggles, and Pumpkin Hat. Vision benefits remain active.",
        options = effect_options,
        default = true,
    },
    {
        name = "purple_amulet",
        label = "Nightmare Amulet FX",
        hover = "Hide the Purple Gem Amulet's forced-insanity screen effect.",
        options = effect_options,
        default = true,
    },
    {
        name = "mole_hat",
        label = "Mole Hat Colour Filter",
        hover = "Hide the colour-cube filter while preserving night-vision brightness.",
        options = effect_options,
        default = true,
    },
    {
        name = "nutrient_goggles",
        label = "Nutrient Goggles Overlay",
        hover = "Hide the full-screen nutrient overlay while preserving plant information.",
        options = effect_options,
        default = true,
    },
    {
        name = "scrap_monocle",
        label = "Scrap Monocle Frame",
        hover = "Hide the animated monocle frame while preserving its camera and vision benefits.",
        options = effect_options,
        default = true,
    },
    {
        name = "rose_glasses",
        label = "Rose Glasses Frame",
        hover = "Hide the rose-coloured screen frame while preserving revealed world information.",
        options = effect_options,
        default = true,
    },
    {
        name = "inspectacles",
        label = "Inspectacles Frame",
        hover = "Hide only the screen frame. Directional radar pings remain visible and functional.",
        options = effect_options,
        default = true,
    },
    {
        name = "debug_mode",
        label = "Debug Logging",
        hover = "Print Clear Vision equipment and visual-state changes to the client log.",
        options = {
            {description = "Disabled", data = false},
            {description = "Enabled", data = true},
        },
        default = false,
    },
}
