-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/MConfig/SkillHelperFunc_NoviceServer.txt

SkillHelperFunc = {}
local Base_PreConditionType = {
    AfterUseSkill = 1,
    WearEquip = 2,
    HpLessThan = 3,
    MyselfState = 4,
    Partner = 5,
    Buff = 6,
    LearnedSkill = 7,
    BeingState = 8,
    EquipTakeOff = 9,
    EquipBreak = 10
}
local SKILL_ABACHECK = 1
local SKILL_ARCH = 2
local SKILL_Lianhuan = 3
local SKILL_HUPAO = 4
local SKILL_Machine = 5
local SKILL_WOLF = 6
local SKILL_POISON = 7
local SKILL_SOLO = 8
local SKILL_ENSEMBLE = 9
local SKILL_PIONEER = 10
local SKILL_STONE = 11
local SKILL_ENSEMBLEDOUBLE = 12
local SKILL_ROTATE_POINT = 13
local Pro_PreCondtionType = {
    [SKILL_ABACHECK] = { baseTypes = { 6 } },
    [SKILL_ARCH] = { baseTypes = { 6 } },
    [SKILL_Lianhuan] = { baseTypes = { 6 } },
    [SKILL_HUPAO] = { baseTypes = { 6 } },
    [SKILL_Machine] = { baseTypes = { 2, 6 } },
    [SKILL_WOLF] = { baseTypes = { 5, 6 } },
    [SKILL_POISON] = { baseTypes = { 6 } },
    [SKILL_SOLO] = { baseTypes = { 2, 6 } },
    [SKILL_ENSEMBLE] = { baseTypes = { 2, 6 } },
    [SKILL_PIONEER] = { baseTypes = { 2, 6 } },
    [SKILL_STONE] = { baseTypes = { 6 } },
    [SKILL_ENSEMBLEDOUBLE] = { baseTypes = { 2, 6 } },
    [SKILL_ROTATE_POINT] = { baseTypes = { 6 } }
}

function SkillHelperFunc.GetProRelateCheckTypes(proType)
    local config = Pro_PreCondtionType[proType]
    if config then
        return config.baseTypes
    else
        return nil
    end
end

function SkillHelperFunc.CheckPrecondtionByProType(proType, srcuser, skillid)
    if proType == nil or srcuser == nil then
        return false
    end
    local func = Pro_PreCondtionType[proType].Func
    if func then
        return func(srcuser, skillid)
    end
    error(string.format("我，申林，素质差，没配%s这个类型的检查函数", proType))
    return false
end

function SkillHelperFunc.AbaPreCheck(srcuser)
    if not srcuser:HasBuffID(100510) then
        return false
    end
    if srcuser:HasBuffID(35010430) then
        return true
    end
    local powerLayer = srcuser:GetBuffLayer(100500)
    if powerLayer == 0 then
        return false
    end
    if not (1 <= powerLayer) then
        return false
    end
    if srcuser:HasBuffID(100700) then
        return true
    end
    if not (3 <= powerLayer) then
        return false
    end
    if srcuser:HasBuffID(100631) then
        return true
    end
    if not (4 <= powerLayer) then
        return false
    end
    if srcuser:HasBuffID(100620) or srcuser:HasBuffID(100685) then
        return true
    end
    return 5 <= powerLayer
end

function SkillHelperFunc.ARCH(srcuser)
    return (srcuser:HasBuffID(100510) or srcuser:HasBuffID(100500)) and true or false
end

function SkillHelperFunc.Lianhuan(srcuser)
    return (srcuser:HasBuffID(100685) or srcuser:HasBuffID(100600)) and true or false
end

function SkillHelperFunc.HUPAO(srcuser)
    local powerLayer = srcuser:GetBuffLayer(100500)
    return not (not srcuser:HasBuffID(100510) or not (2 <= powerLayer))
end

function SkillHelperFunc.Machine(srcuser)
    if srcuser:HasBuffID(117856) then
        return true
    end
    if srcuser:HasBuffID(184005) then
        return true
    end
    local machine = srcuser:GetEquipedID(13)
    if srcuser:HasBuffID(132350) then
        if machine == 25400
            or machine == 25401
            or machine == 25402
            or machine == 25403
            or machine == 25404
            or machine == 25405
            or machine == 25406
            or machine == 25407 then
            return true
        end
    end
    return srcuser:GetNpcID() == 580050 or srcuser:GetNpcID() == 580500
end

function SkillHelperFunc.WOLF(srcuser)
    return (srcuser:IsPartner(5049)
        or srcuser:IsPartner(5090)
        or srcuser:IsPartner(6657)
        or srcuser:HasBuffID(117460))
        and true
        or false
end

function SkillHelperFunc.POISON(srcuser)
    return srcuser:HasBuffID(116015) and true or false
end

function SkillHelperFunc.SOLO(srcuser)
    return srcuser:GetEquipedWeaponType() == 260 or srcuser:GetEquipedWeaponType() == 270
end

function SkillHelperFunc.ENSEMBLE(srcuser, skillid)
    return srcuser:GetEquipedWeaponType() == 260 or srcuser:GetEquipedWeaponType() == 270
end

function SkillHelperFunc.ENSEMBLEDOUBLE(srcuser, skillid)
    if srcuser:GetEquipedWeaponType() ~= 260 and srcuser:GetEquipedWeaponType() ~= 270 then
        return false
    end
    return srcuser:HasBuffID(1005010) and true or false
end

function SkillHelperFunc.PIONEER(srcuser)
    if srcuser:HasBuffID(117856) then
        return false
    end
    local machine = srcuser:GetEquipedID(13)
    return machine == 25400
        or machine == 25401
        or machine == 25402
        or machine == 25403
        or machine == 25404
        or machine == 25405
        or machine == 25406
        or machine == 25407
end

function SkillHelperFunc.STONE(srcuser)
    return not srcuser:HasBuffID(157361)
end

function SkillHelperFunc.ROTATEPOINT(srcuser)
    if not srcuser:HasBuffID(35010310) then
        return true
    end
    local num = srcuser:GetBuffLayer(116080) or 0
    local value = srcuser:GetGemValue(31132) or 0
    local snowStoneLv = srcuser:GetEquipSnowStoneLv(385504) or 0
    local limit = 15 + value / 1000 + snowStoneLv
    return limit <= num
end

Pro_PreCondtionType[SKILL_ABACHECK].Func = SkillHelperFunc.AbaPreCheck
Pro_PreCondtionType[SKILL_ARCH].Func = SkillHelperFunc.ARCH
Pro_PreCondtionType[SKILL_Lianhuan].Func = SkillHelperFunc.Lianhuan
Pro_PreCondtionType[SKILL_HUPAO].Func = SkillHelperFunc.HUPAO
Pro_PreCondtionType[SKILL_Machine].Func = SkillHelperFunc.Machine
Pro_PreCondtionType[SKILL_WOLF].Func = SkillHelperFunc.WOLF
Pro_PreCondtionType[SKILL_POISON].Func = SkillHelperFunc.POISON
Pro_PreCondtionType[SKILL_SOLO].Func = SkillHelperFunc.SOLO
Pro_PreCondtionType[SKILL_ENSEMBLE].Func = SkillHelperFunc.ENSEMBLE
Pro_PreCondtionType[SKILL_PIONEER].Func = SkillHelperFunc.PIONEER
Pro_PreCondtionType[SKILL_STONE].Func = SkillHelperFunc.STONE
Pro_PreCondtionType[SKILL_ENSEMBLEDOUBLE].Func = SkillHelperFunc.ENSEMBLEDOUBLE
Pro_PreCondtionType[SKILL_ROTATE_POINT].Func = SkillHelperFunc.ROTATEPOINT

function SkillHelperFunc.DoDynamicCost(costtype, srcUser, skillid)
    local func = SkillHelperFunc.DynamicCostFunc[costtype]
    if func == nil then
        return
    else
        return func(srcUser, skillid)
    end
end

function SkillHelperFunc.DoDynamicCost_Aba(srcUser, skillid)
    if not srcUser:HasBuffID(100510) then
        return false
    end
    if srcUser:HasBuffID(35010430) then
        return true
    end
    local powerLayer = srcUser:GetBuffLayer(100500)
    if powerLayer == 0 then
        return false
    end
    if not (1 <= powerLayer) then
        return false
    end
    if srcUser:HasBuffID(100700) then
        srcUser:DelSkillBuff(100500, 1)
        return true
    end
    if not (3 <= powerLayer) then
        return false
    end
    if srcUser:HasBuffID(100631) then
        srcUser:DelSkillBuff(100500, 3)
        return true
    end
    if not (4 <= powerLayer) then
        return false
    end
    if srcUser:HasBuffID(100620) or srcUser:HasBuffID(100685) then
        srcUser:DelSkillBuff(100500, 4)
        return true
    end
    if 5 <= powerLayer then
        srcUser:DelSkillBuff(100500, 5)
        return true
    else
        return false
    end
end

function SkillHelperFunc.DoDynamicCost_Arch(srcUser, skillid)
    if srcUser == nil then
        return
    end
    local inBomb = srcUser:HasBuffID(100510)
    if inBomb == true then
        return
    end
    srcUser:DelSkillBuff(100500, 1)
end

function SkillHelperFunc.DoDynamicCost_Lianhuan(srcUser, skillid)
    if srcUser == nil then
        return
    end
    if srcUser:HasBuffID(100685) then
        return
    end
    if srcUser:HasBuffID(100600) then
        srcUser:DelSkillBuff(100600, 1)
        return
    else
        return
    end
end

function SkillHelperFunc.DoDynamicCost_Potian(srcUser, skillid)
    if srcUser == nil then
        return
    end
    local powerLayer = srcUser:GetBuffLayer(100500)
    srcUser:DelSkillBuff(100500, powerLayer)
end

SkillHelperFunc.DynamicCostFunc = {
    [1] = SkillHelperFunc.DoDynamicCost_Aba,
    [2] = SkillHelperFunc.DoDynamicCost_Arch,
    [3] = SkillHelperFunc.DoDynamicCost_Lianhuan,
    [4] = SkillHelperFunc.DoDynamicCost_Potian
}
