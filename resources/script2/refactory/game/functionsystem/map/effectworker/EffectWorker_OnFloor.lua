-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Map/EffectWorker/EffectWorker_OnFloor.txt

EffectWorker_OnFloor = class("EffectWorker_OnFloor", ReusableObject)
local Priority = { S = 0, A = 1, B = 2 }

local function GetEffectPriority(creature)
    if creature == Game.Myself then
        return Priority.S
    else
        return Priority.B
    end
end

local function GetEffectPath(paths, creature)
    if paths == nil then
        return nil
    end
    local priority = GetEffectPriority(creature)
    local path, lodLevel = Game.EffectManager:GetEffectPath(paths, priority)
    return path, lodLevel, priority
end

local function _OnEffectCreated(effectHandle, effectWorker)
    if effectWorker then
        effectWorker:OnEffectCreated(effectHandle)
        return
    else
        return
    end
end

function EffectWorker_OnFloor.Create(ID)
    return ReusableObject.Create(EffectWorker_OnFloor, true, ID)
end

function EffectWorker_OnFloor:ctor()
    self.effect = nil
end

function EffectWorker_OnFloor:SetArgs(args, creature)
    if nil ~= self.effect then
        return
    end
    local path, lodLevel, priority = GetEffectPath(self.path, creature)
    if path == nil then
        return
    end
    self.effect = Asset_Effect.PlayAt(path, creature:GetPosition(), _OnEffectCreated, self, nil,
        lodLevel, priority)
end

function EffectWorker_OnFloor:OnEffectCreated(effectHandle)
    effectHandle.enabled = false
    self.effectHandle = effectHandle
end

function EffectWorker_OnFloor:Update(time, deltaTime, creature)

end

function EffectWorker_OnFloor:DoConstruct(asArray, ID)
    local performData = Table_SpEffect[ID].Perform
    self.path = Game.PreprocessEffectPaths(StringUtil.Split(performData.effect, ","))
    self.effect = nil
end

function EffectWorker_OnFloor:DoDeconstruct(asArray)
    if nil == self.effect then
        self.effectHandle = nil
        self.path = nil
        return
    end
    self.effect:RemoveCreatedCallBack()
    if LuaGameObject.ObjectIsNull(self.effectHandle) then
        self.effect:Destroy()
    else
        self.effectHandle.enabled = true
        local animator = self.effect:GetComponent(Animator)
        if nil == animator then
            self.effect:Destroy()
        else
            animator:Play("end")
            Game.AssetManager_Effect:AddAutoDestroyEffect(self.effect)
        end
    end
    self.effect = nil
    self.effectHandle = nil
    self.path = nil
end
