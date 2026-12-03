-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/MConfig/EquipFun_NoviceServer.txt

EquipFun = {}
local EquipPos = CommonFun.EquipPos

local function _CheckSpiritType_1or2(id)
    local staticEquip = Table_Equip[id]
    if not staticEquip then
        return false
    end
    return staticEquip.SpiritType == 1 or staticEquip.SpiritType == 2
end

local function _CheckEquipIsNew(id)
    local staticEquip = Table_Equip[id]
    local ok
    if nil == staticEquip then
        ok = false
    else
        ok = staticEquip.IsNew == 1 or staticEquip.IsNew == 2
    end
    return ok
end

local function _CheckEquipIsNotNew(id)
    local staticEquip = Table_Equip[id]
    local ok
    if nil == staticEquip then
        ok = false
    else
        ok = staticEquip.IsNew == 1 or staticEquip.IsNew == 2
    end
    return ok
end

local function _CheckEquipIsWeapon(id)
    local staticEquip = Table_Equip[id]
    return nil ~= staticEquip and staticEquip.EquipType == 1
end

local function _CheckIsEquipCompose(id)
    return nil ~= Table_EquipCompose[id]
end

local function _CheckIsSnowEquip(id)
    local staticEquip = Table_Equip[id]
    return nil ~= staticEquip and staticEquip.IsNew == 2
end

local function _CheckOtherAccessoryIsSnowEquip(srcUser, pos)
    local other_pos = pos == EquipPos.EEQUIPPOS_ACCESSORY1 and EquipPos.EEQUIPPOS_ACCESSORY2
        or EquipPos.EEQUIPPOS_ACCESSORY1
    local other_equip = srcUser:getEquip(CommonFun.PackType.EPACKTYPE_EQUIP, other_pos)
    return other_equip and _CheckIsSnowEquip(other_equip.id)
end

function EquipFun.Common_CheckPutOnEquip(main_equip_id, srcUser, pos)
    local shadow_equip_id = srcUser:getEquip(CommonFun.PackType.EPACKTYPE_SHADOWEQUIP, pos).id
    if shadow_equip_id == 0 then
        return 0
    end
    if srcUser:HasBuffID(137860) and _CheckEquipIsWeapon(main_equip_id) then
        return 0
    end
    if _CheckIsEquipCompose(shadow_equip_id) then
        return _CheckEquipIsNew(main_equip_id) and 0 or 43357
    end
    if not _CheckSpiritType_1or2(shadow_equip_id) then
        return
    end
    return _CheckEquipIsNotNew(main_equip_id) and 0 or 43358
end

function EquipFun.CanEquip_Shadow_Shield(shadow_equip_id, srcUser, pos)
    if srcUser:HasBuffID(137860) then
        return 0
    end
    if srcUser:GetClassID() ~= 685 then
        return EquipFun.Common_CheckPutOnViceEquip(shadow_equip_id, srcUser, pos)
    end
    local equipinfo = srcUser:getEquip(CommonFun.PackType.EPACKTYPE_EQUIP, pos)
    if equipinfo.id == 0 or not _CheckEquipIsWeapon(equipinfo.id) then
        return EquipFun.Common_CheckPutOnViceEquip(shadow_equip_id, srcUser, pos)
    else
        return 0
    end
end

function EquipFun.Common_CheckPutOnViceEquip(shadow_equip_id, srcUser, pos)
    local main_equip_id = srcUser:getEquip(CommonFun.PackType.EPACKTYPE_EQUIP, pos).id
    if main_equip_id == 0 then
        return (_CheckIsEquipCompose(shadow_equip_id) or _CheckSpiritType_1or2(shadow_equip_id))
            and 0
            or 43359
    elseif _CheckEquipIsNew(main_equip_id) then
        return _CheckIsEquipCompose(shadow_equip_id) and 0 or 43360
    else
        return _CheckSpiritType_1or2(shadow_equip_id) and 0 or 43361
    end
end

function EquipFun.DefaultSuccess()
    return 0
end

function EquipFun.GetEquipID(srcUser, package_type, pos)
    local equipinfo = srcUser:getEquip(package_type, pos)
    return equipinfo.id
end

function EquipFun.CanEquip_Accessory1(id, srcUser, pos)
    if _CheckIsSnowEquip(id) and _CheckOtherAccessoryIsSnowEquip(srcUser, pos) then
        return 43734
    end
    local shadow_equip_Accessory1 = EquipFun.GetEquipID(srcUser,
        CommonFun.PackType.EPACKTYPE_SHADOWEQUIP, pos)
    if shadow_equip_Accessory1 == 0 then
        return 0
    end
    if _CheckIsEquipCompose(shadow_equip_Accessory1) then
        return _CheckEquipIsNew(id) and 0 or 43357
    end
    if not _CheckSpiritType_1or2(shadow_equip_Accessory1) then
        return -1
    end
    return _CheckEquipIsNotNew(id) and 0 or 43358
end

function EquipFun.CanEquip_Accessory2(id, srcUser, pos)
    if _CheckIsSnowEquip(id) and _CheckOtherAccessoryIsSnowEquip(srcUser, pos) then
        return 43734
    end
    local shadow_equip_Accessory2 = EquipFun.GetEquipID(srcUser,
        CommonFun.PackType.EPACKTYPE_SHADOWEQUIP, pos)
    if shadow_equip_Accessory2 == 0 then
        return 0
    end
    if _CheckIsEquipCompose(shadow_equip_Accessory2) then
        return _CheckEquipIsNew(id) and 0 or 43357
    end
    if not _CheckSpiritType_1or2(shadow_equip_Accessory2) then
        return -1
    end
    return _CheckEquipIsNotNew(id) and 0 or 43358
end

function EquipFun.CanEquip_Shadow_Accessory1(id, srcUser, pos)
    local main_equip_Accessory1 = EquipFun.GetEquipID(srcUser, CommonFun.PackType.EPACKTYPE_EQUIP,
        pos)
    if main_equip_Accessory1 == 0 then
        return (_CheckIsEquipCompose(id) or _CheckSpiritType_1or2(id)) and 0 or 43359
    end
    if _CheckEquipIsNotNew(main_equip_Accessory1) then
        return _CheckSpiritType_1or2(id) and 0 or 43361
    end
    if not _CheckEquipIsNew(main_equip_Accessory1) then
        return -1
    end
    return _CheckIsEquipCompose(id) and 0 or 43360
end

function EquipFun.CanEquip_Shadow_Accessory2(id, srcUser, pos)
    local main_equip_Accessory2 = EquipFun.GetEquipID(srcUser, CommonFun.PackType.EPACKTYPE_EQUIP,
        pos)
    if main_equip_Accessory2 == 0 then
        return (_CheckIsEquipCompose(id) or _CheckSpiritType_1or2(id)) and 0 or 43359
    end
    if _CheckEquipIsNotNew(main_equip_Accessory2) then
        return _CheckSpiritType_1or2(id) and 0 or 43361
    end
    if not _CheckEquipIsNew(main_equip_Accessory2) then
        return -1
    end
    return _CheckIsEquipCompose(id) and 0 or 43360
end

EquipFun.EquipCheckFunc = {
    [EquipPos.EEQUIPPOS_SHIELD] = EquipFun.Common_CheckPutOnEquip,
    [EquipPos.EEQUIPPOS_ARMOUR] = EquipFun.Common_CheckPutOnEquip,
    [EquipPos.EEQUIPPOS_ROBE] = EquipFun.Common_CheckPutOnEquip,
    [EquipPos.EEQUIPPOS_SHOES] = EquipFun.Common_CheckPutOnEquip,
    [EquipPos.EEQUIPPOS_ACCESSORY1] = EquipFun.CanEquip_Accessory1,
    [EquipPos.EEQUIPPOS_ACCESSORY2] = EquipFun.CanEquip_Accessory2,
    [EquipPos.EEQUIPPOS_WEAPON] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_HEAD] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_FACE] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_MOUTH] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_BACK] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_TAIL] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_MOUNT] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_BARROW] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_ARTIFACT] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_ARTIFACT_HEAD] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_ARTIFACT_BACK] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_ARTIFACT_RING1] = EquipFun.DefaultSuccess
}
EquipFun.ShadowEquipCheckFunc = {
    [EquipPos.EEQUIPPOS_SHIELD] = EquipFun.CanEquip_Shadow_Shield,
    [EquipPos.EEQUIPPOS_ARMOUR] = EquipFun.Common_CheckPutOnViceEquip,
    [EquipPos.EEQUIPPOS_ROBE] = EquipFun.Common_CheckPutOnViceEquip,
    [EquipPos.EEQUIPPOS_SHOES] = EquipFun.Common_CheckPutOnViceEquip,
    [EquipPos.EEQUIPPOS_ACCESSORY1] = EquipFun.CanEquip_Shadow_Accessory1,
    [EquipPos.EEQUIPPOS_ACCESSORY2] = EquipFun.CanEquip_Shadow_Accessory2,
    [EquipPos.EEQUIPPOS_WEAPON] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_HEAD] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_FACE] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_MOUTH] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_BACK] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_TAIL] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_MOUNT] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_BARROW] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_ARTIFACT] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_ARTIFACT_HEAD] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_ARTIFACT_BACK] = EquipFun.DefaultSuccess,
    [EquipPos.EEQUIPPOS_ARTIFACT_RING1] = EquipFun.DefaultSuccess
}

function EquipFun.CanEquip(package_type, pos, id, srcUser)
    if not srcUser then
        return -1
    end
    if package_type == CommonFun.PackType.EPACKTYPE_EQUIP then
        local func = EquipFun.EquipCheckFunc[pos]
        if func then
            return func(id, srcUser, pos)
        end
    else
        local func = EquipFun.ShadowEquipCheckFunc[pos]
        if func then
            return func(id, srcUser, pos)
        end
    end
    return -1
end
