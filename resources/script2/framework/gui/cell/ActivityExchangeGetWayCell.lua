-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ActivityExchangeGetWayCell.txt

ActivityExchangeGetWayCell = class("ActivityExchangeGetWayCell", BaseCell)

function ActivityExchangeGetWayCell:Init()
    self:FindObjs()
end

function ActivityExchangeGetWayCell:FindObjs()
    self.bg = self.gameObject:GetComponent(UIMultiSprite)
    self.descLabel = self:FindComponent("Desc", UILabel)
    self.icon = self:FindComponent("Icon", UISprite)
    self.gotoBtn = self:FindGO("GotoBtn")
    self:AddClickEvent(self.gotoBtn,
        function()
            self:OnGotoBtnClick()
        end)
end

function ActivityExchangeGetWayCell:SetData(data)
    self.data = data
    if not data then
        return
    end
    self.descLabel.text = data:GetDesc()
    IconManager:SetItemIconById(data.itemID, self.icon)
    do
        local config = Table_AddWay[self.data.addWayID]
        local state = config and config.GotoMode and config.GotoMode[1] and true or false
        self:SetState(state)
    end
end

function ActivityExchangeGetWayCell:OnGotoBtnClick()
    if not self.data then
        return
    end
    do
        local config = Table_AddWay[self.data.addWayID]
        if not config then
            return
        end
        local go = config.GotoMode and config.GotoMode[1]
        FuncShortCutFunc.Me():CallByID(go)
    end
end

function ActivityExchangeGetWayCell:SetState(state)
    self.bg.CurrentState = state and 0 or 1
    self.gotoBtn:SetActive(state)
end
