Config = {}

-- How often to re-check selected weapon / vehicle state (ms)
Config.Tick = 600

-- Hide attached weapon while in any vehicle
Config.HideInVehicle = true

-- Only show weapons on BACK (single slot)
Config.MaxAttached = 1

-- If true: only attach long weapons (rifles/shotguns/snipers/smgs)
Config.OnlyLongWeapons = true

-- Allowlist (used when OnlyLongWeapons = false)
-- Accepts BOTH formats:
--   'WEAPON_CARBINERIFLE'  OR  'weapon_carbinerifle'
Config.WeaponList = {
    'weapon_carbinerifle',
    'weapon_assaultrifle',
    'weapon_specialcarbine',
    'weapon_bullpuprifle',
    'weapon_smg',
    'weapon_pumpshotgun',
    'weapon_assaultshotgun',
    'weapon_sniperrifle',
    'weapon_heavysniper',
}

-- Items/weapons never shown on body
Config.Blacklist = {
    'weapon_stungun',
    'weapon_petrolcan',
    'weapon_fireextinguisher',
    'weapon_flashlight',
    'weapon_nightstick',
}

-- BACK placement (tweak to taste)
Config.Back = {
    bone = 24818, -- SKEL_Spine2
    pos  = vec3(0.18, -0.20, 0.02),
    rot  = vec3(0.0, 0.0, 180.0),
}

-- Attachment visibility:
-- ox_inventory weapon metadata often stores components as item names like:
--   'at_suppressor_light', 'at_clip_extended_rifle', ...
-- This map converts them to GTA component names (COMPONENT_...).
-- If your components are custom, just add them here.
Config.ComponentMap = {
    -- Suppressors
    at_suppressor_light = 'COMPONENT_AT_PI_SUPP',
    at_suppressor_heavy = 'COMPONENT_AT_AR_SUPP_02',
    at_suppressor = 'COMPONENT_AT_AR_SUPP',

    -- Grips / Flashlight
    at_grip = 'COMPONENT_AT_AR_AFGRIP',
    at_flashlight = 'COMPONENT_AT_AR_FLSH',

    -- Scopes (common)
    at_scope_macro = 'COMPONENT_AT_SCOPE_MACRO',
    at_scope_small = 'COMPONENT_AT_SCOPE_SMALL',
    at_scope_medium = 'COMPONENT_AT_SCOPE_MEDIUM',
    at_scope_large = 'COMPONENT_AT_SCOPE_LARGE',

    -- Extended mags
    at_clip_extended_pistol = 'COMPONENT_PISTOL_CLIP_02',
    at_clip_extended_smg    = 'COMPONENT_SMG_CLIP_02',
    at_clip_extended_rifle  = 'COMPONENT_CARBINERIFLE_CLIP_02',

    -- Drums (examples)
    at_clip_drum_smg        = 'COMPONENT_SMG_CLIP_03',
    at_clip_drum_rifle      = 'COMPONENT_COMPACTRIFLE_CLIP_03',
}

-- If your metadata already contains COMPONENT_* strings, this stays true and it will work automatically.
Config.AcceptComponentStrings = true
