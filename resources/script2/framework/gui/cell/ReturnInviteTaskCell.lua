-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ReturnInviteTaskCell.txt

local BaseCell = autoImport("BaseCell")
ReturnInviteTaskCell = class("ReturnInviteTaskCell", BaseCell)

function ReturnInviteTaskCell:Init()
    ReturnInviteTaskCell.super.Init(self)
    self:FindObjs()
end

function ReturnInviteTaskCell:FindObjs()
    self.taskLabel = self:FindGO("TaskLabel"):GetComponent(UILabel)
    self.icon = self:FindGO("Icon"):GetComponent(UISprite)
    self.num = self:FindGO("Num"):GetComponent(UILabel)
    self.finishSymbol = self:FindGO("FinishSymbol")
    self.funcBtn = self:FindGO("FuncBtn")
    self.funcLabel = self:FindGO("FuncLabel", self.funcBtn):GetComponent(UILabel)
    self.gotoBtn = self:FindGO("GotoBtn")
    self.gotoLabel = self:FindGO("Label", self.gotoBtn):GetComponent(UILabel)
    self:AddClickEvent(self.funcBtn,
        function()
            self:OnClickFunc()
        end)
    self:AddClickEvent(self.gotoBtn,
        function()
            self:PassEvent(ReturnActivityEvent.ClickGoBtn, self)
        end)
end

function ReturnInviteTaskCell:SetData(data)
    self.data = data
    self.config = data and ReturnActivityProxy.Instance:GetInviteTaskConfig(data.id) or nil
    self.taskLabel.text = self.config and self.config.Desc or ""
    IconManager:SetItemIconById(ReturnActivityProxy.Instance:GetInviteCoinItemID(true), self.icon)
    self.num.text = tostring(self.config and self.config.ShowReward or 0)
    self.awarded = data and data.awarded == true
    local canClaim
    if data then
        if data.finish == true then
            canClaim = not self.awarded
        else
            canClaim = false
        end
    else
        canClaim = data
    end
    self.canClaim = canClaim
    local canGoto = self.config and self.config.Goto ~= nil and self.config.Goto ~= _EmptyTable
    self.finishSymbol:SetActive(self.awarded)
    local funcBtn = self.funcBtn
    local SetActive = funcBtn.SetActive
    local canClaim2
    if self.awarded then
        canClaim2 = false
    else
        canClaim2 = self.canClaim
    end
    SetActive(funcBtn, canClaim2)
    local gotoBtn = self.gotoBtn
    local SetActive2 = gotoBtn.SetActive
    local ok
    if self.awarded or self.canClaim then
        ok = false
    else
        ok = canGoto
    end
    SetActive2(gotoBtn, ok)
    if self.awarded then
        return
    end
    if self.canClaim then
        self.funcLabel.text = ZhString.AdventureAppendRewardPanel_Reward
    elseif canGoto then
        self.gotoLabel.text = ZhString.WorldMapMenuPopUp_MoveTo
    end
end

function ReturnInviteTaskCell:OnClickFunc()
    if self.canClaim then
        ReturnActivityProxy.Instance:CallInviteAward(ReturnActivityProxy.AWARD_TYPE_TASK,
            self.data.id)
    end
end
