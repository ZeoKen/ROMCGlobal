-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/Transform/FunctionTransform.txt

FunctionTransform = class("FunctionTransform")

function FunctionTransform.Me()
    if nil == FunctionTransform.me then
        FunctionTransform.me = FunctionTransform.new()
    end
    return FunctionTransform.me
end

function FunctionTransform:ctor()

end

function FunctionTransform:Reset()

end

function FunctionTransform:TransformTo(player, transformID)
    player.data.transformData:SetTransformID(player, transformID)
    if player:GetCreatureType() == Creature_Type.Me then
        EventManager.Me():AddEventListener(SceneUserEvent.SceneAddRoles, self.OnAddUsersHandler,
            self)
        EventManager.Me():AddEventListener(SceneUserEvent.ChangeProfession,
            self.TrySetOtherTransformedAtk, self)
        local isTransformAtkMap = self:IsTransformAtkMap()
        if isTransformAtkMap then
            self:OnAddUsersHandler(NSceneUserProxy.Instance:GetAll())
        end
    else
        local canAtk = self:IsTransformAtkMap()
        if canAtk and player.data.transformData:IsNpcGroup() then
            canAtk = false
        end
        player.data:Camp_SetIsSelfTransformedAtk(canAtk)
    end
end

function FunctionTransform:EndTransform(player)
    player.data.transformData:SetTransformID(player, 0)
    self:RemovePlayer(player)
end

function FunctionTransform:RemovePlayer(player)
    if not player then
        return
    end
    if player:GetCreatureType() == Creature_Type.Me then
        EventManager.Me():RemoveEventListener(SceneUserEvent.SceneAddRoles, self.OnAddUsersHandler,
            self)
        EventManager.Me():RemoveEventListener(SceneUserEvent.ChangeProfession,
            self.TrySetOtherTransformedAtk, self)
        local otherPlayers = NSceneUserProxy.Instance:GetAll()
        for k, v in pairs(otherPlayers) do
            v.data:Camp_SetIsOtherTransformedAtk(false)
        end
    else
        player.data:Camp_SetIsSelfTransformedAtk(false)
    end
end

function FunctionTransform:IsTransformAtkMap()
    if Game.MapManager:IsPVPMode_PoringFight() or Game.MapManager:IsPVPMode_TransferFight() then
        return true
    end
    return SceneProxy.Instance.currentScene and SceneProxy.Instance.currentScene:CanTransformAtk()
        or false
end

function FunctionTransform:OnAddUsersHandler(players)
    if not self:IsTransformAtkMap() then
        return
    end
    for k, player in pairs(players) do
        self:TrySetOtherTransformedAtk(player)
    end
end

function FunctionTransform:TrySetOtherTransformedAtk(player)
    if not player
        or player.data:GetProfesstion() == RoleDefines_Profession.Novice
        or not self:IsTransformAtkMap() then
        return
    end
    do
        local canAtk = true
        if player.data.transformData:IsNpcGroup() then
            canAtk = false
        end
        player.data:Camp_SetIsOtherTransformedAtk(canAtk)
    end
end
