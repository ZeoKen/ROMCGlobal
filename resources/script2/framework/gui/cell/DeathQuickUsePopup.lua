-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/DeathQuickUsePopup.txt

DeathQuickUsePopup = class("DeathQuickUsePopup", QuickUsePopupFuncCell)

function DeathQuickUsePopup:Init()
    DeathQuickUsePopup.super.Init(self)
end

function DeathQuickUsePopup:TryClose()
    DeathQuickUsePopup.super.Hide(self)
    redlog("try hide")
end

function DeathQuickUsePopup:ItemClick()
    local data = self.data
    if not data then
        self:TryClose()
        return
    end
    local itemTarget = data.staticData.ItemTarget
    local itemid = data.staticData.id
    if not itemTarget or not itemTarget.type then
        ServiceNUserProxy.Instance:CallRelive(SceneUser2_pb.ERELIVETYPE_LIMIT_ITEM, itemid)
        self:TryClose()
        return
    end
    local realTarget = Game.Myself:GetLockTarget()
    if not realTarget then
        MsgManager.ShowMsgByIDTable(710)
        return
    end
    local creatureType = realTarget:GetCreatureType()
    if Creature_Type.Player == creatureType and not data:CanUseForTarget(ItemTarget_Type.Player) then
        MsgManager.ShowMsgByIDTable(711)
        return
    end
    if Creature_Type.Npc ~= creatureType then
        ServiceNUserProxy.Instance:CallRelive(SceneUser2_pb.ERELIVETYPE_LIMIT_ITEM, itemid)
        self:TryClose()
        return
    end
    if realTarget.data:IsNpc()
        and not data:CanUseForTarget(ItemTarget_Type.Npc, realTarget.data:GetStaticID()) then
        MsgManager.ShowMsgByIDTable(711)
        return
    end
    if not realTarget.data:IsMonster() or data:CanUseForTarget(ItemTarget_Type.Monster) then
        ServiceNUserProxy.Instance:CallRelive(SceneUser2_pb.ERELIVETYPE_LIMIT_ITEM, itemid)
        self:TryClose()
        return
    end
    MsgManager.ShowMsgByIDTable(711)
end
