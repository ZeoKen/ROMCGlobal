-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameObjectManagers/GOManager_DynamicObject.txt

GOManager_DynamicObject = class("GOManager_DynamicObject")

function GOManager_DynamicObject:ctor()
    self.objects = {}
end

function GOManager_DynamicObject:Clear()
    TableUtility.TableClear(self.objects)
    Game.DynamicObjectManager:Clear()
end

function GOManager_DynamicObject:GetDynamicObject(ID)
    return self.objects[ID]
end

function GOManager_DynamicObject:SetDynamicObject(obj, ID)
    self.objects[ID] = obj
    Game.DynamicObjectManager:SetDynamicData(ID, obj)
end

function GOManager_DynamicObject:ClearDynamicObject(obj)
    local objID = obj.ID
    local testObj = self.objects[objID]
    if nil == testObj or testObj ~= obj then
        return false
    end
    self:SetDynamicObject(nil, objID)
    return true
end

function GOManager_DynamicObject:RegisterGameObject(obj)
    local objID = obj.ID
    self:SetDynamicObject(obj, objID)
    return true
end

function GOManager_DynamicObject:UnregisterGameObject(obj)
    if self:ClearDynamicObject(obj) then
        return true
    end
    Debug_AssertFormat(false, "UnregisterDynamicObject({0}) failed: {1}", obj, obj.ID)
    return false
end
