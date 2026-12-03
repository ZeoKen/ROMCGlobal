-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/XOView.txt

XOView = class("XOView", BaseView)
XOView.ViewType = UIViewType.DialogLayer

function XOView:Init()
    self:InitUI()
    self:MapEvent()
end

function XOView:InitUI()
    self.title = self:FindComponent("Title", UILabel)
    self.content = self:FindComponent("Content", UILabel)
    self:AddButtonEvent("CancleButton",
        function(go)
            if self.guid and self.interid then
                FunctionXO.Me():Answer(self.npcid, self.guid, self.interid, self.questid, 1)
            end
            self:CloseSelf()
        end)
    self:AddButtonEvent("ConformButton",
        function(go)
            if self.guid and self.interid then
                FunctionXO.Me():Answer(self.npcid, self.guid, self.interid, self.questid, 2)
            end
            self:CloseSelf()
        end)
end

function XOView:MapEvent()
    self:AddListenEvt(SceneUserEvent.SceneRemoveRoles, self.HandleRemoveRoles)
end

function XOView:HandleRemoveRoles(note)
    if not self.npcinfo then
        return
    end
    local playerids = note.body
    if not playerids then
        return
    end
    for _, playerid in pairs(playerids) do
        if playerid == self.npcinfo.data.id then
            self:CloseSelf()
        end
    end
end

function XOView:OnEnter()
    XOView.super.OnEnter(self)
    local viewdata = self.viewdata.viewdata
    self.guid = viewdata and viewdata.guid
    self.interid = viewdata and viewdata.interid
    self.npcid = viewdata and viewdata.npcid
    self.questid = viewdata and viewdata.questid
    FunctionSystem.InterruptMyselfAll()
    if self.interid then
        local xoData = Table_xo and Table_xo[self.interid]
        self.title.text = xoData.Title
        self.content.text = xoData.Context
    end
    if not self.npcid then
        return
    end
    do
        local npc = NSceneNpcProxy.Instance:Find(self.npcid)
        if not npc then
            return
        end
        local npcRootTrans = npc.assetRole.completeTransform
        local viewPort = CameraConfig.NPC_Dialog_ViewPort
        if type(self.camera) == "number" then
            viewPort = Vector3(viewPort.x, viewPort.y, self.camera)
        end
        local duration = CameraConfig.NPC_Dialog_DURATION
        self:CameraFocusOnNpc(npcRootTrans, viewPort, duration)
    end
end

function XOView:OnExit()
    XOView.super.OnExit(self)
    self.guid = nil
    self.interid = nil
    self.npcid = nil
    self:CameraReset()
end
