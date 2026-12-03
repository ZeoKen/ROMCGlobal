-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/CameraAdditiveEffect/PositionOffset/CameraPositionOffsetEffect.txt

CameraPositionOffsetEffect = class("CameraPositionOffsetEffect", CameraAdditiveEffect)

function CameraPositionOffsetEffect:ctor()
    CameraPositionOffsetEffect.super.ctor(self)
    self.type = CameraAdditiveEffect.Type.POSITION_OFFSET
end

function CameraPositionOffsetEffect:Apply(offset)
    if not Game.GameObjectUtil:ObjectIsNULL(self.cameraController) then
        self.cameraController.positionOffset = offset
    end
end

function CameraPositionOffsetEffect:OnCameraControllerChanged(oldCameraController,
    newCameraController)
    if nil ~= oldCameraController and not Game.GameObjectUtil:ObjectIsNULL(oldCameraController) then
        oldCameraController.positionOffset = self.originOffset
    end
    if nil ~= newCameraController and not Game.GameObjectUtil:ObjectIsNULL(newCameraController) then
        self.originOffset = newCameraController.positionOffset
    end
end
