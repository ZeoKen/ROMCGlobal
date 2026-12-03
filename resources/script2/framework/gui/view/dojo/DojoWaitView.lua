-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Dojo/DojoWaitView.txt

autoImport("ListCtrl")
autoImport("CarrierWaitListCell")
DojoWaitView = class("DojoWaitView", ContainerView)
DojoWaitView.ViewType = UIViewType.PopUpLayer

function DojoWaitView:Init()
    self.waitCell = self:LoadPreferb("cell/WaitCell", self.gameObject)
    self.waitCell.transform.localPosition = LuaGeometry.GetTempVector3()
    self:FindObjs()
    self:AddBtnEvents()
    self:AddViewEvts()
    self:InitShow()
end

function DojoWaitView:FindObjs()
    self.startBtn = self:FindGO("StartBtn")
    self.cancelBtn = self:FindGO("CancelBtn")
    self.waitGrid = self:FindGO("WaitList"):GetComponent(UIGrid)
    self.waitList = ListCtrl.new(self.waitGrid, CarrierWaitListCell, "CarrierWaitListCell")
end

function DojoWaitView:AddBtnEvents()
    self:AddClickEvent(self.startBtn,
        function(go)
            local dojoRaid = Table_Guild_Dojo[self.dojoid] and Table_Guild_Dojo[self.dojoid].Raid
            if not dojoRaid or not TeamProxy.Instance:ForbiddenByRaidID(dojoRaid) then
                ServiceDojoProxy.Instance:CallEnterDojo(self.dojoid, Game.Myself.data.id)
                self:sendNotification(DojoEvent.EnterSuccess)
                self:CloseSelf()
                return
            end
            MsgManager.ShowMsgByID(42042)
        end)
    self:AddClickEvent(self.cancelBtn,
        function(go)
            ServiceDojoProxy.Instance:CallDojoSponsorCmd(self.dojoid, true)
            self:CloseSelf()
        end)
end

function DojoWaitView:AddViewEvts()
    self:AddListenEvt(ServiceEvent.DojoDojoReplyCmd, self.MemberAgree)
    self:AddListenEvt(DojoEvent.EnterSuccess, self.CloseSelf)
end

function DojoWaitView:InitShow()
    if self.viewdata.viewdata then
        self.dojoid = self.viewdata.viewdata
    end
    self:UpdateWait()
end

function DojoWaitView:UpdateWait()
    local members = DojoProxy.Instance:GetWaitData()
    self.waitList:ResetDatas(members)
end

function DojoWaitView:MemberAgree(note)
    local member = note.body
    local agree = true
    if member.eReply == Dojo_pb.EDOJOREPLY_DISAGREE then
        agree = false
    end
    local cells = self.waitList:GetCells()
    for i = 1, #cells do
        if cells[i].data.id == member.userid then
            cells[i]:Agree(agree)
            break
        end
    end
end
