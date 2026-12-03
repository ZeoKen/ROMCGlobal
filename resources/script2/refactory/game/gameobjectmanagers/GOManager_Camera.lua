-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameObjectManagers/GOManager_Camera.txt

GOManager_Camera = class("GOManager_Camera")
GOManager_Camera.CameraID = {
    MainCamera = 1,
    SceneUICamera = 2,
    SceneUIBackgroundCamera = 3,
    Count = 3
}
local CameraID = GOManager_Camera.CameraID

local function ApplyVRMode(camera, enable, setSkybox)
    if nil == camera then
        return
    end
    do
        local vrCamera = camera:GetComponent(VRCamera)
        if nil == vrCamera then
            if not enable then
                return
            end
            vrCamera = camera.gameObject:AddComponent(VRCamera)
        end
        vrCamera.leftCamera = camera
        vrCamera.enable = enable
        if not enable or not setSkybox then
            return
        end
        local rightCamera = vrCamera.rightCamera
        if nil == rightCamera then
            return
        end
        local leftSkybox = camera:GetComponent(Skybox)
        vrCamera.leftSkybox = leftSkybox
        if nil == leftSkybox then
            return
        end
        local rightSkybox = rightCamera:GetComponent(Skybox)
        if nil == rightSkybox then
            rightSkybox = rightCamera.gameObject:AddComponent(Skybox)
        end
        vrCamera.rightSkybox = rightSkybox
    end
end

function GOManager_Camera:ctor()
    self.cameras = {}
    self.vrMode = false
end

function GOManager_Camera:Clear()
    for i = 1, CameraID.Count do
        self:SetCamera(nil, i, CameraID.SceneUIBackgroundCamera == i)
    end
end

function GOManager_Camera:SetVRMode(enable)
    if enable == self.vrMode then
        return
    end
    self.vrMode = enable
    for i = 1, CameraID.Count do
        ApplyVRMode(self.cameras[i], enable, CameraID.SceneUIBackgroundCamera == i)
    end
end

function GOManager_Camera:DeterminMainCamera()
    local mainCamera = self.cameras[CameraID.MainCamera]
    if nil ~= mainCamera then
        return
    end
    mainCamera = Camera.main
    if nil ~= mainCamera then
        self:SetCamera(mainCamera, CameraID.MainCamera)
    end
end

function GOManager_Camera:ClearMainCamera()
    local mainCamera = self.cameras[CameraID.MainCamera]
    self.cameras[CameraID.MainCamera] = nil
end

function GOManager_Camera:GetCamera(ID)
    return self.cameras[ID]
end

function GOManager_Camera:SetCamera(camera, ID)
    self.cameras[ID] = camera
    local setSkybox = false
    if CameraID.SceneUIBackgroundCamera ~= ID then
        ApplyVRMode(camera, self.vrMode, setSkybox)
        return
    end
    do
        local material = nil
        if nil == camera then
            Game.EnviromentManager:SetSkyboxCamera(camera, material)
            setSkybox = true
            ApplyVRMode(camera, self.vrMode, setSkybox)
            return
        end
        local skyboxRender = camera.gameObject:GetComponent(Skybox)
        Debug_AssertFormat(nil ~= skyboxRender, "SetSkyboxCamera({0}) no skybox render: {1}", camera,
            ID)
        Debug_AssertFormat(nil ~= skyboxRender.material,
            "SetSkyboxCamera({0}) no skybox material: {1}", camera, ID)
        material = skyboxRender.material
        Game.EnviromentManager:SetSkyboxCamera(camera, material)
        setSkybox = true
        ApplyVRMode(camera, self.vrMode, setSkybox)
    end
end

function GOManager_Camera:ClearCamera(obj)
    local cameraID = obj.ID
    local camera = self.cameras[cameraID]
    if nil == camera or camera.gameObject ~= obj.gameObject then
        return false
    end
    self:SetCamera(nil, cameraID)
    return true
end

function GOManager_Camera:RegisterGameObject(obj)
    local objID = obj.ID
    Debug_AssertFormat(0 < objID and objID <= CameraID.Count, "RegisterLight({0}) invalid id: {1}",
        obj, objID)
    local camera = obj.gameObject:GetComponent(Camera)
    Debug_AssertFormat(nil ~= camera, "RegisterCamera({0}) no camera: {1}", obj, objID)
    self:SetCamera(camera, objID)
    return true
end

function GOManager_Camera:UnregisterGameObject(obj)
    if not self:ClearCamera(obj) then
        return false
    end
    if self.cameras[GOManager_Camera.CameraID.MainCamera] == nil and self.activiteLt then
        self.activiteLt:Destroy()
        self.activiteLt = nil
    end
    return true
end

function GOManager_Camera:ActiveMainCamera(b)
    local main_cameraid = GOManager_Camera.CameraID.MainCamera
    local camera = self.cameras[main_cameraid]
    if camera == nil then
        return
    end
    if self.activiteLt then
        self.activiteLt:Destroy()
        self.activiteLt = nil
    end
    do
        local state = camera.enabled
        if state == b then
            return
        end
        if b then
            camera.enabled = true
        else
            self.activiteLt = TimeTickManager.Me():CreateOnceDelayTick(2000,
                function(owner, deltaTime)
                    camera.enabled = false
                    self.activiteLt = nil
                end,
                self)
        end
    end
end

function GOManager_Camera:CancelActiviteLt()
    if self.activiteLt == nil then
        return
    else
        return
    end
end
