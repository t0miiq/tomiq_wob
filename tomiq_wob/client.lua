local attached = nil     -- { hash = number, obj = number }
local cachedWeapons = {}  -- array of { hash, nameLower, components, tint }
local lastPed = nil

local function normWeaponName(name)
    if not name then return nil end
    name = tostring(name)

    if name:find('weapon_') then
        return name:lower()
    end

    if name:find('WEAPON_') then
        return ('weapon_%s'):format(name:gsub('WEAPON_', ''):lower())
    end

    return name:lower()
end

local function itemNameToHash(itemName)
    itemName = normWeaponName(itemName)
    if not itemName then return nil end

    if itemName:sub(1, 7) == 'weapon_' then
        local gta = ('WEAPON_%s'):format(itemName:sub(8):upper())
        return joaat(gta)
    end

    return joaat(itemName:upper())
end

local function inList(list, nameLower)
    for i = 1, #list do
        if normWeaponName(list[i]) == nameLower then
            return true
        end
    end
    return false
end

local function isBlacklisted(itemNameLower)
    return inList(Config.Blacklist, itemNameLower)
end

local function isAllowed(itemNameLower)
    if Config.OnlyLongWeapons then
        return true
    end
    return inList(Config.WeaponList, itemNameLower)
end

local function isLongWeapon(hash)
    -- Weapon groups (GTA natives)
    -- 970310034 = rifles, 1159398588 = shotguns, 3082541095 = snipers, 2725924767 = SMG
    local grp = GetWeapontypeGroup(hash)
    return (grp == 970310034) or (grp == 1159398588) or (grp == 3082541095) or (grp == 2725924767)
end

local function safeDelete(obj)
    if obj and DoesEntityExist(obj) then
        DeleteEntity(obj)
    end
end

local function clearAttached()
    if attached then
        safeDelete(attached.obj)
        attached = nil
    end
end

local function resolveComponentHash(componentName)
    if not componentName then return nil end
    componentName = tostring(componentName)

    -- If metadata already stores COMPONENT_* strings
    if Config.AcceptComponentStrings and componentName:find('COMPONENT_') then
        return joaat(componentName)
    end

    -- ox item names like at_suppressor_light
    local mapped = Config.ComponentMap[componentName]
    if mapped and mapped:find('COMPONENT_') then
        return joaat(mapped)
    end

    -- best effort: if someone passes "component_at_ar_flsh"
    return joaat(componentName:upper())
end

local function refreshInventoryWeapons()
    local ok, items = pcall(function()
        return exports.ox_inventory:GetPlayerItems()
    end)

    if not ok or type(items) ~= 'table' then
        cachedWeapons = {}
        return
    end

    local out, seen = {}, {}
    for i = 1, #items do
        local it = items[i]
        local name = it and it.name
        if name then
            local n = normWeaponName(name)
            if n and n:sub(1, 7) == 'weapon_' and not isBlacklisted(n) and isAllowed(n) then
                local hash = itemNameToHash(n)
                if hash and hash ~= 0 then
                    if (not Config.OnlyLongWeapons) or isLongWeapon(hash) then
                        if not seen[hash] then
                            seen[hash] = true
                            out[#out + 1] = {
                                hash = hash,
                                name = n,
                                components = (it.metadata and it.metadata.components) or (it.metadata and it.metadata.attachments) or nil,
                                tint = (it.metadata and it.metadata.tint) or (it.metadata and it.metadata.tintIndex) or nil
                            }
                        end
                    end
                end
            end
        end
    end

    cachedWeapons = out
end

local function applyComponentsToWeaponObject(weaponObj, components)
    if not components then return end
    if type(components) ~= 'table' then return end

    for i = 1, #components do
        local comp = components[i]
        local compName = comp
        if type(comp) == 'table' then
            compName = comp.name or comp.component or comp[1]
        end

        local compHash = resolveComponentHash(compName)
        if compHash and compHash ~= 0 then
            -- native exists in client
            GiveWeaponComponentToWeaponObject(weaponObj, compHash)
        end
    end
end

local function attachWeaponOnBack(ped, weaponData)
    if attached and attached.hash == weaponData.hash and DoesEntityExist(attached.obj) then
        return
    end

    clearAttached()

    -- Create weapon object (so components can be applied)
    local x, y, z = table.unpack(GetEntityCoords(ped))
    local weaponObj = CreateWeaponObject(weaponData.hash, 0, x, y, z, true, 1.0, 0)
    if not weaponObj or weaponObj == 0 or not DoesEntityExist(weaponObj) then
        return
    end

    SetEntityCollision(weaponObj, false, false)
    SetEntityCompletelyDisableCollision(weaponObj, true, true)
    SetEntityAsMissionEntity(weaponObj, true, true)

    if weaponData.tint ~= nil then
        local tint = tonumber(weaponData.tint)
        if tint then
            SetWeaponObjectTintIndex(weaponObj, tint)
        end
    end

    applyComponentsToWeaponObject(weaponObj, weaponData.components)

    local cfg = Config.Back
    AttachEntityToEntity(
        weaponObj,
        ped,
        GetPedBoneIndex(ped, cfg.bone),
        cfg.pos.x, cfg.pos.y, cfg.pos.z,
        cfg.rot.x, cfg.rot.y, cfg.rot.z,
        true, true, false, true, 2, true
    )

    attached = { hash = weaponData.hash, obj = weaponObj }
end

local function updateAttachments()
    local ped = PlayerPedId()
    if not ped or ped == 0 then return end

    if lastPed ~= ped then
        clearAttached()
        lastPed = ped
        refreshInventoryWeapons()
    end

    if Config.HideInVehicle and IsPedInAnyVehicle(ped, false) then
        clearAttached()
        return
    end

    local selected = GetSelectedPedWeapon(ped)

    -- pick first eligible weapon (max 1), excluding selected
    local desired = nil
    for i = 1, #cachedWeapons do
        local w = cachedWeapons[i]
        if w.hash ~= selected and w.hash ~= joaat('WEAPON_UNARMED') then
            desired = w
            break
        end
    end

    if not desired then
        clearAttached()
        return
    end

    attachWeaponOnBack(ped, desired)
end

AddEventHandler('ox_inventory:updateInventory', function()
    refreshInventoryWeapons()
end)

RegisterNetEvent('esx:playerLoaded', function()
    clearAttached()
    refreshInventoryWeapons()
end)

RegisterNetEvent('esx:onPlayerSpawn', function()
    clearAttached()
    refreshInventoryWeapons()
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then
        clearAttached()
    end
end)

CreateThread(function()
    Wait(1500)
    refreshInventoryWeapons()

    while true do
        updateAttachments()
        Wait(Config.Tick or 600)
    end
end)
