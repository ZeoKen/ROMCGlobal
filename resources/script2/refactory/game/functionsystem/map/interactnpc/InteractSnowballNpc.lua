-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Map/InteractNpc/InteractSnowballNpc.txt

InteractSnowballNpc = class("InteractSnowballNpc", InteractNpc)

function InteractSnowballNpc.Create(data, id)
    local args = InteractBase.GetArgs(data, id)
    return ReusableObject.Create(InteractSnowballNpc, false, args)
end

function InteractSnowballNpc:Update(time, deltaTime)
    if self.myselfCharid == nil then
        if Game.InteractNpcManager:IsMyselfOnNpc() then
            return false
        else
            return InteractSnowballNpc.super.Update(self, time, deltaTime)
        end
    end
    if time < self.nextUpdateTime then
        return self.isInTrigger
    end
    self.nextUpdateTime = time + 1
    local npc = self:GetNpc()
    local isInTrigger
    if npc == nil then
        isInTrigger = false
    else
        isInTrigger = self:CheckPosition(npc)
    end
    self.isInTrigger = isInTrigger
    return self.isInTrigger
end

function InteractSnowballNpc:RequestGetOn(cpid, charid)
    if charid == Game.Myself.data.id then
        self.myselfCharid = charid
    end
end

function InteractSnowballNpc:RequestGetOff(charid)
    if charid ~= self.myselfCharid then
        return
    end
    self.myselfCharid = nil
    do
        local npc = self:GetNpc()
        local isInTrigger
        if npc == nil then
            isInTrigger = false
        else
            isInTrigger = self:CheckPosition(npc)
        end
        GameFacade.Instance:sendNotification(InteractNpcEvent.MyselfTriggerChange, isInTrigger)
    end
end

function InteractSnowballNpc:TryNotifyGetOn()
    if self.myselfCharid == nil then
        ServiceInteractCmdProxy.Instance:CallConfirmMountInterCmd(self.id)
    else
        ServiceInteractCmdProxy.Instance:CallCancelMountInterCmd(self.id)
    end
    return true
end

function InteractSnowballNpc:TryNotifyGetOff()
    return false
end

function InteractSnowballNpc:IsNotifyChange()
    return true
end

function InteractSnowballNpc:ShouldChangeMyselfOnOff()
    return true
end

function InteractSnowballNpc:DoDeconstruct(asArray)
    self.myselfCharid = nil
    InteractSnowballNpc.super.DoDeconstruct(self, asArray)
end
