-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameObjectManagers/GOManager_SceneObject.txt

GOManager_SceneObject = class("GOManager_SceneObject")

function GOManager_SceneObject:ctor()

end

function GOManager_SceneObject:Clear()
    self:SetFinder(nil)
    self:SetSceneAnimation(nil)
end

function GOManager_SceneObject:GetFinder()
    return self.finder
end

function GOManager_SceneObject:SetFinder(finder)
    self.finder = finder
    local sceneObjectMaterials = nil
    if nil ~= finder then
        sceneObjectMaterials = finder.sceneObjectMaterials
    end
    Game.EnviromentManager:SetSceneObjectMaterials(sceneObjectMaterials)
end

function GOManager_SceneObject:ClearFinder(obj)
    if nil == self.finder or self.finder.gameObject ~= obj.gameObject then
        return false
    end
    self:SetFinder(nil)
    return true
end

function GOManager_SceneObject:GetSceneAnimation()
    return self.sceneAnimation
end

function GOManager_SceneObject:SetSceneAnimation(a)
    self.sceneAnimation = a
    Game.MapManager:SetSceneAnimation(a)
end

function GOManager_SceneObject:ClearSceneAnimation(obj)
    if nil == self.sceneAnimation or self.sceneAnimation.gameObject ~= obj.gameObject then
        return false
    end
    self:SetSceneAnimation(nil)
    return true
end

function GOManager_SceneObject:RegisterGameObject(obj)
    local objType = obj.type
    local objID = obj.ID
    if Game.GameObjectType.SceneObjectFinder == objType then
        self:SetFinder(obj)
        return true
    end
    if Game.GameObjectType.SceneAnimation == objType then
        self:SetSceneAnimation(obj)
        return true
    else
        return false
    end
end

function GOManager_SceneObject:UnregisterGameObject(obj)
    local objType = obj.type
    if Game.GameObjectType.SceneObjectFinder == objType then
        if self:ClearFinder(obj) then
            return true
        end
        Debug_AssertFormat(false, "UnregisterSceneObjectFinder({0}) failed: {1}", obj, obj.ID)
        return false
    end
    if Game.GameObjectType.SceneAnimation ~= objType then
        return false
    end
    if self:ClearSceneAnimation(obj) then
        return true
    end
    Debug_AssertFormat(false, "UnregisterSceneAnimation({0}) failed: {1}", obj, obj.ID)
    return false
end
