-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/AI/IdleAI/IdleAI_Photographer.txt

IdleAI_Photographer = class("IdleAI_Photographer")
local photoModelResPath = ResourcePathHelper.RoleWeapon(GameConfig.photomodelID)
local tempVector3 = LuaVector3.Zero()

local function FollowLostCallback(transform, creatureGUID)
    local creature = SceneCreatureProxy.FindCreature(creatureGUID)
    if nil == creature or not creature.ai.autoAI_Photographer:StopFollow() then
        GameObject.Destroy(transform.gameObject)
    end
end

function IdleAI_Photographer:ctor()
    self.actionPlayed = false
    self.cameraModel = nil
    self.following = false
    self.priority = 2
end

function IdleAI_Photographer:StopFollow()
    if nil == self.cameraModel then
        return false
    end
    self.cameraModel:SetActive(false)
    self.following = false
    return true
end

function IdleAI_Photographer:_Reset(idleElapsed, time, deltaTime, creature)
    self.actionPlayed = false
    if nil ~= self.cameraModel then
        creature:Client_UnregisterFollowCP(self.cameraModel.transform)
        Game.GOLuaPoolManager:AddToSceneUIPool(photoModelResPath, self.cameraModel)
        self.cameraModel = nil
    end
    self.following = false
    if creature.assetRole:IsPlayingAction(Asset_Role.ActionName.Photograph) then
        creature:Logic_PlayAction_Idle()
    end
end

function IdleAI_Photographer:Clear(idleElapsed, time, deltaTime, creature)
    self:_Reset(idleElapsed, time, deltaTime, creature)
end

function IdleAI_Photographer:Prepare(idleElapsed, time, deltaTime, creature)
    return creature:IsPhotoStatus()
end

function IdleAI_Photographer:Start(idleElapsed, time, deltaTime, creature)
    self.actionPlayed = creature:Logic_PlayAction_Simple(Asset_Role.ActionName.Photograph)
    if not self.actionPlayed then
        return
    end
    self.cameraModel = Game.AssetManager_UI:CreateSceneUIAsset(photoModelResPath)
    if nil ~= self.cameraModel then
        self.following = true
        creature:Client_RegisterFollowCP(self.cameraModel.transform, RoleDefines_CP.RightHand,
            FollowLostCallback, creature.data.id)
    end
end

function IdleAI_Photographer:End(idleElapsed, time, deltaTime, creature)
    self:_Reset(idleElapsed, time, deltaTime, creature)
end

function IdleAI_Photographer:Update(idleElapsed, time, deltaTime, creature)
    if not self.actionPlayed then
        return false
    end
    if nil ~= self.cameraModel and not self.following then
        self.following = true
        creature:Client_RegisterFollowCP(self.cameraModel.transform, RoleDefines_CP.RightHand,
            FollowLostCallback, creature.data.id)
    end
    return true
end

function IdleAI_Photographer:Flash(time, deltaTime, creature)
    if nil ~= self.cameraModel and self.following then
        LuaVector3.Better_Set(tempVector3, LuaGameObject.GetPosition(self.cameraModel.transform))
        Asset_Effect.PlayOneShotAt(EffectMap.Maps.photo_flashlight, tempVector3)
        AudioUtility.PlayOneShotAt_Path(AudioMap.UI.Picture, tempVector3[1], tempVector3[2],
            tempVector3[3], AudioSourceType.SCENE)
    end
end
