-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameObjectManagers/GOManager_RaidPuzzleLight.txt

GOManager_RaidPuzzleLight = class("GOManager_RaidPuzzleLight")

function GOManager_RaidPuzzleLight:ctor()
    self.objects = {}
end

function GOManager_RaidPuzzleLight:Clear()
    TableUtility.TableClear(self.objects)
end

function GOManager_RaidPuzzleLight:RegisterGameObject(obj)
    if not obj then
        return
    end
    local comLine = obj:GetComponent(LineReflection)
    if comLine then
        self.objects[obj.ID] = comLine
        return true
    end
    LogUtility.Error("Register Raid Puzzle Light But Cannot Find LineReflection Component, ID = "
        .. tostring(obj.ID))
end

function GOManager_RaidPuzzleLight:UnregisterGameObject(obj)
    self.objects[obj.ID] = nil
    return true
end

function GOManager_RaidPuzzleLight:RefreshLight(id, onFinish)
    local comLine = self.objects[id]
    if comLine and comLine.gameObject.activeInHierarchy then
        comLine:Refresh(onFinish)
        return
    end
    if onFinish then
        onFinish(comLine.gameObject)
    end
end

function GOManager_RaidPuzzleLight:GetLastLinePosition(id)
    local comLine = self.objects[id]
    if not comLine or not comLine.gameObject.activeInHierarchy then
        return
    else
        return comLine:GetLastLinePosition()
    end
end

function GOManager_RaidPuzzleLight:GetLastHitGameObject(id)
    local comLine = self.objects[id]
    if not comLine or not comLine.gameObject.activeInHierarchy then
        return
    else
        return comLine:GetLastHitGameObject()
    end
end

function GOManager_RaidPuzzleLight:GetLightObjMap()
    return self.objects
end
