-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Wedding/EngageDateView.txt

autoImport("EngageDateCell")
EngageDateView = class("EngageDateView", SubView)
local _ViewEnumCheck = WeddingProxy.EngageViewEnum.Check
local _ViewEnumBook = WeddingProxy.EngageViewEnum.Book

function EngageDateView:OnEnter()
    EngageDateView.super.OnEnter(self)
    ServiceWeddingCCmdProxy.Instance:CallReqWeddingDateListCCmd()
end

function EngageDateView:Init()
    self:FindObjs()
    self:AddEvts()
    self:AddViewEvts()
    self:InitShow()
end

function EngageDateView:FindObjs()
    self.gameObject = self:FindGO("DateRoot")
end

function EngageDateView:AddEvts()

end

function EngageDateView:AddViewEvts()
    self:AddListenEvt(ServiceEvent.WeddingCCmdReqWeddingDateListCCmd, self.UpdateView)
end

function EngageDateView:InitShow()
    local container = self:FindGO("Container")
    self.itemWrapHelper = WrapListCtrl.new(container, EngageDateCell, "EngageDateCell",
        WrapListCtrl_Dir.Horizontal)
    self.itemWrapHelper:AddEventListener(MouseEvent.MouseClick, self.ClickDate, self)
end

function EngageDateView:ShowSelf(isShow)
    self.gameObject:SetActive(isShow)
    if not isShow then
        return
    end
    do
        local container = self.container
        if container.viewEnum == _ViewEnumCheck then
            container:UpdateDialog(ZhString.Wedding_EngageCheckDialog)
        elseif container.viewEnum == _ViewEnumBook then
            container:UpdateDialog(ZhString.Wedding_EngageBookDateDialog)
        end
    end
end

function EngageDateView:UpdateView()
    local data = WeddingProxy.Instance:GetDateList()
    if self.container.viewEnum == _ViewEnumBook then
        table.remove(data, 1)
    end
    if data ~= nil then
        self.itemWrapHelper:ResetDatas(data)
    end
end

function EngageDateView:ClickDate(cell)
    local data = cell.data
    if data == nil then
        return
    end
    if WeddingProxy.Instance:IsEngageNeedRefresh(data.timeStamp) then
        MsgManager.ShowMsgByID(9615)
        ServiceWeddingCCmdProxy.Instance:CallReqWeddingDateListCCmd()
    else
        self.curDateData = data.timeStamp
        self.container:SwitchView(false)
    end
end
