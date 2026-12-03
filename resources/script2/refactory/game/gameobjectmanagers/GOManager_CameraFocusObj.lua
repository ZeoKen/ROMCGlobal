-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameObjectManagers/GOManager_CameraFocusObj.txt

GOManager_CameraFocusObj = class("GOManager_CameraFocusObj")

function GOManager_CameraFocusObj:ctor()
    self.objects = {}
end

function GOManager_CameraFocusObj:Clear()
    TableUtility.TableClear(self.objects)
end

function GOManager_CameraFocusObj:RegisterGameObject(obj)
    if obj then
        self.objects[obj.ID] = obj.transform
        return true
    else
        return
    end
end

function GOManager_CameraFocusObj:UnregisterGameObject(obj)
    self.objects[obj.ID] = nil
    return true
end

function GOManager_CameraFocusObj:FindObjTransform(ID)
    return self.objects[ID]
end
