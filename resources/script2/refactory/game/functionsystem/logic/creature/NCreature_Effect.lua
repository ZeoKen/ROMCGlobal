-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/Creature/NCreature_Effect.txt

local tempVector3 = LuaVector3.Zero()
local selfVector3 = LuaVector3.Zero()
local LastPosition = LuaVector3.Zero()

local function OnLookAtEffectCreated(effectHandle, lookAtTrans, assetEffect)
    if assetEffect and lookAtTrans then
        assetEffect:SetLookAtTrans(lookAtTrans)
    end
end

local function SetTweenParticel(effectHandle, duration, assetEffect)
    if assetEffect and duration then
        assetEffect:SetParticleTween(duration)
    end
end

local function SetTweenOffset(effectHandle, fromX, fromY, toX, toY, assetEffect)
    if assetEffect then
        assetEffect:SetParticleOffset(fromX, fromY, toX, toY)
    end
end

local _sweepFactor = -1.96

function NCreature:PlayEffect(key, path, epID, offset, loop, stick, callback, callbackArg)
    if loop then
        local effect = self:GetWeakData(key)
        if effect ~= nil or not self.assetRole then
            return nil
        end
        if not loop then
            return effect
        end
        if stick then
            effect = self.assetRole:PlayEffectOn(path, epID, offset, callback, callbackArg, nil, nil)
        else
            effect = self.assetRole:PlayEffectAt(path, epID, offset, callback, callbackArg, nil, nil)
        end
        self:SetWeakData(key, effect)
        return effect
    elseif stick then
        return self.assetRole:PlayEffectOneShotOn(path, epID, offset, callback, callbackArg, nil,
            nil)
    else
        return self.assetRole:PlayEffectOneShotAt(path, epID, offset, callback, callbackArg, nil,
            nil)
    end
end

function NCreature:RemoveEffect(key)
    local effect = self:GetWeakData(key)
    if effect then
        effect:Destroy()
    end
end

function NCreature:GetEffect(key)
    return self:GetWeakData(key)
end

function NCreature:PlayAudio(path, audioSourceType, loop)
    if loop then
        self.assetRole:PlaySEOn(path, audioSourceType, loop)
    else
        self.assetRole:PlaySEOneShotOn(path, audioSourceType)
    end
end

function NCreature:OnObserverEffectDestroyed(key, effect)

end

local damagePos = LuaVector3()

function NCreature:PlayDamage_Effect(damage, damageType, fromid, doubleDamage)
    local posx, posy, posz = self.assetRole:GetEPOrRootPosition(RoleDefines_EP.Chest)
    LuaVector3.Better_Set(damagePos, posx, posy + math.random(0, 20) / 100, posz)
    local fromCreature = SceneCreatureProxy.FindCreature(fromid)
    if 0 < damage then
        local color = HurtNumColorType.Player
        if CommonFun.DamageType.Normal_Sp == damageType
            or CommonFun.DamageType.Treatment_Sp == damageType then
            color = HurtNumColorType.Normal_Sp
        end
        SkillLogic_Base.ShowDamage_Single(damageType, damage, damagePos, HurtNumType.DamageNum_R,
            color, self, nil, fromCreature, doubleDamage)
    elseif damage < 0 then
        if CommonFun.DamageType.Normal_Sp == damageType
            or CommonFun.DamageType.Treatment_Sp == damageType then
            SkillLogic_Base.ShowDamage_Single(CommonFun.DamageType.Treatment_Sp, -damage, damagePos,
                nil, nil, self, nil, fromCreature, doubleDamage)
        else
            SkillLogic_Base.ShowDamage_Single(CommonFun.DamageType.Treatment, -damage, damagePos,
                nil, nil, self, nil, fromCreature, doubleDamage)
        end
    end
end

function NCreature:_AddTrackEffect(trackEffect)
    if self.trackEffects == nil then
        self.trackEffects = {}
    end
    self.trackEffects[#self.trackEffects + 1] = trackEffect
end

local Better_MoveTowards = LuaVector3.Better_MoveTowards
local tableRemove = table.remove

function NCreature:_UpdateTrackEffect(time, deltaTime)
    local effects = self.trackEffects
    if not effects then
        return
    end
    for i = #effects, 1, -1 do
        if not effects[i].ingoreChest then
            tempVector3:Set(self.assetRole:GetEPOrRootPosition(RoleDefines_EP.Chest))
            effects[i]:SetEndPostion(tempVector3)
        end
        if not effects[i]:Update(time, deltaTime) then
            effects[i]:Destroy()
            tableRemove(effects, i)
        end
    end
end

function NCreature:_ClearTrackEffects()
    local effects = self.trackEffects
    if not effects then
        return
    end
    for i = 1, #effects do
        effects[i]:Destroy()
    end
    TableUtility.TableClear(effects)
end

function NCreature:PlayPickUpTrackEffect(path, pos, speed, audioPath, bezierRadius, limitUp)
    local effect = TrackEffect.CreateAsArray()
    effect:SetSpeed(speed)
    effect:Spawn(path, pos)
    if bezierRadius then
        effect:SetBezierRadius(bezierRadius, limitUp)
    end
    effect:SetHitCall(NCreature.PickUpEffectArrivedHandler, self, audioPath)
    self:_AddTrackEffect(effect)
end

function NCreature.PickUpEffectArrivedHandler(trackEffect, player, audioPath)
    player:PlayPickedUpItem(audioPath)
end

function NCreature:PlayPickedUpItem(audioPath)
    self:PlayEffect(nil, GameConfig.SceneDropItem.itemPickedEffect, RoleDefines_EP.Chest, nil, false,
        true)
    self:PlayAudio(audioPath, RoleDefines_EP.Chest, false)
end

function NCreature:SetSimplifyRolePart(on)
    self.assetRole:SetSimplifyRolePart(on)
end

function NCreature:_AddProjectileEffect(trackEffect)
    if self.projectileEffects == nil then
        self.projectileEffects = {}
    end
    self.projectileEffects[#self.projectileEffects + 1] = trackEffect
end

function NCreature:_UpdateProjectileEffect(time, deltaTime)
    local effects = self.projectileEffects
    if not effects then
        return
    end
    for i = #effects, 1, -1 do
        if not effects[i]:Update(time, deltaTime) then
            effects[i]:Destroy()
            tableRemove(effects, i)
        end
    end
end

function NCreature:_ClearProjectileEffects()
    local effects = self.projectileEffects
    if not effects then
        return
    end
    for i = 1, #effects do
        effects[i]:Destroy()
    end
    TableUtility.TableClear(effects)
end

function NCreature:PlayProjectileEffect(key, path, beginPos, speed, targetPostion)
    local effect = TrackEffect.CreateAsArray()
    effect:SetSpeed(speed)
    effect:Spawn(path, beginPos)
    effect:SetEndPostion(targetPostion)
    self:_AddProjectileEffect(effect)
    self:SetWeakData(key, effect)
end

function NCreature:_AddCastWarningEffect(key)
    if self.castWarningEffects == nil then
        self.castWarningEffects = {}
    end
    self.castWarningEffects[#self.castWarningEffects + 1] = key
end

function NCreature:_ClearCastWarningEffects()
    local effects = self.castWarningEffects
    if not effects then
        return
    end
    for i = 1, #effects do
        local effect = self:GetWeakData(effects[i])
        if effect then
            effect:Destroy()
        end
    end
    TableUtility.TableClear(self.castWarningEffects)
end

function NCreature:ClearCastWarningEffect(key)
    local effect = self:GetWeakData(key)
    if effect then
        effect:Destroy()
    end
    local key02 = -key
    local effect02 = self:GetWeakData(key02)
    if effect02 then
        effect02:Destroy()
    end
end

function NCreature:PlayCastWarningEffect(key, path, targetSize, targetSize2, casttime)
    local effect = self:GetWeakData(key)
    if effect then
        return
    end
    local assetRole = self.assetRole
    local completeTransform = assetRole.completeTransform
    effect = Asset_Effect.PlayOn(path, completeTransform, SetTweenParticel, casttime)
    effect:ResetLocalScaleXYZ(targetSize or 1, 1, targetSize2 or targetSize or 1)
    self:_AddCastWarningEffect(key)
    self:SetWeakData(key, effect)
end

function NCreature:PlayCastSweepWarningEffect(key, path, path02, targetSize, targetSize2, casttime,
    sweepAngle, warningDir, extendAngle)
    local effect = self:GetWeakData(key)
    if effect then
        return
    end
    local assetRole = self.assetRole
    local completeTransform = assetRole.completeTransform
    local angleParam = 1 - sweepAngle / 360 * 0.95
    local isExpand = warningDir == 2
    local isReverse = warningDir == nil or warningDir == 0
    local rotY = isReverse and -1 or 1
    rotY = rotY * (90 + sweepAngle / 2)
    rotY = rotY + (extendAngle or 0)
    local scaleX = targetSize or 1
    scaleX = scaleX * (isReverse and -1 or 1)
    local scaleZ = targetSize2 or targetSize or 1
    effect = Asset_Effect.PlayOn(path, completeTransform, SetTweenParticel, casttime)
    effect:ResetLocalEulerAnglesXYZ(0, rotY, 0)
    if isExpand then
        local tweenScale = targetSize or 1
        effect:ResetLocalScaleXYZ(0, 1, 0)
        effect:ResetParticleOffsetHandler(SetTweenOffset, angleParam, _sweepFactor, angleParam,
            _sweepFactor)
        effect:SetTweenScale(casttime, tweenScale)
    else
        effect:ResetLocalScaleXYZ(scaleX, 1, scaleZ)
        effect:ResetParticleOffsetHandler(SetTweenOffset, 1, _sweepFactor, angleParam, _sweepFactor)
    end
    self:_AddCastWarningEffect(key)
    self:SetWeakData(key, effect)
    local key02 = -key
    local effect02 = self:GetWeakData(key02)
    if not effect02 then
        effect02 = Asset_Effect.PlayOn(path02, completeTransform, SetTweenParticel, casttime)
        effect02:ResetLocalScaleXYZ(scaleX, 1, scaleZ)
        effect02:ResetLocalEulerAnglesXYZ(0, rotY, 0)
        effect02:ResetParticleOffsetHandler(SetTweenOffset, angleParam, _sweepFactor, angleParam,
            _sweepFactor)
        self:_AddCastWarningEffect(key02)
        self:SetWeakData(key02, effect02)
    end
end

function NCreature:PlayLookAtEffect(key, path, epID, offset, loop, stick, lookAtTrans, callback,
    callbackArg)
    if not key or not lookAtTrans then
        return
    end
    if loop then
        local effect = self:GetWeakData(key)
        if effect ~= nil or not self.assetRole then
            return nil
        end
        if stick then
            effect = self.assetRole:PlayEffectOn(path, epID, offset, OnLookAtEffectCreated,
                lookAtTrans, nil, nil)
        else
            effect = self.assetRole:PlayEffectAt(path, epID, offset, OnLookAtEffectCreated,
                lookAtTrans, nil, nil)
        end
        self:SetWeakData(key, effect)
        return effect
    elseif stick then
        return self.assetRole:PlayEffectOneShotOn(path, epID, offset, OnLookAtEffectCreated,
            lookAtTrans, nil, nil)
    else
        return self.assetRole:PlayEffectOneShotAt(path, epID, offset, OnLookAtEffectCreated,
            lookAtTrans, nil, nil)
    end
end

function NCreature:RemoveLookAtEffect(key)
    local effect = self:GetWeakData(key)
    if effect then
        effect:Destroy()
    end
end

local function OnTimeDiskEffectCreated(effectHandle, pos, assetEffect)
    if assetEffect and pos then
        assetEffect:ResetLocalEulerAngles(pos)
    end
end

function NCreature:PlayTimeDiskEffect(path, epID, offset, stick)
    if not self.assetRole then
        return
    end
    local effect = self:GetWeakData(path)
    offset = { 0, 0, 0 }
    if effect then
        return
    end
    if stick then
        effect = self.assetRole:PlayEffectOn(path, epID, offset, OnTimeDiskEffectCreated, pos)
        self:SetWeakData(path, effect)
    else
        self.assetRole:PlayEffectOneShotAt(path, epID, offset, OnTimeDiskEffectCreated, pos)
    end
end

function NCreature:RemoveTimeDiskEffect(path)
    local effect = self:GetWeakData(path)
    if effect then
        effect:Destroy()
    end
end

local function OnContractEffectCreated(effectHandle, dir, assetEffect)
    if assetEffect and dir then
        assetEffect:ResetLocalEulerAnglesXYZ(0, dir, 0)
    end
end

function NCreature:PlayContractEffect(sourceid, path, epID, offset, stick, dir)
    if not sourceid or not self.assetRole then
        return
    end
    local effect = self:GetContractData(sourceid)
    if effect then
        effect:ResetLocalEulerAnglesXYZ(0, dir, 0)
    else
        if stick then
            effect = self.assetRole:PlayEffectOn(path, epID, offset, OnContractEffectCreated, dir)
        else
            effect = self.assetRole:PlayEffectAt(path, epID, offset, OnContractEffectCreated, dir)
        end
        self:AddContractEffect(sourceid, effect)
    end
end

function NCreature:RemoveContractEffect(sourceid)
    local effect = self:GetContractData(sourceid)
    if effect then
        effect:Destroy()
        self.contractEffects[sourceid] = nil
    end
end

function NCreature:UpdateContractEffect(time, deltaTime)
    if not self.contractEffects then
        return
    end
    local effects = self.contractEffects
    for sourceid, effect in pairs(effects) do
        local lookatPlayer = NSceneUserProxy.Instance:Find(sourceid)
        local endPosition = nil
        if lookatPlayer then
            endPosition = lookatPlayer.logicTransform.currentPosition
        end
        if endPosition then
            local currentPosition = self.logicTransform.currentPosition
            local angleY = VectorHelper.GetAngleByAxisY(currentPosition, endPosition)
            LuaVector3.Better_Set(LastPosition, endPosition.x, endPosition.y, endPosition.z)
            if effect.effectTrans then
                effect.effectTrans:LookAt(endPosition)
            end
        elseif LastPosition then
            effect.effectTrans:LookAt(LastPosition)
        end
    end
end

function NCreature:GetContractData(sourceid)
    if not self.contractEffects or not sourceid then
        return nil
    else
        return self.contractEffects[sourceid]
    end
end

function NCreature:AddContractEffect(sourceid, cEffect)
    if not sourceid then
        return
    end
    if not self.contractEffects then
        self.contractEffects = {}
    end
    self.contractEffects[sourceid] = cEffect
end

function NCreature:ClearContractEffects()
    local effects = self.contractEffects
    if not effects then
        return
    end
    for _, effect in pairs(effects) do
        effect:Destroy()
    end
    TableUtility.TableClear(effects)
end

function NCreature:PlayDropItemTrackEffect(path, spawnPos, speed, endPos)
    local effect = TrackEffect.CreateAsArray()
    effect:SetSpeed(speed)
    effect:Spawn(path, spawnPos)
    effect:SetEndPostion(endPos)
    effect:SetBezierRadius(5, limitUp)
    effect.ingoreChest = true
    self:_AddTrackEffect(effect)
end

function NCreature:PlayWalkEffect(epID)
    if not self.assetRole then
        return
    end
    self.walk_path = self.playWalkEffect_path
    if not self.playWalkEffect or not self.walk_path then
        return
    end
    local effect = self:GetWeakData(self.walk_path)
    if not effect then
        effect = self.assetRole:PlayEffectOn(self.walk_path, epID)
        self:SetWeakData(self.walk_path, effect)
    end
end

function NCreature:RemoveWalkEffect()
    if not self.assetRole or not self.walk_path then
        return
    end
    local effect = self:GetWeakData(self.walk_path)
    if effect then
        effect:Destroy()
    end
    self.walk_path = nil
end

local StageEffectWeakKey = "StageEffectWeakKey"

function NCreature:PlayStageEffect(path, scale)
    if not self.assetRole then
        return
    end
    local effect = self:GetEffect(StageEffectWeakKey)
        or self:PlayEffect(StageEffectWeakKey, path, RoleDefines_EP.Bottom, nil, true)
    if not effect then
        return
    end
    effect:ResetLocalScaleXYZ(scale or 1, 1, scale or 1)
end

function NCreature:RemoveStageEffect()
    if not self.assetRole then
        return
    end
    local effect = self:GetEffect(StageEffectWeakKey)
    if effect then
        effect:Destroy()
    end
end
