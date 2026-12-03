-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameObjectManagers/GOManager_Base.txt

GOManager_Base = class("GOManager_Base")

function GOManager_Base:ctor()
    self.objMap = {}
end

function GOManager_Base:Clear()
    TableUtility.TableClear(self.objMap)
end

function GOManager_Base:RegisterGameObject(obj)
    if obj then
        self.objMap[obj.ID] = obj
        return true
    else
        return
    end
end

function GOManager_Base:UnregisterGameObject(obj)
    if obj then
        self.objMap[obj.ID] = nil
        return true
    else
        return
    end
end

function GOManager_Base:GetObject(objID)
    return self.objMap[objID]
end
