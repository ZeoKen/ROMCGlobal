-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/MultiGeneralHelp.txt

autoImport("BaseTip")
MultiGeneralHelp = class("MultiGeneralHelp", BaseTip)
autoImport("SettingViewToggleCell")

function MultiGeneralHelp:Init()
    self:InitTip()
    local closeBtn = self:FindGO("CloseButton")
    self:AddClickEvent(closeBtn,
        function()
            ((TipsView.Me())):HideCurrent()
            EventManager.Me():DispatchEvent(UICloseEvent.GeneralHelpClose)
        end)
end

function MultiGeneralHelp:InitTip()
    self.content = self:FindComponent("Content", UIRichLabel)
    self.contentLabel = SpriteLabel.new(self.content)
    local toggleGrid = self:FindComponent("ToggleGrid", UIGrid)
    self.toggleCtrl = UIGridListCtrl.new(toggleGrid, SettingViewToggleCell, "SettingViewToggleCell")
    self.toggleCtrl:AddEventListener(MouseEvent.MouseClick, self.ClickToggle, self)
    self.contentScrollView = self:FindComponent("ContentScrollView", UIScrollView)
end

function MultiGeneralHelp:ClickToggle(cell)
    self:SetToggle(cell.indexInList)
end

function MultiGeneralHelp:SetToggle(index)
    self.toggleIndex = index
    local cells = self.toggleCtrl:GetCells()
    for i = 1, #cells do
        cells[i]:SetActive(self.toggleIndex == i)
    end
    if self.datas[index].id == 35290 then
        local timeStr = GvgProxy.Instance:GetGvgTimeStr() or ""
        self.contentLabel:SetText(string.format(self.datas[index].Desc, timeStr))
    else
        self.contentLabel:SetText(self.datas[index].Desc)
    end
    self.contentScrollView:ResetPosition()
end

function MultiGeneralHelp:SetData(datas)
    if datas then
        self.datas = datas
        self.toggleCtrl:ResetDatas(datas)
        self:SetToggle(1)
        return
    else
        return
    end
end

function MultiGeneralHelp:DestroySelf()
    GameObject.Destroy(self.gameObject)
end
