-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameObjectManagers/GOManager_CullingObject.txt

GOManager_CullingObject = class("GOManager_CullingObject")
local CullingType = Game.GameObjectType.CullingObject

function GOManager_CullingObject:ctor()
    self.objects = {}
    self.idPool = {}
    self.maxID = 0
end

function GOManager_CullingObject:Clear()
    TableUtility.TableClear(self.objects)
end

function GOManager_CullingObject:GetCullingObject(ID)
    return self.objects[ID]
end

function GOManager_CullingObject:SetCullingObject(obj, ID)
    if nil == obj then
        self.objects[ID] = obj
        return
    end
    Debug_AssertFormat(nil == self.objects[ID], "SetCullingObject({0}) duplicate id: {1}", obj, ID)
    self.objects[ID] = obj
end

function GOManager_CullingObject:ClearCullingObject(obj, ID)
    if obj == self.objects[ID] then
        self:SetCullingObject(nil, ID)
        return true
    else
        return false
    end
end

function GOManager_CullingObject:RegisterGameObject(obj)
    local objID = 1
    if 0 < #self.idPool then
        objID = TableUtility.ArrayPopBack(self.idPool)
    else
        objID = self.maxID + 1
        self.maxID = objID
    end
    obj.ID = objID
    self:SetCullingObject(obj, objID)
    local cullingDistance = Game.LogicManager_MapCell:DistanceLevelToDistance(tonumber(obj:GetProperty(0)))
    Game.LogicManager_MapCell:RegisterGameObject(obj.gameObject,
        LogicManager_MapCell.ObjType.CullingObj, objID, cullingDistance,
        LogicManager_MapCell.CullingType.AutoSetActive)
    return true
end

function GOManager_CullingObject:UnregisterGameObject(obj)
    local objID = obj.ID
    if self:ClearCullingObject(obj, objID) then
        TableUtility.ArrayPushBack(self.idPool, objID)
        Game.LogicManager_MapCell:UnRegisterGameObject(obj.gameObject)
        return true
    end
    Debug_AssertFormat(false, "UnregisterCullingObject({0}) failed: {1}", obj, obj.ID)
    return false
end
