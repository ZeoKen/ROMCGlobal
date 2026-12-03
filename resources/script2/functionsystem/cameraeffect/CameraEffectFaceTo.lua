-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/CameraEffect/CameraEffectFaceTo.txt

CameraEffectFaceTo = class("CameraEffectFaceTo", CameraEffectFocusAndRotateTo)

function CameraEffectFaceTo:CalcCameraRotation(cameraController)
    local gameObjectUtil = Game.GameObjectUtil
    if gameObjectUtil:ObjectIsNULL(cameraController) or gameObjectUtil:ObjectIsNULL(self.focus) then
        return nil
    end
    local angle = self.focus.rotation.eulerAngles
    local y = angle.y + 180
    local y2 = y - math.floor(y / 360) * 360
    local newAngle = cameraController.cameraRotationEuler
    newAngle.y = y2
    if nil ~= self.rotation then
        newAngle.x = self.rotation.x
        newAngle.z = self.rotation.z
    end
    return newAngle
end

function CameraEffectFaceTo:DoStart(cameraController)
    self.rotation = self:CalcCameraRotation(cameraController)
    CameraEffectFaceTo.super.DoStart(self, cameraController)
end

function CameraEffectFaceTo:DoEnd(cameraController)
    CameraEffectFaceTo.super.DoEnd(self, cameraController)
end
