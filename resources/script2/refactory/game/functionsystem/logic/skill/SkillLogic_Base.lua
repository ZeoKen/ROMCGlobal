-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/Skill/SkillLogic_Base.txt

SkillLogic_Base = {}
local DefaultActionCast = "reading"
local DefaultActionAttack = "attack"
local DefaultDynamicActionAttack = { "use_skill" }
local mNavMeshPathAgent = NavMeshPathAgent()
local DamageType = CommonFun.DamageType
local FindCreature = SceneCreatureProxy.FindCreature
local ArrayPushBack = TableUtility.ArrayPushBack
local ArrayClear = TableUtility.ArrayClear
local ArrayUnique = TableUtility.ArrayUnique
local TableClear = TableUtility.TableClear
local _RoleDefines_Camp = RoleDefines_Camp
local tempVector3 = LuaVector3.Zero()
local dirVector3 = LuaVector3.Zero()
local tempCreatureArray = {}
local tempTable = {}
local tempCalcDamageParams = { skillIDAndLevel = 0, hitedIndex = 0, hitedCount = 0, pvpMap = false }
local KickSkills = GameConfig.KickSkill.Skills
local KickSkillsMap = {}
for i = 1, #KickSkills do
    KickSkillsMap[ KickSkills[i] ] = true
end
local tempComboEmitParams = { [1] = 0, [2] = 0, [3] = nil, [4] = nil, [5] = nil, [6] = 0 }
SkillLogic_Base.DefaultSearchRange = 40

function SkillLogic_Base.error(...)
    errorLog(...)
end

function SkillLogic_Base.ResolveDoubleDamage(targetCreature, doubleDamage)
    if doubleDamage and doubleDamage ~= 0 then
        return doubleDamage
    end
    return targetCreature and targetCreature:GetDoubleDamage() or 0
end

function SkillLogic_Base.CanHitMoveTargetBySkillID(skillID, targetCreature)
    if targetCreature == nil then
        return false
    end
    local staticData = targetCreature.data and targetCreature.data.staticData
    local canHitSkillIDs = staticData and staticData.Params and staticData.Params.CanHitSkillIDs
    if not canHitSkillIDs then
        return true
    end
    local skillSortID = skillID and math.floor(skillID / 1000) or 0
    if skillSortID <= 0 then
        return false
    end
    for i = 1, #canHitSkillIDs do
        if canHitSkillIDs[i] == skillSortID then
            return true
        end
    end
    return false
end

local CreateSearchTargetInfo = ReusableTable.CreateSearchTargetInfo
local DestroySearchTargetInfo = ReusableTable.DestroySearchTargetInfo
local CreateArray = ReusableTable.CreateArray
local DestroyArray = ReusableTable.DestroyArray
local tempSearchTargetArgs = {
    [1] = {},
    [2] = LuaVector3.Zero(),
    [3] = nil,
    [4] = nil,
    [5] = nil,
    [6] = 0,
    [7] = nil,
    [8] = nil
}

local function CheckDistanceInRange(targetCreature, args, distance)
    return distance <= args[6]
end

local function CheckDistanceInRect(targetCreature, args, distance)
    return args[7]:Contains(targetCreature:GetPosition())
end

local function AddTarget(targetCreature, args)
    if targetCreature.data:NoAccessable() and not args[3]:TargetIncludeHide() then
        return
    end
    local distance = VectorUtility.DistanceXZ(args[2], targetCreature:GetPosition())
    if not args[8](targetCreature, args, distance) then
        return
    end
    if not args[3]:CheckTarget(args[4], targetCreature) then
        return
    end
    if nil == args[5] or args[5](targetCreature, args) then
        local targetInfo = CreateSearchTargetInfo()
        targetInfo[1] = targetCreature
        targetInfo[2] = distance
        ArrayPushBack(args[1], targetInfo)
        return
    else
        return
    end
end

local function SearchTarget(targets, sortComparator)
    local args = tempSearchTargetArgs
    SceneCreatureProxy.ForEachCreature(AddTarget, args)
    local targetInfos = args[1]
    local targetCount = #targetInfos
    if not (0 < targetCount) then
        args[3] = nil
        args[4] = nil
        args[5] = nil
        args[10] = nil
        return targetCount
    end
    if nil ~= sortComparator then
        table.sort(targetInfos, sortComparator)
    end
    do
        local j = #targets + 1
        for i = targetCount, 1, -1 do
            local targetInfo = targetInfos[i]
            targets[j] = targetInfo[1]
            DestroySearchTargetInfo(targetInfo)
            targetInfos[i] = nil
            j = j + 1
        end
        args[3] = nil
        args[4] = nil
        args[5] = nil
        args[10] = nil
    end
    return targetCount
end

local function CheckTarget(targetCreature, args)
    return args[1]:CheckTarget(args[2], targetCreature)
end

local function SortComparator_PriorityNpc(targetInfo1, targetInfo2)
    if targetInfo1:GetCreatureType() == Creature_Type.Npc
        and tempTable[targetInfo1.data.staticData.id] ~= nil then
        return true
    end
    if targetInfo2:GetCreatureType() ~= Creature_Type.Npc
        or tempTable[targetInfo2.data.staticData.id] == nil then
        return
    else
        return false
    end
end

function SkillLogic_Base.SortComparator_Distance(targetInfo1, targetInfo2)
    return targetInfo1[2] > targetInfo2[2]
end

function SkillLogic_Base.SortComparator_TeamFirstDistance(targetInfo1, targetInfo2)
    local inMyTeam1 = targetInfo1[1]:IsInMyTeam()
    local inMyTeam2 = targetInfo2[1]:IsInMyTeam()
    if inMyTeam1 ~= inMyTeam2 then
        return inMyTeam2
    end
    return targetInfo1[2] > targetInfo2[2]
end

function SkillLogic_Base.SortComparator_HatredFirstDistance(targetInfo1, targetInfo2)
    local hatred1 = targetInfo1[1]:IsHatred()
    local hatred2 = targetInfo2[1]:IsHatred()
    if hatred1 ~= hatred2 then
        return hatred2
    end
    return targetInfo1[2] > targetInfo2[2]
end

function SkillLogic_Base.SearchTargetInRange(targets, p, range, skillInfo, creature, filter,
    sortComparator)
    local args = tempSearchTargetArgs
    LuaVector3.Better_Set(args[2], p[1], p[2], p[3])
    args[3] = skillInfo
    args[4] = creature
    args[5] = filter
    args[6] = range
    args[8] = CheckDistanceInRange
    return SearchTarget(targets, sortComparator)
end

function SkillLogic_Base.SearchTargetInRect(targets, p, offset, size, angleY, skillInfo, creature,
    filter, sortComparator)
    local args = tempSearchTargetArgs
    LuaVector3.Better_Set(args[2], p[1], p[2], p[3])
    args[3] = skillInfo
    args[4] = creature
    args[5] = filter
    local rectObject = Game.Object_Rect
    rectObject:PlaceTo(p, angleY or 0)
    if nil == offset then
        rectObject.offset = LuaGeometry.Const_V2_zero
    else
        rectObject.offset = offset
    end
    rectObject.size = size
    rectObject:PlaceTo(p, angleY or 0)
    if nil == offset then
        rectObject.offset = LuaGeometry.Const_V2_zero
    else
        rectObject.offset = offset
    end
    rectObject.size = size
    args[7] = rectObject
    args[8] = CheckDistanceInRect
    return SearchTarget(targets, sortComparator)
end

function SkillLogic_Base.CalcDamageLabelParams(sourcePosition, targetPosition, damageType,
    targetCreature)
    local labelType = nil
    if DamageType.Miss == damageType or DamageType.Barrier == damageType then
        labelType = HurtNumType.Miss
    else
        labelType = HurtNumType.DamageNum_L
        local atRight = ROUtils.IsAtRightOnScreen(sourcePosition, targetPosition)
        if atRight then
            labelType = HurtNumType.DamageNum_R
        end
    end
    local labelColorType = nil
    if DamageType.Normal_Sp == damageType then
        labelColorType = HurtNumColorType.Normal_Sp
    else
        labelColorType = HurtNumColorType.Normal
        if nil ~= targetCreature then
            if Game.Myself == targetCreature then
                labelColorType = HurtNumColorType.Player
            else
                local myTeam = TeamProxy.Instance.myTeam
                local teamMember
                if nil ~= myTeam and nil ~= teamMember then
                    labelColorType = HurtNumColorType.Player
                end
            end
        end
    end
    return labelType, labelColorType
end

function SkillLogic_Base.AllowSelfEffect(creature)
    if nil == creature then
        return false
    end
    if not creature:IsDressed() and not creature.data:GetFeature_IgnoreDress() then
        return false
    end
    return not ((not creature:IsCullingVisible() or 0 < creature:GetCullingDistanceLevel())
        and not creature.data:GetFeature_IgnoreEffectCulling())
end

function SkillLogic_Base.AllowTargetEffect(creature, targetCreature)
    if nil == targetCreature then
        return false
    end
    if targetCreature == Game.Myself then
        return true
    end
    if not targetCreature:IsDressed() then
        return false
    end
    if Game.MapManager:IsIgnoreSceneUIMapCellLod() then
        return true
    end
    return not (not targetCreature:IsCullingVisible()
        or 0 < targetCreature:GetCullingDistanceLevel())
end

function SkillLogic_Base.AllowTargetHurtNum(creature, targetCreature, skillInfo, damageType)
    if not targetCreature then
        return false
    end
    if targetCreature:GetCreatureType() == Creature_Type.Npc then
        local tarUserdata = targetCreature.data and targetCreature.data.userdata
        local opt = tarUserdata and tarUserdata:Get(UDEnum.OPTION)
        if opt == 1 then
            return false
        end
    end
    if targetCreature:IsUIMask(MaskPlayerUIType.HurtNum) then
        return false
    end
    local showHurtNum = ((FunctionPerformanceSetting.Me())):ShowHurtNum()
    if showHurtNum == ShowHurtNum.Team or showHurtNum == ShowHurtNum.Self then
        local _ObMrg = PvpObserveProxy.Instance
        if showHurtNum == ShowHurtNum.Self and _ObMrg:IsRunning() then
            if _ObMrg:IsGhost() then
                return false
            end
            if _ObMrg:IsAttaching() then
                local attachId = _ObMrg:GetAttachPlayer()
                local fromAttachPlayer = creature and creature.data.id == attachId
                return targetCreature.data.id == attachId or fromAttachPlayer
            end
        end
        if creature and creature.IsMyPet and creature:IsMyPet() then
            return true
        end
        if targetCreature.IsMyPet and targetCreature:IsMyPet() then
            return true
        end
        local myself, myID
        if showHurtNum == ShowHurtNum.Team then
            if creature == nil or not creature:IsInMyTeam() and not creature:IsInMyGroup() then
                if not targetCreature:IsInMyTeam() and not targetCreature:IsInMyGroup() then
                    myself = Game.Myself
                    if creature == myself or targetCreature == myself then
                        return true
                    end
                    myID = myself.data.id
                    if creature and creature.data.ownerID and creature.data.ownerID == myID then
                        return true
                    end
                    if targetCreature.data.ownerID and targetCreature.data.ownerID == myID then
                        return true
                    end
                    return not (not creature or creature.data.skillOwner ~= myID)
                end
            end
            return true
        end
        myself = Game.Myself
        if creature == myself or targetCreature == myself then
            return true
        end
        myID = myself.data.id
        if creature and creature.data.ownerID and creature.data.ownerID == myID then
            return true
        end
        if targetCreature.data.ownerID and targetCreature.data.ownerID == myID then
            return true
        end
        return not (not creature or creature.data.skillOwner ~= myID)
    else
        return not skillInfo or not skillInfo:CheckHideTargetDamgeNum(targetCreature)
    end
end

local doubleOffset = LuaVector3(0, 0.3, 0)

function SkillLogic_Base.ShowDamage_Single(damageType, damage, position, labelType, labelColorType,
    targetCreature, skillInfo, creature, doubleDamage)
    if not SkillLogic_Base.AllowTargetEffect(creature, targetCreature) then
        return
    end
    if not SkillLogic_Base.AllowTargetHurtNum(creature, targetCreature, skillInfo, damageType) then
        return
    end
    if DamageType.None == damageType
        or DamageType.Block == damageType
        or DamageType.AutoBlock == damageType
        or DamageType.WeaponBlock == damageType then
        return
    end
    doubleDamage = SkillLogic_Base.ResolveDoubleDamage(targetCreature, doubleDamage)
    local damageStr = nil
    local crit = HurtNum_CritType.None
    if DamageType.Miss == damageType or DamageType.Barrier == damageType then
        damageStr = "Miss"
    elseif DamageType.Treatment == damageType then
        if damage <= 0 then
            return
        end
        labelType = HurtNumType.HealNum
        labelColorType = HurtNumColorType.Treatment
        damageStr = tostring(damage)
    elseif DamageType.Treatment_Sp == damageType then
        if damage <= 0 then
            return
        end
        labelType = HurtNumType.HealNum
        labelColorType = HurtNumColorType.Treatment_Sp
        damageStr = tostring(damage)
    elseif DamageType.LuckyCrit == damageType then
        if damage <= 0 then
            return
        end
        labelColorType = HurtNumColorType.Combo
        damageStr = tostring(damage)
        crit = HurtNum_CritType.Lucky
    elseif DamageType.Crit == damageType then
        if damage <= 0 then
            return
        end
        labelColorType = HurtNumColorType.Combo
        damageStr = tostring(damage)
        if nil == skillInfo or not skillInfo:ShowMagicCrit(targetCreature) then
            crit = HurtNum_CritType.PAtk
        else
            crit = HurtNum_CritType.MAtk
        end
    else
        if damage <= 0 then
            return
        end
        damageStr = tostring(damage)
    end
    SceneUIManager.Instance:ShowDynamicHurtNum(position, damageStr, labelType, labelColorType, crit,
        creature == Game.Myself, targetCreature == Game.Myself)
    if doubleDamage and 0 < doubleDamage then
        SceneUIManager.Instance:ShowDynamicHurtNum(position + doubleOffset, damageStr, labelType,
            labelColorType, crit, creature == Game.Myself, targetCreature == Game.Myself)
    end
    if damageType ~= DamageType.Miss
        and damageType ~= DamageType.Barrier
        and damageType ~= DamageType.Treatment
        and damageType ~= DamageType.Treatment_Sp
        and creature then
        local args = ReusableTable.CreateArray()
        args[1] = RandomAIManager.TriggerConditionEnum.DAMAGE
        args[2] = creature.data.id
        EventManager.Me():PassEvent(PlayerBehaviourEvent.OnTrigger, args)
        ReusableTable.DestroyAndClearArray(args)
    end
end

globalCnt = 1

function SkillLogic_Base.CalcDamage(skillID, creature, targetCreature, targetIndex, targetCount)
    tempCalcDamageParams.skillIDAndLevel = skillID
    tempCalcDamageParams.hitedIndex = targetIndex
    tempCalcDamageParams.hitedCount = targetCount
    tempCalcDamageParams.pvpMap = Game.MapManager:IsPVPMode()
    local damage, damageType, shareDamageInfos = CommonFun.CalcDamage(creature.data,
        targetCreature.data:GetDamageData(), tempCalcDamageParams, SkillLogic_Base)
    damage = math.abs(damage)
    globalCnt = globalCnt + 1
    return damageType, damage, shareDamageInfos
end

local tempDamageArray = {}

function SkillLogic_Base.SplitDamage(damage, damageCount, damageArray)
    if not (1 < damage) or not (1 < damageCount) then
        damageArray[1] = damage
        return 1
    end
    local partDamage = math.max(math.floor(damage / damageCount), 1)
    for i = 1, damageCount - 1 do
        damageArray[i] = partDamage
    end
    damageArray[damageCount] = math.max(damage - partDamage * (damageCount - 1), 1)
    return damageCount
end

function SkillLogic_Base.GetSplitDamage(damage, damageIndex, damageCount)
    damageCount = SkillLogic_Base.SplitDamage(damage, damageCount, tempDamageArray)
    if damageCount < damageIndex then
        damageIndex = damageCount
    end
    return tempDamageArray[damageIndex]
end

function SkillLogic_Base.GetComboEmitParams()
    return tempComboEmitParams
end

function SkillLogic_Base.HitTargetByPhaseData(phaseData, sourceCreatureGUID, ignoreFireEffect)
    local targetCount = phaseData:GetTargetCount()
    if targetCount <= 0 then
        return
    end
    local fromPosition = nil
    local skillInfo = Game.LogicManager_Skill:GetSkillInfo(phaseData:GetSkillID())
    if nil ~= sourceCreatureGUID and 0 ~= sourceCreatureGUID then
        local sourceCreature = FindCreature(sourceCreatureGUID)
        if nil ~= sourceCreature then
            sourceCreature.skill:OnDelayHit(sourceCreature, phaseData)
            if skillInfo:IsSkillDirectionRect(sourceCreature) then
                fromPosition = sourceCreature:GetPosition()
            end
            if skillInfo:NeedPassiveFire() then
                if not ignoreFireEffect or skillInfo:NeedSpecialAttackEffect() then
                    SkillLogic_Base.PassiveFire(sourceCreature, phaseData, skillInfo)
                    return
                end
            end
        end
    end
    local noHitEffect
    if not skillInfo:IsLastHitOnly() or phaseData:GetIsLastHit() then
        noHitEffect = skillInfo:IsFirstHitBackOnly() and not phaseData:GetIsFirstHit()
    else
        noHitEffect = true
    end
    local fireCount = skillInfo:GetFireCount()
    local fireInterval = skillInfo:GetFireInterval()
    if skillInfo:IsLockTargetSkill() or not fireCount or not fireInterval then
        local hitWorker = SkillHitWorker.Create()
        hitWorker:Init(skillInfo, fromPosition or phaseData:GetPosition(), sourceCreatureGUID, 0,
            noHitEffect)
        for i = 1, targetCount do
            hitWorker:AddTargetFromPhaseData(phaseData:GetTarget(i))
        end
        hitWorker:SetHitedTargetGoPos(phaseData:GetHitedTargetPos())
        hitWorker:SetEmitTarget(phaseData:GetEmitTarget())
        hitWorker:Work(1, 1)
        hitWorker:Destroy()
    else
        local sourceCreature = FindCreature(sourceCreatureGUID)
        local interval = fireInterval * 1000
        for i = 1, fireCount do
            local hitWorker = SkillHitWorker.Create()
            hitWorker:Init(skillInfo, fromPosition or phaseData:GetPosition(), sourceCreatureGUID, 0,
                noHitEffect)
            for j = 1, targetCount do
                hitWorker:AddTargetFromPhaseData(phaseData:GetTarget(j))
            end
            hitWorker:SetHitedTargetGoPos(phaseData:GetHitedTargetPos())
            hitWorker:SetEmitTarget(phaseData:GetEmitTarget())
            Game.SkillWorkerManager:CreateWorker_SkillHitDelayWorks(hitWorker, i * interval, i,
                fireCount)
        end
    end
end

function SkillLogic_Base.EmitFire(creature, targetCreature, targetPosition, fireEP, emitParams,
    hitWorker, forceSingleDamage, emitIndex, emitCount, fireEPWeapon, skillInfo, scale)
    if fireEPWeapon then
        LuaVector3.Better_Set(tempVector3, creature.assetRole:GetWeaponFireEP(fireEPWeapon))
    else
        LuaVector3.Better_Set(tempVector3, creature.assetRole:GetEPOrRootPosition(fireEP))
    end
    if skillInfo and skillInfo:IsSkillDirectionRect() then
        local angleY = math.rad(creature:GetAngleY())
        local pos = creature:GetPosition()
        local distance = skillInfo:GetDistance()
        targetPosition = LuaVector3(distance * math.sin(angleY) + pos[1], pos[2],
            distance * math.cos(angleY) + pos[3])
    end
    local args = nil
    if emitParams.reverse then
        args = SubSkillProjectile.GetArgs(emitParams, hitWorker, forceSingleDamage, targetPosition,
            tempVector3, emitIndex, emitCount, scale)
    else
        args = SubSkillProjectile.GetArgs(emitParams, hitWorker, forceSingleDamage, tempVector3,
            targetPosition, emitIndex, emitCount, scale)
    end
    mylog("CreateWorker_SubSkillProjectile", UnityFrameCount)
    Game.SkillWorkerManager:CreateWorker_SubSkillProjectile(args)
    SubSkillProjectile.ClearArgs(args)
end

function SkillLogic_Base:Cast(creature)
    local assetRole = creature.assetRole
    local skillInfo = self.info
    SkillLogic_Base.CastPlayAction(self, creature)
    local effectPath, lodLevel, priority, effectType, scale = skillInfo:GetCastEffectPath(creature)
    if nil ~= effectPath then
        local effect = assetRole:PlayEffectOn(effectPath, 0, nil, nil, nil, nil, nil, lodLevel,
            priority, effectType)
        self:AddEffect(effect)
        if effect and scale and scale ~= 1 then
            effect:ResetLocalScaleXYZ(scale, scale, scale)
        end
    end
    local sePath = skillInfo:GetCastSEPath(creature)
    if nil == sePath then
        return true
    end
    local value = assetRole
    do
        local se = value:PlaySEOn(sePath, AudioSourceType.SKILL_Cast, nil, creature == Game.MySelf)
        self:AddSE(se)
    end
    return true
end

function SkillLogic_Base:CastPlayAction(creature)
    local skillInfo = self.info
    local actionName = skillInfo:GetCastAction(creature)
    local replaceActionName = skillInfo:GetFashionCastAct(creature)
    if replaceActionName and replaceActionName ~= "" then
        actionName = replaceActionName
    end
    if not creature.assetRole:HasActionRaw(actionName) and creature:GetChantSkillTime() <= 0 then
        actionName = DefaultActionCast
    end
    local playActionParams = Asset_Role.GetPlayActionParams(actionName, nil, 1)
    playActionParams[6] = true
    playActionParams[13] = skillInfo:AllowConcurrent(creature) and 1 or 0
    creature:Logic_PlayAction(playActionParams)
    Asset_Role.ClearPlayActionParams(playActionParams)
end

function SkillLogic_Base:FreeCast(creature)
    return SkillLogic_Base.Cast(self, creature)
end

function SkillLogic_Base:Attack(creature, isAttackSkill, isTriggerSkill, noAttackCallback)
    local logicTransform = creature.logicTransform
    local assetRole = creature.assetRole
    local skillInfo = self.info
    local attackSpeed = 1
    local actionPlayed = false
    local effect, lefteffect, righteffect = nil
    if skillInfo:NoAction(creature) then
        if skillInfo:PlayAttackEffect() then
            effect = SkillLogic_Base.PlayAttackEffect(self, creature, attackSpeed)
        end
    else
        local actionName = SkillLogic_Base.GetAttackAction(self, creature)
        if actionName ~= nil then
            local kickSpeedUp = false
            local phaseData = self.phaseData
            if isTriggerSkill == true
                and creature == Game.Myself
                and KickSkillsMap[skillInfo:GetSkillID() // 1000] then
                kickSpeedUp = Game.Myself.data.KickSkillSpeedUp == true
            end
            local useNewFunc = 7 <= SkillProxy.Instance:GetLearnedSkillLevelBySortID(4781)
            if (not isAttackSkill or skillInfo:NoAttackSpeed()) and not skillInfo:AffectedByAtkSpd() then
                attackSpeed = logicTransform:GetFastForwardSpeed()
            else
                local attackDuration, actualFrameTime, frameDelayCount, targetFPS, totalDelay, denominator
                if isTriggerSkill then
                    if not isTriggerSkill or not kickSpeedUp then
                        attackSpeed = logicTransform:GetFastForwardSpeed()
                    else
                        if useNewFunc then
                            if 3 <= attackSpeed then
                                attackSpeed = creature.data:GetAttackSpeed_Adjusted_Bell()
                            else
                                attackSpeed = creature.data:GetAttackSpeed()
                            end
                        else
                            attackSpeed = creature.data:GetAttackSpeed_Adjusted()
                                * logicTransform:GetFastForwardSpeed()
                        end
                        if useNewFunc then
                            actualFrameTime = Time.smoothDeltaTime
                            if actualFrameTime <= 0 or 0.1 < actualFrameTime then
                                actualFrameTime = 1 / ApplicationInfo.GetTargetFrameRate()
                            end
                            frameDelayCount = 2.38
                            if ApplicationInfo.IsMobile() then
                                targetFPS = ApplicationInfo.GetTargetFrameRate()
                                frameDelayCount = targetFPS <= 30 and 3.5
                                    or targetFPS <= 45 and 3.4
                                    or 3.3
                            end
                            totalDelay = frameDelayCount * actualFrameTime
                            denominator = 1 - attackSpeed * totalDelay
                            if 0.05 < denominator then
                                attackSpeed = attackSpeed / denominator
                            else
                                attackSpeed = attackSpeed * 20
                            end
                        else
                            attackDuration = 1 / attackSpeed
                            attackSpeed = attackSpeed * ((attackDuration + 3.3
                                / ApplicationInfo.GetTargetFrameRate()) / attackDuration)
                        end
                    end
                else
                    if useNewFunc then
                        if 3 <= attackSpeed then
                            attackSpeed = creature.data:GetAttackSpeed_Adjusted_Bell()
                        else
                            attackSpeed = creature.data:GetAttackSpeed()
                        end
                    else
                        attackSpeed = creature.data:GetAttackSpeed_Adjusted()
                            * logicTransform:GetFastForwardSpeed()
                    end
                    if useNewFunc then
                        actualFrameTime = Time.smoothDeltaTime
                        if actualFrameTime <= 0 or 0.1 < actualFrameTime then
                            actualFrameTime = 1 / ApplicationInfo.GetTargetFrameRate()
                        end
                        frameDelayCount = 2.38
                        if ApplicationInfo.IsMobile() then
                            targetFPS = ApplicationInfo.GetTargetFrameRate()
                            frameDelayCount = targetFPS <= 30 and 3.5
                                or targetFPS <= 45 and 3.4
                                or 3.3
                        end
                        totalDelay = frameDelayCount * actualFrameTime
                        denominator = 1 - attackSpeed * totalDelay
                        if 0.05 < denominator then
                            attackSpeed = attackSpeed / denominator
                        else
                            attackSpeed = attackSpeed * 20
                        end
                    else
                        attackDuration = 1 / attackSpeed
                        attackSpeed = attackSpeed * ((attackDuration + 3.3
                            / ApplicationInfo.GetTargetFrameRate()) / attackDuration)
                    end
                end
            end
            local playActionParams = Asset_Role.GetPlayActionParams(actionName, nil, attackSpeed)
            playActionParams[6] = true
            if noAttackCallback then
                playActionParams[7] = nil
            else
                playActionParams[7] = SkillLogic_Base.OnAttackFinished
            end
            playActionParams[8] = self.instanceID
            playActionParams[13] = skillInfo:AllowConcurrent(creature) and 1 or 0
            playActionParams[16] = true
            playActionParams[17] = self:NeedDelayAttack() and 1 or nil
            actionPlayed = creature:Logic_PlayAction(playActionParams)
            Asset_Role.ClearPlayActionParams(playActionParams)
            effect = SkillLogic_Base.PlayAttackEffect(self, creature, attackSpeed)
        end
    end
    if not skillInfo:NoAttackEffectMove(creature) then
        local phaseData = self.phaseData
        local goPos = phaseData:GetGoPos()[1]
        if goPos then
            local dirPoint = LuaVector3.New(goPos[1], goPos[2], goPos[3])
            local dirMoveDistance = LuaVector3.Distance(creature:GetPosition(), dirPoint)
            if 0.01 < dirMoveDistance then
                local direction = goPos[5]
                local dirAngleY = VectorHelper.GetAngleByAxisY(creature:GetPosition(), dirPoint)
                if "forward" == direction then
                    dirAngleY = NumberUtility.Repeat(dirAngleY + 180, 360)
                end
                if skillInfo:GetAtkEffectHideBody() then
                    creature:HideMyself(1)
                end
                logicTransform:ExtraDirMove(dirAngleY, dirMoveDistance, goPos[4] * attackSpeed,
                    function(logicTransform, arg)
                        SkillLogic_Base.CheckExtraDirMove(logicTransform, arg)
                        if effect and skillInfo:ManulDestroy() then
                            effect:Destroy()
                            creature.skill.attackTimeDuration = 0
                        end
                        dirPoint:Destroy()
                        if skillInfo:GetAtkEffectHideBody() then
                            creature:HideMyself(false)
                        end
                    end,
                    nil, dirPoint, skillInfo:IsIgnoreTerrain())
            end
        end
        local specialEffects = skillInfo:GetSpecialAttackEffects(creature)
        if specialEffects then
            for i = 1, #specialEffects do
                local specialEffect = specialEffects[i]
                if 2 == specialEffect.type then
                    if specialEffect.delay then
                        TimeTickManager.Me():CreateOnceDelayTick(specialEffect.delay,
                            function(owner, deltaTime)
                                CameraAdditiveEffectManager.Me():StartShake(specialEffect.range,
                                    specialEffect.time, specialEffect.curve)
                            end,
                            self, 1)
                    else
                        CameraAdditiveEffectManager.Me():StartShake(specialEffect.range,
                            specialEffect.time, specialEffect.curve)
                    end
                end
            end
        end
    end
    if actionPlayed then
        self.fireCount = skillInfo:GetFireCount(creature)
    else
        self.fireCount = 1
    end
    return true, actionPlayed, attackSpeed
end

function SkillLogic_Base:PlayAttackEffect(creature, attackSpeed)
    local skillInfo = self.info
    local assetRole = creature.assetRole
    local attackSpeed2 = attackSpeed or 1
    local attackEP = skillInfo:GetAttackEP(creature)
    local fireEPWeapon = skillInfo:GetFireEPWeapon()
    local effectPath, lodLevel, priority, effectType, scale = skillInfo:GetAttackEffectPath(creature)
    local effect, lefteffect, righteffect = nil
    if nil ~= effectPath then
        if fireEPWeapon then
            lefteffect, righteffect = assetRole:FireEffectOnWeaponEP(effectPath, fireEPWeapon, nil,
                lodLevel, priority, effectType)
            if lefteffect then
                lefteffect:ResetLocalEulerAnglesXYZ(0, creature:GetAngleY(), 0)
                lefteffect:SetPlaybackSpeed(attackSpeed2)
                if scale and scale ~= 1 then
                    lefteffect:ResetLocalScaleXYZ(scale, scale, scale)
                end
            end
            if righteffect then
                righteffect:ResetLocalEulerAnglesXYZ(0, creature:GetAngleY(), 0)
                righteffect:SetPlaybackSpeed(attackSpeed2)
                if scale and scale ~= 1 then
                    righteffect:ResetLocalScaleXYZ(scale, scale, scale)
                end
            end
        else
            if skillInfo:AttackEffectOnRole(creature) then
                effect = assetRole:PlayEffectOneShotOn(effectPath, attackEP, nil, nil, nil, nil, nil,
                    lodLevel, priority, effectType, self:NeedDelayAttack() and 2 or nil)
                if skillInfo:ManulDestroy() and effect then
                    creature:SetWeakData("AttackEffectOnRole", effect)
                end
            else
                effect = assetRole:PlayEffectOneShotAt(effectPath, attackEP, nil, nil, nil, nil, nil,
                    lodLevel, priority, effectType, self:NeedDelayAttack() and 2 or nil)
                if effect ~= nil then
                    effect:ResetLocalEulerAnglesXYZ(0, creature:GetAngleY(), 0)
                end
            end
            if effect ~= nil then
                effect:SetPlaybackSpeed(attackSpeed2)
                if scale and scale ~= 1 then
                    effect:ResetLocalScaleXYZ(scale, scale, scale)
                end
            end
        end
    end
    local attack_uieffectpath = skillInfo:GetAttackUIEffectPath()
    if attack_uieffectpath then
        local data = {}
        data.effect = ResourcePathHelper.UIEffect(attack_uieffectpath)
        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
            { view = PanelConfig.FullScreenEffectView, viewdata = data })
    end
    local sePath = skillInfo:GetAttackSEPath(creature)
    if nil == sePath then
        return effect, lefteffect, righteffect
    end
    assetRole:PlaySEOneShotOn(sePath, AudioSourceType.SKILL_Attack, creature == Game.MySelf)
    return effect, lefteffect, righteffect
end

function SkillLogic_Base:GetAttackAction(creature)
    local action = nil
    local skillInfo = self.info
    local preAttackParams = skillInfo:GetPreAttackParams(creature)
    if preAttackParams == nil then
        if not skillInfo:NoAction(creature) then
            local hasOriginAction = true
            local actionName = skillInfo:GetAttackAction(creature)
            local replaceActionName = skillInfo:GetFashionAttackAct(creature)
            if replaceActionName and replaceActionName ~= "" then
                actionName = replaceActionName
            end
            local dynamicAction = nil
            local assetRole = creature.assetRole
            for i = 1, #DefaultDynamicActionAttack do
                dynamicAction = DefaultDynamicActionAttack[i]
                if string.find(actionName, dynamicAction) and not assetRole:HasActionRaw(actionName) then
                    actionName = dynamicAction
                    break
                end
            end
            if not assetRole:HasAction(actionName)
                and not assetRole:HasActionIgnoreMount(actionName)
                and not assetRole:HasActionRaw(actionName) then
                actionName = DefaultActionAttack
                hasOriginAction = false
            end
            if hasOriginAction or assetRole:HasActionRaw(actionName) then
                action = actionName
            end
        end
    else
        local attackWorkerClass = SkillBase.AttackWorker[preAttackParams.type]
        action = attackWorkerClass.GetAttackAction(preAttackParams, self, creature)
    end
    return action
end

function SkillLogic_Base.CheckExtraDirMove(logicTransform, arg)
    if logicTransform ~= nil then
        ServiceSkillProxy.Instance:CallSyncDestPosSkillCmd(arg, logicTransform.currentPosition)
    end
end

function SkillLogic_Base:CreateHitTargetWorker(creature, phaseData, assetRole, skillInfo,
    targetIndex)
    local hitWorker = SkillHitWorker.Create()
    local value = hitWorker
    local Init = value.Init
    local value2 = skillInfo
    local position = creature:GetPosition()
    Init(value, value2, position, creature.data and creature.data.id or 0, assetRole:GetWeaponID())
    hitWorker:SetForceEffectPath(skillInfo:GetMainHitEffectPath(creature))
    hitWorker:SetHitedTargetGoPos(phaseData:GetHitedTargetPos())
    hitWorker:SetEmitTarget(phaseData:GetEmitTarget())
    hitWorker:SetServerDamageOnly(phaseData:ShouldBlockClientDamage(creature.data
        and creature.data.id))
    local targetGUID, damageType, damage, shareDamageInfos, damageCount, doubleDamage = phaseData:GetTarget(targetIndex)
    hitWorker:AddTarget(targetGUID, damageType, damage, shareDamageInfos,
        self:GetComboDamageLabel(targetIndex), damageCount, doubleDamage)
    return hitWorker
end

function SkillLogic_Base:CreateHitMultiTargetWorker(creature, phaseData, assetRole, skillInfo,
    hideDamage)
    local hitWorker = SkillHitWorker.Create()
    local value = hitWorker
    local Init = value.Init
    local value2 = skillInfo
    local position = creature:GetPosition()
    Init(value, value2, position, creature.data and creature.data.id or 0, assetRole:GetWeaponID())
    hitWorker:SetForceEffectPath(skillInfo:GetMainHitEffectPath(creature))
    hitWorker:SetHitedTargetGoPos(phaseData:GetHitedTargetPos())
    hitWorker:SetEmitTarget(phaseData:GetEmitTarget())
    hitWorker:SetServerDamageOnly(phaseData:ShouldBlockClientDamage(creature.data
        and creature.data.id))
    local targetCount = phaseData:GetTargetCount()
    if not (0 < targetCount) then
        return hitWorker
    end
    for i = 1, targetCount do
        local targetGUID, damageType, damage, shareDamageInfos, damageCount, doubleDamage = phaseData:GetTarget(i)
        if hideDamage then
            damageCount = 0
        end
        hitWorker:AddTarget(targetGUID, damageType, damage, shareDamageInfos,
            self:GetComboDamageLabel(i), damageCount, doubleDamage)
    end
    return hitWorker
end

local function DoEmit(self, creature, targetCreature, damageType, damage, fireEP, emitParams,
    hitWorker, fireEPWeapon, skillInfo, scale)
    if emitParams.single_fire then
        SkillLogic_Base.EmitFire(creature, targetCreature, nil, fireEP, emitParams, hitWorker, false,
            1, 1, fireEPWeapon, skillInfo, scale)
    else
        local skillInfo2 = hitWorker:GetSkillInfo()
        local emitCount = skillInfo2:GetDamageCount(creature, targetCreature, damageType, damage)
        if 1 < emitCount then
            local targetCount = hitWorker:GetTargetCount()
            for i = 1, targetCount do
                hitWorker:SetTargetComboDamageLabel(i, self:CreateComboDamageLabel(i))
            end
            local comboEmitArgs = SkillComboEmitWorker.GetArgs()
            comboEmitArgs[1] = creature.data.id
            comboEmitArgs[2] = fireEP
            comboEmitArgs[3] = targetCreature
            comboEmitArgs[4] = emitParams
            comboEmitArgs[5] = hitWorker
            comboEmitArgs[6] = emitCount
            Game.SkillWorkerManager:CreateWorker_ComboEmit(comboEmitArgs)
            SkillComboEmitWorker.ClearArgs(comboEmitArgs)
        else
            SkillLogic_Base.EmitFire(creature, targetCreature, nil, fireEP, emitParams, hitWorker,
                true, 1, 1, fireEPWeapon, skillInfo2)
        end
    end
end

local function Emit(self, creature, phaseData, assetRole, skillInfo, fireEP, emitParams)
    local targetCount = phaseData:GetTargetCount()
    if targetCount <= 0 then
        return
    end
    local targetGUID, damageType, damage = phaseData:GetTarget(1)
    local targetCreature = FindCreature(targetGUID)
    if nil == targetCreature then
        return
    end
    local fireEPWeapon = skillInfo:GetFireEPWeapon()
    local scale = nil
    if emitParams.multi_target then
        for i = 1, targetCount do
            targetGUID, damageType, damage = phaseData:GetTarget(i)
            targetCreature = FindCreature(targetGUID)
            if skillInfo:CheckEmitTarget() and not phaseData:IsEmitTarget(targetGUID) then
                scale = 0
            end
            if targetCreature ~= nil then
                local hitWorker = SkillLogic_Base.CreateHitTargetWorker(self, creature, phaseData,
                    assetRole, skillInfo, i)
                hitWorker:AddRef()
                DoEmit(self, creature, targetCreature, damageType, damage, fireEP, emitParams,
                    hitWorker, fireEPWeapon, skillInfo, scale)
                hitWorker:SubRef()
            end
        end
    else
        local hitWorker = SkillLogic_Base.CreateHitMultiTargetWorker(self, creature, phaseData,
            assetRole, skillInfo)
        hitWorker:AddRef()
        DoEmit(self, creature, targetCreature, damageType, damage, fireEP, emitParams, hitWorker,
            fireEPWeapon, skillInfo, scale)
        hitWorker:SubRef()
    end
end

function SkillLogic_Base:Fire(creature)
    local phaseData = self.phaseData
    local skillInfo = self.info
    if skillInfo:NeedPassiveFire() then
        return
    end
    local targetCount = phaseData:GetTargetCount()
    if 0 < targetCount then
        local assetRole = creature.assetRole
        local fireIndex = self.fireIndex
        local fireCount = self.fireCount
        local fireEP = skillInfo:GetFireEP(creature)
        local fireEPWeapon = skillInfo:GetFireEPWeapon()
        local effectPath, lodLevel, priority, effectType = skillInfo:GetFireEffectPath(creature)
        if nil ~= effectPath then
            local effect = nil
            if fireEPWeapon then
                local isfollow = skillInfo:GetFollowWeaponEp()
                local lefteffect, righteffect = assetRole:FireEffectOnWeaponEP(effectPath,
                    fireEPWeapon, isfollow, lodLevel, priority, effectType)
                if lefteffect then
                    lefteffect:ResetLocalEulerAnglesXYZ(0, creature:GetAngleY(), 0)
                end
                if righteffect then
                    righteffect:ResetLocalEulerAnglesXYZ(0, creature:GetAngleY(), 0)
                end
            else
                effect = assetRole:PlayEffectOneShotAt(effectPath, fireEP, nil, nil, nil, nil, nil,
                    lodLevel, priority, effectType)
                if effect ~= nil then
                    effect:ResetLocalEulerAnglesXYZ(0, creature:GetAngleY(), 0)
                end
            end
        end
        local sePath = skillInfo:GetFireSEPath(creature)
        if nil ~= sePath then
            assetRole:PlaySEOneShotOn(sePath, AudioSourceType.SKILL_Fire, creature == Game.MySelf)
        end
        local emitParams = skillInfo:GetEmitParams(creature)
        if nil == emitParams then
            local hideDamage = skillInfo:GetHideDamage() or skillInfo:OnlyMainTarget()
            if hideDamage
                and phaseData:IsFromServer()
                and SkillPhase.Attack == phaseData:GetSkillPhase() then
                hideDamage = false
            end
            if not hideDamage then
                local hitWorker = SkillLogic_Base.CreateHitMultiTargetWorker(self, creature,
                    phaseData, assetRole, skillInfo, hideDamage)
                hitWorker:Work(fireIndex, fireCount)
                hitWorker:Destroy()
            end
        else
            Emit(self, creature, phaseData, assetRole, skillInfo, fireEP, emitParams)
        end
    end
    local specialEffects = skillInfo:GetSpecialFireEffects(creature)
    if specialEffects == nil then
        return
    end
    for i = 1, #specialEffects do
        local specialEffect = specialEffects[i]
        if specialEffect.type == 1 then
            if specialEffect.myself == nil or creature == Game.Myself then
                CameraAdditiveEffectManager.Me():StartShake(specialEffect.range, specialEffect.time,
                    specialEffect.curve)
            end
        elseif specialEffect.type == 2 and 0 < targetCount then
            local mainTargetGUID = phaseData:GetTarget(1)
            if creature == Game.Myself or mainTargetGUID == Game.Myself.data.id then
                CameraAdditiveEffectManager.Me():StartShake(specialEffect.range, specialEffect.time,
                    specialEffect.curve)
            end
        end
    end
end

function SkillLogic_Base.PassiveFire(creature, phaseData, skillInfo, noTarget)
    if not creature or not phaseData or not skillInfo then
        return
    end
    local skillID = phaseData:GetSkillID()
    local targetCount = phaseData:GetTargetCount()
    if 0 < targetCount or noTarget then
        local assetRole = creature.assetRole
        local fireIndex = 1
        local fireCount = skillInfo:GetFireCount(creature)
        local fireEP = skillInfo:GetFireEP(creature)
        local fireEPWeapon = skillInfo:GetFireEPWeapon()
        local effectPath, lodLevel, priority, effectType = nil
        if skillInfo:FireAttackEffect() then
            effectPath, lodLevel, priority, effectType, scale = skillInfo:GetAttackEffectPath(creature)
        elseif skillInfo:GetTargetType(creature) == SkillTargetType.Point then
            effectPath, lodLevel, priority, effectType, scale = skillInfo:GetFirePointEffectPath(creature)
        else
            effectPath, lodLevel, priority, effectType = skillInfo:GetFireEffectPath(creature)
        end
        if skillInfo:GetTargetType(creature) == SkillTargetType.Point then
            local effectPath2, lodLevel2, priority2, effectType2, scale2 = skillInfo:GetFirePointEffectPath(creature)
            if nil == effectPath2 then
                return
            end
            do
                local p = phaseData:GetPosition()
                local effect = Asset_Effect.PlayOneShotAt(effectPath2, p, nil, nil, nil, lodLevel2,
                    priority2, effectType2)
                effect:ResetLocalEulerAnglesXYZ(0, phaseData:GetAngleY(), 0)
                if scale2 and scale2 ~= 1 then
                    effect:ResetLocalScaleXYZ(scale2, scale2, scale2)
                end
            end
            return
        end
        if nil ~= effectPath then
            local effect = nil
            if fireEPWeapon then
                local lefteffect, righteffect = assetRole:FireEffectOnWeaponEP(effectPath,
                    fireEPWeapon, nil, lodLevel, priority, effectType)
                if lefteffect then
                    lefteffect:ResetLocalEulerAnglesXYZ(0, creature:GetAngleY(), 0)
                end
                if righteffect then
                    righteffect:ResetLocalEulerAnglesXYZ(0, creature:GetAngleY(), 0)
                end
            else
                effect = assetRole:PlayEffectOneShotAt(effectPath, fireEP, nil, nil, nil, nil, nil,
                    lodLevel, priority, effectType)
                if effect ~= nil then
                    effect:ResetLocalEulerAnglesXYZ(0, creature:GetAngleY(), 0)
                end
            end
        end
        local sePath = skillInfo:GetFireSEPath(creature)
        if nil ~= sePath then
            assetRole:PlaySEOneShotOn(sePath, AudioSourceType.SKILL_Fire, creature == Game.MySelf)
        end
        local emitParams = skillInfo:GetEmitParams(creature)
        if nil == emitParams then
            local hitWorker = SkillLogic_Base.CreateHitMultiTargetWorker(creature.skill, creature,
                phaseData, assetRole, skillInfo)
            hitWorker:Work(fireIndex, fireCount)
            hitWorker:Destroy()
        else
            Emit(creature.skill, creature, phaseData, assetRole, skillInfo, fireEP, emitParams)
            creature.skill:_DestroyComboDamageLabels(creature)
        end
    end
    local specialEffects = skillInfo:GetSpecialFireEffects(creature)
    if specialEffects == nil then
        return
    end
    for i = 1, #specialEffects do
        local specialEffect = specialEffects[i]
        if specialEffect.type == 1 then
            if specialEffect.myself == nil or creature == Game.Myself then
                CameraAdditiveEffectManager.Me():StartShake(specialEffect.range, specialEffect.time,
                    specialEffect.curve)
            end
        elseif specialEffect.type == 2 and 0 < targetCount then
            local mainTargetGUID = phaseData:GetTarget(1)
            if creature == Game.Myself or mainTargetGUID == Game.Myself.data.id then
                CameraAdditiveEffectManager.Me():StartShake(specialEffect.range, specialEffect.time,
                    specialEffect.curve)
            end
        end
    end
end

function SkillLogic_Base:Update_Cast(time, deltaTime, creature)
    return true
end

function SkillLogic_Base:Update_Attack(time, deltaTime, creature)
    return true
end

function SkillLogic_Base.OnAttackFinished(creatureGUID, skillInstanceID)
    local creature = FindCreature(creatureGUID)
    if nil == creature then
        return
    end
    if creature.skill.instanceID == skillInstanceID then
        creature.skill:End(creature)
        return
    else
        return
    end
end

function SkillLogic_Base:Client_PreUpdate_Cast(time, deltaTime, creature)
    return true
end

function SkillLogic_Base:Client_PreUpdate_FreeCast(time, deltaTime, creature)
    return true
end

function SkillLogic_Base:Client_PreUpdate_Attack(time, deltaTime, creature)
    return true
end

function SkillLogic_Base:Client_DeterminTargets(creature)
    self.phaseData:ClearTargets()
    if self.info:NoSelect(creature) then
        return
    end
    local maxCount = self.info:GetTargetsMaxCount(creature)
    if maxCount <= 0 then
        return
    end
    local skillInfo = self.info
    if skillInfo:TargetIncludeSelf(creature) then
        ArrayPushBack(tempCreatureArray, creature)
    end
    local sortFunc = nil
    local teamRange = 0
    if skillInfo:CheckTeamPriority() then
        teamRange = skillInfo:GetTargetRange(creature)
        sortFunc = SkillLogic_Base.SortComparator_TeamFirstDistance
    else
        teamRange = skillInfo:TargetIncludeTeamRange(creature)
    end
    skillInfo.LogicClass.Client_DoDeterminTargets(self, creature, tempCreatureArray, maxCount,
        sortFunc)
    if skillInfo:IsRandomSelect() then
        SkillLogic_Base.ShuffleTargets(tempCreatureArray, #tempCreatureArray)
    end
    if 0 < teamRange then
        local _TeamProxy = TeamProxy.Instance
        if nil ~= _TeamProxy.myTeam then
            local args = CreateArray()
            ArrayPushBack(args, skillInfo)
            ArrayPushBack(args, creature)
            _TeamProxy:GetMemberCreatureArrayInRange(teamRange, tempCreatureArray, CheckTarget, args)
            DestroyArray(args)
        end
        local boki = BokiProxy.Instance:GetSceneBoki()
        if boki ~= nil
            and skillInfo:CheckTarget(creature, boki)
            and VectorUtility.DistanceXZ_Square(boki:GetPosition(), Game.Myself:GetPosition())
                < teamRange * teamRange then
            TableUtility.ArrayPushBack(tempCreatureArray, boki)
        end
    end
    local targetCount = #tempCreatureArray
    if not (0 < targetCount) then
        return
    end
    ArrayUnique(tempCreatureArray)
    targetCount = #tempCreatureArray
    if maxCount < targetCount then
        targetCount = maxCount
    end
    do
        local removedCount = 0
        for i = targetCount, 1, -1 do
            local targetCreature = tempCreatureArray[i]
            local targetData = targetCreature.data
            local isForceMoveNpcTarget = skillInfo:IsForceMoveNpcTarget(targetCreature)
            local noPicked = targetData:NoPicked()
            local noAttacked = targetData:NoAttacked()
            local noAttackedByTarget = targetCreature:NoAttackedByTarget(Game.Myself)
            local canNotBeSkillTargetByEnemy = targetData:CanNotBeSkillTargetByEnemy()
                and targetData:GetCamp() == _RoleDefines_Camp.ENEMY
            if isForceMoveNpcTarget then
                if not isForceMoveNpcTarget and canNotBeSkillTargetByEnemy
                    or skillInfo:TargetExcludeSelf(creature) and targetCreature == creature then
                    table.remove(tempCreatureArray, i)
                    removedCount = removedCount + 1
                end
            elseif noPicked
                or noAttacked
                or noAttackedByTarget
                or not isForceMoveNpcTarget and canNotBeSkillTargetByEnemy
                or skillInfo:TargetExcludeSelf(creature) and targetCreature == creature then
                table.remove(tempCreatureArray, i)
                removedCount = removedCount + 1
            end
        end
        targetCount = targetCount - removedCount
        if not (0 < targetCount) then
            ArrayClear(tempCreatureArray)
            return
        end
        local priorityNpcIDs = skillInfo:GetPriorityNpcIDs()
        if priorityNpcIDs ~= nil then
            for i = 1, #priorityNpcIDs do
                tempTable[ priorityNpcIDs[i] ] = 1
            end
            table.sort(tempCreatureArray, SortComparator_PriorityNpc)
            TableClear(tempTable)
        end
        local skillID = skillInfo:GetSkillID()
        local phaseData = self.phaseData
        local onlyMainTarget = skillInfo:OnlyMainTarget()
        if onlyMainTarget then
            local targetCreature = tempCreatureArray[1]
            phaseData:AddTarget(targetCreature.data.id, 0, 0, nil, 0)
        else
            for i = 1, targetCount do
                local targetCreature = tempCreatureArray[i]
                local damageType, damage, shareDamageInfos = SkillLogic_Base.CalcDamage(skillID,
                    creature, targetCreature, i, targetCount)
                local damageCount = skillInfo:GetDamageCount(creature, targetCreature, damageType,
                    damage)
                phaseData:AddTarget(targetCreature.data.id, damageType, damage, shareDamageInfos,
                    damageCount)
            end
        end
        ArrayClear(tempCreatureArray)
    end
end

function SkillLogic_Base:Client_DoDeterminTargets(creature, creatureArray, maxCount, sortFunc)
    return 0
end

function SkillLogic_Base.ShuffleTargets(creatureArray, maxCount)
    math.randomseed(((tostring(os.time()))):reverse():sub(1, 7))
    for i, v in pairs(creatureArray) do
        local r = math.random(maxCount)
        local temp = creatureArray[i]
        creatureArray[i] = creatureArray[r]
        creatureArray[r] = temp
    end
end

local tempCurrentPos = LuaVector3.Zero()
local tempCurrentPos1 = LuaVector3.Zero()
local tempTargetPos = LuaVector3.Zero()
local tempSampleTargetPos = LuaVector3.Zero()
local tempCornerPos = LuaVector3.Zero()
local tempCornerPos2 = LuaVector3.Zero()
local tempCornerDir = LuaVector3.Zero()
local tempDir = LuaVector3.Zero()

function SkillLogic_Base:CalSpeicalAttackMove(creature)
    local phaseData = self.phaseData
    phaseData:ClearGoPos()
    local skillInfo = self.info
    if skillInfo:NoAttackEffectMove(creature) then
        return
    end
    local specialEffects = skillInfo:GetSpecialAttackEffects(creature)
    local searchSignAssassinate = skillInfo:SearchSignAssassinate(creature)
    if not specialEffects then
        return
    end
    local creaturePos = creature:GetPosition()
    for i = 1, #specialEffects do
        local specialEffect = specialEffects[i]
        local launchRange = skillInfo:GetLaunchRange(creature)
        if 1 == specialEffect.type then
            local dirMoveAngleY = nil
            local dirMoveDistance = 0
            if specialEffect.keepDistance == nil then
                if specialEffect.pointSprint then
                    local pos = nil
                    if skillInfo:GetTargetType(creature) == SkillTargetType.Point then
                        pos = phaseData:GetPosition()
                    end
                    if pos then
                        local distance = VectorUtility.DistanceXZ(creaturePos, pos)
                        dirMoveDistance = launchRange < distance and launchRange or distance
                        dirMoveAngleY = phaseData:GetAngleY()
                    end
                elseif specialEffect.target_behind == nil then
                    local dynamic = skillInfo:GetSkillType(creature) == SkillType.DirectSpurt
                        and 0 < phaseData:GetTargetCount()
                    local sprint = specialEffect.pointSprint and specialEffect.pointSprint == 1
                    if searchSignAssassinate then
                        local pos = nil
                        if 0 < phaseData:GetTargetCount() then
                            local targetID = phaseData:GetTarget(1)
                            if targetID ~= nil then
                                redlog("targetID", targetID)
                                local target = SceneCreatureProxy.FindCreature(targetID)
                                if target ~= nil then
                                    pos = target:GetPosition()
                                end
                            end
                        end
                        if pos == nil then
                            dirMoveDistance = specialEffect.distance
                        else
                            local distance = VectorUtility.DistanceXZ(creaturePos, pos)
                            redlog("distance", distance)
                            dirMoveDistance = distance + 0.5
                        end
                    else
                        local launchRange2
                        if dynamic then
                            local DistanceXZ = VectorUtility.DistanceXZ(creaturePos,
                                phaseData:GetPosition())
                            if DistanceXZ then
                                dirMoveDistance = DistanceXZ
                            elseif sprint then
                                launchRange2 = skillInfo:GetLaunchRange(creature)
                                dirMoveDistance = launchRange2 or specialEffect.distance
                            else
                                dirMoveDistance = specialEffect.distance
                            end
                        elseif sprint then
                            launchRange2 = skillInfo:GetLaunchRange(creature)
                            dirMoveDistance = launchRange2 or specialEffect.distance
                        else
                            dirMoveDistance = specialEffect.distance
                        end
                    end
                else
                    local pos = nil
                    if 0 < phaseData:GetTargetCount() then
                        local target = phaseData:GetTarget(1)
                        if target ~= nil and target ~= nil then
                            pos = phaseData:GetPosition()
                        end
                    end
                    if pos ~= nil then
                        local distance = VectorUtility.DistanceXZ(creaturePos, pos)
                        dirMoveDistance = distance + specialEffect.target_behind
                    end
                end
            else
                local pos = nil
                if skillInfo:GetTargetType(creature) == SkillTargetType.Point then
                    pos = phaseData:GetPosition()
                elseif 0 < phaseData:GetTargetCount() then
                    local target = phaseData:GetTarget(1)
                    if target ~= nil and target ~= nil then
                        pos = phaseData:GetPosition()
                    end
                end
                if pos ~= nil then
                    local distance = VectorUtility.DistanceXZ(creaturePos, pos)
                    local delta = skillInfo:GetLaunchRange_Delta(creature) or 0
                    local keepDistance = specialEffect.isKeepDistanceByGain == 1
                        and delta + specialEffect.keepDistance
                        or specialEffect.keepDistance
                    if keepDistance < distance then
                        dirMoveDistance = distance - keepDistance
                    end
                end
            end
            local skillAngleY = phaseData:GetAngleY()
            if nil == skillAngleY then
                skillAngleY = creature.logicTransform.currentAngleY
            end
            if "back" == specialEffect.direction then
                dirMoveAngleY = NumberUtility.Repeat(skillAngleY + 180, 360)
            elseif "forward" == specialEffect.direction then
                if skillInfo:UseJoystickDir() then
                    local dir = Game.JoyStickDir
                    if not VectorUtility.AlmostEqual_3_XZ(creaturePos, dir) then
                        local targetAngleY = VectorHelper.GetAngleByAxisY(creaturePos, dir)
                    end
                    dirMoveAngleY = skillAngleY
                else
                    dirMoveAngleY = skillAngleY
                end
            end
            if 0 < dirMoveDistance then
                local currentPosition = creaturePos
                LuaVector3.Better_Set(tempCurrentPos, currentPosition[1], currentPosition[2],
                    currentPosition[3])
                NavMeshUtility.SelfSample(tempCurrentPos, 0.1)
                LuaVector3.Better_Set(dirVector3, 0, 0, 1)
                VectorUtility.SelfAngleYToVector3(dirVector3, dirMoveAngleY)
                LuaVector3.Better_Set(tempTargetPos,
                    tempCurrentPos[1] + dirVector3[1] * dirMoveDistance,
                    tempCurrentPos[2] + dirVector3[2] * dirMoveDistance,
                    tempCurrentPos[3] + dirVector3[3] * dirMoveDistance)
                if self:IsClientSkill() and not specialEffect.ignoreTerrain then
                    LuaVector3.Better_Sub(tempTargetPos, tempCurrentPos, tempDir)
                    LuaVector3.Normalized(tempDir)
                    LuaVector3.SelfMoveTowards(tempCurrentPos, tempTargetPos, -0.1)
                    local ret = NavMeshUtility.Better_RaycastDirection(tempCurrentPos,
                        tempCurrentPos1, tempDir, dirMoveDistance + 0.1)
                    if ret then
                        NavMeshUtility.Better_Sample(tempTargetPos, tempSampleTargetPos, 1)
                        local canFlash = true
                        mNavMeshPathAgent:Clear()
                        local ret2 = mNavMeshPathAgent:Calc(tempCurrentPos1, tempSampleTargetPos)
                        if ret2 then
                            for i2 = 1, 10 do
                                local retC, x, y, z = mNavMeshPathAgent:GetCorner(i2)
                                if not retC then
                                    break
                                end
                                tempCornerPos:Set(x, y, z)
                                LuaVector3.Better_Sub(tempCornerPos, tempCurrentPos1, tempCornerDir)
                                tempCornerDir[2] = 0
                                if 30 < LuaVector3.Angle(dirVector3, tempCornerDir) then
                                    canFlash = false
                                    break
                                end
                            end
                        end
                        if specialEffect.direction
                            and not NavMeshUtils.CanArrived(currentPosition, tempSampleTargetPos, 1,
                                false) then
                            return
                        end
                        if canFlash then
                            tempTargetPos:Set(tempSampleTargetPos[1], tempSampleTargetPos[2],
                                tempSampleTargetPos[3])
                        else
                            tempTargetPos:Set(tempCurrentPos1[1], tempCurrentPos1[2],
                                tempCurrentPos1[3])
                        end
                    end
                end
                phaseData:AddGoPos(tempTargetPos[1], tempTargetPos[2], tempTargetPos[3],
                    specialEffect.speed, specialEffect.direction)
            end
        end
    end
end

function SkillLogic_Base:CalSpeicalHitedMove(creature)
    local phaseData = self.phaseData
    phaseData:ClearHitedTarget_GoPos()
    local skillInfo = self.info
    local specialEffects = skillInfo:GetSpecialHitEffects(creature)
    if nil == specialEffects or #specialEffects <= 0 then
        return
    end
    if skillInfo:NoRepelMajor(creature) then
        return
    end
    local targetCount = phaseData:GetTargetCount()
    if targetCount == 0 then
        return
    end
    local pvpMap = Game.MapManager:IsPVPMode()
    local isGVG = Game.MapManager:IsPVPMode_GVGDetailed()
    local creaturePosition = creature:GetPosition()
    local guid, damageType, damage, shareDamageInfos, damageCount, skipHitEffect, targetCreature = nil
    for i = 1, targetCount do
        local target2, target3, target4, target5, target6 = phaseData:GetTarget(i)
        damage = target4
        damageType = target3
        guid = target2
        targetCreature = FindCreature(guid)
        skipHitEffect = false
        if i ~= 1 and skillInfo:OnlyRepelMajor() then
            skipHitEffect = true
        end
        if targetCreature
            and not SkillLogic_Base.CanHitMoveTargetBySkillID(phaseData:GetSkillID(), targetCreature) then
            skipHitEffect = true
        end
        for j = 1, #specialEffects do
            local specialEffect = specialEffects[j]
            if specialEffect.hit_to_npc_id then

            end
            if 1 == specialEffect.type and not skipHitEffect then
                if not skillInfo:NoHitEffectMove(targetCreature, damageType, damage)
                    or skillInfo:IgnoreNoHit() then
                    if not pvpMap or 1 ~= specialEffect.no_pvp then
                        if not isGVG or "back" ~= specialEffect.direction then
                            local targetCreaturePosition = targetCreature:GetPosition()
                            local dirMoveAngleY, dirMoveDistance, specialEffectDistance = nil
                            if type(specialEffect.distance) == "table" then
                                local distanceParams = specialEffect.distance
                                specialEffectDistance = CommonFun.calcBuffValue(creature.data,
                                    targetCreature.data, distanceParams.type, distanceParams.a,
                                    distanceParams.b, distanceParams.c, distanceParams.d, level, 0)
                            else
                                specialEffectDistance = specialEffect.distance
                            end
                            local lockTargetPos = nil
                            if "back" == specialEffect.direction then
                                dirMoveAngleY = VectorHelper.GetAngleByAxisY(creaturePosition,
                                    targetCreaturePosition)
                                dirMoveDistance = specialEffectDistance
                            elseif "forward" == specialEffect.direction then
                                dirMoveAngleY = VectorHelper.GetAngleByAxisY(targetCreaturePosition,
                                    creaturePosition)
                                dirMoveDistance = math.min(specialEffectDistance,
                                    VectorUtility.DistanceXZ(creaturePosition,
                                        targetCreaturePosition))
                            elseif "back_locktarget" == specialEffect.direction then
                                local lockTarget = Game.Myself:GetLockTarget()
                                if not lockTarget or lockTarget == targetCreature then
                                    dirMoveAngleY, dirMoveDistance = nil
                                else
                                    lockTargetPos = lockTarget:GetPosition()
                                    dirMoveAngleY = VectorHelper.GetAngleByAxisY(targetCreaturePosition,
                                        lockTarget:GetPosition())
                                    dirMoveDistance = specialEffectDistance
                                end
                            elseif "forward_locktarget" == specialEffect.direction then
                                local lockTarget = Game.Myself:GetLockTarget()
                                if not lockTarget or lockTarget == targetCreature then
                                    dirMoveAngleY, dirMoveDistance = nil
                                else
                                    lockTargetPos = lockTarget:GetPosition()
                                    dirMoveAngleY = VectorHelper.GetAngleByAxisY(targetCreaturePosition,
                                        lockTarget:GetPosition())
                                    dirMoveDistance = math.min(specialEffectDistance,
                                        VectorUtility.DistanceXZ(lockTarget:GetPosition(),
                                            targetCreaturePosition))
                                end
                            end
                            if dirMoveDistance then
                                local keepDistance = specialEffect.keepDistance
                                if not keepDistance and specialEffect.randomDistance then
                                    keepDistance = math.random() * specialEffect.randomDistance
                                end
                                if keepDistance ~= nil then
                                    if lockTargetPos then
                                        local distance = VectorUtility.DistanceXZ(targetCreature:GetPosition(),
                                            lockTargetPos)
                                        if keepDistance < distance then
                                            dirMoveDistance = math.max(0, distance - keepDistance)
                                        end
                                    else
                                        local pos = nil
                                        if skillInfo:GetTargetType(creature)
                                            == SkillTargetType.Point then
                                            pos = phaseData:GetPosition()
                                        elseif 0 < phaseData:GetTargetCount() then
                                            local target = phaseData:GetTarget(1)
                                            if target ~= nil and target ~= nil then
                                                pos = phaseData:GetPosition()
                                            end
                                        end
                                        if pos ~= nil then
                                            local distance = VectorUtility.DistanceXZ(creature:GetPosition(),
                                                pos)
                                            if keepDistance < distance then
                                                dirMoveDistance = distance - keepDistance
                                            end
                                        end
                                    end
                                end
                            end
                            if dirMoveDistance and dirMoveAngleY then
                                LuaVector3.Better_Set(dirVector3, 0, 0, 1)
                                VectorUtility.SelfAngleYToVector3(dirVector3, dirMoveAngleY)
                                local currentPosition = targetCreaturePosition
                                local x = currentPosition[1] + dirVector3[1] * dirMoveDistance
                                local y = currentPosition[2] + dirVector3[2] * dirMoveDistance
                                local z = currentPosition[3] + dirVector3[3] * dirMoveDistance
                                LuaVector3.Better_Set(tempVector3, x, y, z)
                                NavMeshUtility.SelfSample(tempVector3, 0.1)
                                local ret, x2, y2, z2 = NavMeshUtils.RaycastDirection(currentPosition,
                                    dirVector3, dirMoveDistance)
                                if ret then
                                    LuaVector3.Better_Set(tempVector3, x2, y2, z2)
                                    NavMeshUtility.SelfSample(tempVector3, 0.1)
                                end
                                if needlog then
                                    redlog("添加locktarget Pos：", tempVector3[1], tempVector3[2],
                                        tempVector3[3], specialEffect.speed, specialEffect.direction,
                                        guid)
                                end
                                phaseData:AddHitedTargetPos(tempVector3[1], tempVector3[2],
                                    tempVector3[3], specialEffect.speed, specialEffect.direction,
                                    guid)
                            end
                        end
                    end
                end
            end
        end
    end
end

function SkillLogic_Base:CheckCombo(creature)
    local skillInfo = self.info
    local resetID = skillInfo:GetResetComboID()
    if not resetID then
        return
    end
    do
        local skill = SkillProxy.Instance:GetLearnedSkillBySortID(resetID)
        if skill then
            Game.SkillComboManager:OnEnd(skill:GetRollbackComboID())
            Game.SkillClickUseManager:_CancelWaitForCombo()
        end
    end
end

local tempVector32 = LuaVector3.Zero()
local tempVector3_1 = LuaVector3.Zero()

function SkillLogic_Base.ShowBuffSkillEffect(phaseData, sourceCreatureGUID)
    local fromPosition, targetPosition, sourceCreature = nil
    local skillInfo = Game.LogicManager_Skill:GetSkillInfo(phaseData:GetSkillID())
    if not skillInfo then
        LogUtility.Error(string.format("no find skill id:%s", tostring(phaseData:GetSkillID())))
    end
    if not sourceCreatureGUID or sourceCreatureGUID == 0 then
        return
    end
    sourceCreature = FindCreature(sourceCreatureGUID)
    if not sourceCreature then
        return
    end
    fromPosition = sourceCreature:GetPosition()
    local targetType = skillInfo:GetTargetType()
    if SkillTargetType.Creature == targetType then
        local targetGUID = phaseData:GetTarget(1)
        local targetCreature = FindCreature(targetGUID)
        if not targetCreature then
            return
        end
        targetPosition = targetCreature:GetPosition()
    elseif SkillTargetType.Point == targetType then
        local angleY = phaseData:GetAngleY()
        local position = phaseData:GetPosition()
        if skillInfo:UseTargetPos() then
            targetPosition = position
        else
            LuaVector3.Better_Set(tempVector32, 0, 0, 1)
            VectorUtility.SelfAngleYToVector3(tempVector32, angleY)
            local distance = skillInfo:GetLaunchRange(sourceCreature)
            local ret = NavMeshUtility.Better_RaycastDirection(fromPosition, tempVector3_1,
                tempVector32, distance / 2)
            if not ret then
                LuaVector3.Mul(tempVector32, distance / 2 - 0.001)
                LuaVector3.Better_Add(fromPosition, tempVector32, tempVector3_1)
                NavMeshUtility.SelfSample(tempVector3_1)
            end
            targetPosition = tempVector3_1
        end
    end
    if not targetPosition then
        return
    end
    local dirAngleY = VectorHelper.GetAngleByAxisY(fromPosition, targetPosition)
    local assetRole = sourceCreature.assetRole
    local logicTransform = sourceCreature.logicTransform
    if not assetRole then
        return
    end
    local attackEP = skillInfo:GetAttackEP(sourceCreature)
    local fireEPWeapon = skillInfo:GetFireEPWeapon()
    local effectPath, lodLevel, priority, effectType, scale = skillInfo:GetAttackEffectPath(sourceCreature)
    local attackSpeed = logicTransform:GetFastForwardSpeed() or 1
    local dirAngleY2 = VectorHelper.GetAngleByAxisY(fromPosition, targetPosition)
    if nil ~= effectPath then
        if fireEPWeapon then
            lefteffect, righteffect = assetRole:FireEffectOnWeaponEP(effectPath, fireEPWeapon, nil,
                lodLevel, priority, effectType)
            if lefteffect then
                lefteffect:ResetLocalEulerAnglesXYZ(0, dirAngleY2, 0)
                lefteffect:SetPlaybackSpeed(attackSpeed)
                if scale and scale ~= 1 then
                    lefteffect:ResetLocalScaleXYZ(scale, scale, scale)
                end
            end
            if righteffect then
                righteffect:ResetLocalEulerAnglesXYZ(0, dirAngleY2, 0)
                righteffect:SetPlaybackSpeed(attackSpeed)
                if scale and scale ~= 1 then
                    righteffect:ResetLocalScaleXYZ(scale, scale, scale)
                end
            end
        else
            if skillInfo:AttackEffectOnRole(sourceCreature) then
                effect = assetRole:PlayEffectOneShotOn(effectPath, attackEP, nil, nil, nil, nil, nil,
                    lodLevel, priority, effectType)
            else
                effect = assetRole:PlayEffectOneShotAt(effectPath, attackEP, nil, nil, nil, nil, nil,
                    lodLevel, priority, effectType)
                if effect ~= nil then
                    effect:ResetLocalEulerAnglesXYZ(0, dirAngleY2, 0)
                end
            end
            if effect ~= nil then
                effect:SetPlaybackSpeed(attackSpeed)
                if scale and scale ~= 1 then
                    effect:ResetLocalScaleXYZ(scale, scale, scale)
                end
                if skillInfo:UseTargetPos() then
                    effect:ResetLocalPosition(targetPosition)
                end
            end
        end
    end
    local sePath = skillInfo:GetAttackSEPath(sourceCreature)
    if nil ~= sePath then
        assetRole:PlaySEOneShotOn(sePath, AudioSourceType.SKILL_Attack)
    end
end
