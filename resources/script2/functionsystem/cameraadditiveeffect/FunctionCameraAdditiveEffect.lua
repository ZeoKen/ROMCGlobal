-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/CameraAdditiveEffect/FunctionCameraAdditiveEffect.txt

autoImport("CameraAdditiveEffect")
autoImport("CameraPositionOffsetEffect")
autoImport("CameraAdditiveEffectShake")
FunctionCameraAdditiveEffect = class("FunctionCameraAdditiveEffect")

function FunctionCameraAdditiveEffect.Me()
    if nil == FunctionCameraAdditiveEffect.me then
        FunctionCameraAdditiveEffect.me = FunctionCameraAdditiveEffect.new()
    end
    return FunctionCameraAdditiveEffect.me
end

function FunctionCameraAdditiveEffect.LaunchEffect(effect)
    if nil == effect then
        return
    end
    do
        local cameraController = CameraController.singletonInstance
        if cameraController ~= nil then
            effect:Launch(cameraController)
        end
    end
end

function FunctionCameraAdditiveEffect.ShutdownEffect(effect)
    if nil ~= effect then
        effect:Shutdown()
    end
end

function FunctionCameraAdditiveEffect.EffectRunning(effect)
    local running
    if nil == effect then
        running = false
    else
        running = effect.running
    end
    return running
end

function FunctionCameraAdditiveEffect:ctor()
    self.effects = {}
    for k, v in pairs(CameraAdditiveEffect.Type) do
        self.effects[v] = self
    end
end

function FunctionCameraAdditiveEffect:Reset()
    if nil == self.effects then
        return
    end
    for i = 1, #self.effects do
        local effect = self.effects[i]
        if self ~= effect then
            FunctionCameraAdditiveEffect.ShutdownEffect(effect)
        end
    end
end

function FunctionCameraAdditiveEffect:Shutdown()
    self:Reset()
end

function FunctionCameraAdditiveEffect:GetEffect(effectType)
    local effect = self.effects[effectType]
    if self == effect then
        return nil
    else
        return effect
    end
end

function FunctionCameraAdditiveEffect:SetEffect(effect)
    self.effects[effect.type] = effect
end

function FunctionCameraAdditiveEffect:EffectBussy(effectType)
    local effect = self:GetEffect(effectType)
    if nil == effect then
        return false
    else
        return FunctionCameraAdditiveEffect.EffectRunning(effect)
    end
end

function FunctionCameraAdditiveEffect:StartEffect(effect)
    local effectType = effect.type
    if self:EffectBussy(effectType) then
        return false
    end
    self:SetEffect(effect)
    FunctionCameraAdditiveEffect.LaunchEffect(effect)
    return true
end

function FunctionCameraAdditiveEffect:EndEffect(effect)
    local effectType = effect.type
    local currentEffect = self:GetEffect(effectType)
    if currentEffect == effect then
        FunctionCameraAdditiveEffect.ShutdownEffect(currentEffect)
        return true
    else
        return false
    end
end

function FunctionCameraAdditiveEffect:EndEffectByType(effectType)
    local currentEffect = self:GetEffect(effectType)
    FunctionCameraAdditiveEffect.ShutdownEffect(currentEffect)
end
