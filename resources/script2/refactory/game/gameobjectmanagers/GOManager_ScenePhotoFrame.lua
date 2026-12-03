-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameObjectManagers/GOManager_ScenePhotoFrame.txt

GOManager_ScenePhotoFrame = class("GOManager_ScenePhotoFrame")
local FramePhotoWidth = 822
local FramePhotoHeight = 462
local FramePhotoAspect = FramePhotoWidth / FramePhotoHeight
local FramePhotoAspectReverse = FramePhotoHeight / FramePhotoWidth
local tempVector3 = LuaVector3.Zero()

function GOManager_ScenePhotoFrame:ctor()
    self.objects = {}
    self.renderers = {}
end

function GOManager_ScenePhotoFrame:Clear()
    TableUtility.TableClear(self.objects)
    TableUtility.TableClear(self.renderers)
end

function GOManager_ScenePhotoFrame:SetPhoto(frameID, photo, photoWidth, photoHeight, angleZ)
    local obj = self.objects[frameID]
    if nil == obj then
        return
    end
    local renderer = self.renderers[frameID]
    if nil == renderer then
        if nil == photo then
            return
        end
        renderer = obj:GetComponentProperty(0)
        self.renderers[frameID] = renderer
    elseif nil == photo then
        renderer.material = nil
        renderer.materials = _EmptyTable
        self.renderers[frameID] = nil
        return
    end
    renderer.material = Game.Prefab_ScenePhoto.sharedMaterial
    renderer.material.mainTexture = photo
    LuaVector3.Better_Set(tempVector3, LuaGameObject.GetLocalEulerAngles(renderer.transform))
    local frameDir = Table_ScenePhotoFrame[frameID].Dir
    local frameAspect = nil
    local scaleX = 1
    local scaleY = 1
    if 0 == frameDir then
        frameAspect = FramePhotoAspect
    elseif not (45 <= angleZ) or not (angleZ <= 135) then
        if not (225 <= angleZ) or not (angleZ <= 315) then
            frameAspect = FramePhotoAspectReverse
        else
            tempVector3[3] = 90
            frameAspect = FramePhotoAspect
            scaleX = FramePhotoAspect
            scaleY = FramePhotoAspectReverse
        end
    else
        tempVector3[3] = 270
        frameAspect = FramePhotoAspect
        scaleX = FramePhotoAspect
        scaleY = FramePhotoAspectReverse
    end
    renderer.transform.localEulerAngles = tempVector3
    LuaVector3.Better_Set(tempVector3, LuaGameObject.GetLocalScale(renderer.transform))
    local aspect = photoWidth / photoHeight
    if aspect < frameAspect then
        tempVector3[1] = scaleX
        tempVector3[2] = scaleY * (frameAspect / aspect)
        renderer.material:SetFloat("_CutX", 0)
        renderer.material:SetFloat("_CutY", (1 - aspect / frameAspect) * 0.5)
    else
        tempVector3[1] = scaleX * (aspect / frameAspect)
        tempVector3[2] = scaleY
        renderer.material:SetFloat("_CutX", (1 - frameAspect / aspect) * 0.5)
        renderer.material:SetFloat("_CutY", 0)
    end
    renderer.transform.localScale = tempVector3
end

function GOManager_ScenePhotoFrame:SetPhotoFrame(obj, ID)
    self.objects[ID] = obj
    if nil == obj then
        self.renderers[ID] = nil
    else
        local renderer = obj:GetComponentProperty(0)
        renderer.material = nil
        renderer.materials = _EmptyTable
    end
end

function GOManager_ScenePhotoFrame:OnClick(obj)
    local renderer = self.renderers[obj.ID]
    if nil == renderer then
        Game.PictureWallManager:ClickFrame(obj.ID, obj)
    else
        Game.PictureWallManager:ClickFrame(obj.ID, renderer)
    end
end

function GOManager_ScenePhotoFrame:ClearPhotoFrame(obj)
    local objID = obj.ID
    local testObj = self.objects[objID]
    if nil == testObj or testObj ~= obj then
        return false
    end
    self:SetPhotoFrame(nil, objID)
    return true
end

function GOManager_ScenePhotoFrame:RegisterGameObject(obj)
    local objID = obj.ID
    Debug_AssertFormat(0 < objID, "RegisterScenePhotoFrame({0}) invalid id: {1}", obj, objID)
    self:SetPhotoFrame(obj, objID)
    return true
end

function GOManager_ScenePhotoFrame:UnregisterGameObject(obj)
    if self:ClearPhotoFrame(obj) then
        return true
    end
    Debug_AssertFormat(false, "UnregisterScenePhotoFrame({0}) failed: {1}", obj, obj.ID)
    return false
end
