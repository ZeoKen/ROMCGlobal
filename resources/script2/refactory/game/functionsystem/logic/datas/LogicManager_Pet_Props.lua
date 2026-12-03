-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/Datas/LogicManager_Pet_Props.txt

LogicManager_Pet_Props = class("LogicManager_Pet_Props", LogicManager_Npc_Props)

function LogicManager_Pet_Props:ctor()
    LogicManager_Pet_Props.super.ctor(self)
end

function LogicManager_Pet_Props:UpdateHp(ncreature, propName, oldValue, p)
    LogicManager_Pet_Props.super.UpdateHp(self, ncreature, propName, oldValue, p)
    if ncreature.data.ownerID ~= nil and ncreature.data.ownerID == Game.Myself.data.id then
        EventManager.Me():PassEvent(MyselfEvent.Pet_HpChange, ncreature)
    end
end

function LogicManager_Pet_Props:UpdateHiding(ncreature, propName, oldValue, p)
    if p:GetValue() < 1 then
        ncreature:Show()
    else
        ncreature:Hide()
    end
end
