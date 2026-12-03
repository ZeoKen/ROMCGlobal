-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ReturnInviteReturnerTaskCell.txt

local BaseCell = autoImport("BaseCell")
ReturnInviteReturnerTaskCell = class("ReturnInviteReturnerTaskCell", BaseCell)
autoImport("ReturnInviteReturnerTaskRewardCell")

function ReturnInviteReturnerTaskCell:Init()
    ReturnInviteReturnerTaskCell.super.Init(self)
    self:FindObjs()
end

function ReturnInviteReturnerTaskCell:FindObjs()
    self.taskLabel = self:FindGO("TaskLabel"):GetComponent(UILabel)
    self.finishSymbol = self:FindGO("FinishSymbol")
    self.itemGrid = self:FindGO("ItemGrid"):GetComponent(UIGrid)
    self.itemGridCtrl = UIGridListCtrl.new(self.itemGrid, ReturnInviteReturnerTaskRewardCell,
        "ReturnInviteReturnerTaskRewardCell")
    self.itemGridCtrl:AddEventListener(ReturnActivityEvent.ClickTaskReward,
        self.HandleClickTaskReward, self)
    self.processInfo = self:FindGO("ProcessInfo")
    self.processLabel = self:FindGO("ProcessLabel", self.processInfo):GetComponent(UILabel)
    self.processSlider = self:FindGO("Slider", self.processInfo):GetComponent(UISlider)
    self.funcBtn = self:FindGO("FuncBtn", self.processInfo)
    self.funcBtnLabel = self:FindGO("Label", self.funcBtn):GetComponent(UILabel)
    self.gotoBtn = self:FindGO("GotoBtn", self.processInfo)
    self.gotoBtnLabel = self:FindGO("Label", self.gotoBtn):GetComponent(UILabel)
    self:AddClickEvent(self.funcBtn,
        function()
            if self.rewardReady then
                ReturnActivityProxy.Instance:CallInviteTaskAward(self.id)
            end
        end)
    self:AddClickEvent(self.gotoBtn,
        function()
            self:PassEvent(ReturnActivityEvent.ClickGoBtn, self)
        end)
end

function ReturnInviteReturnerTaskCell:SetData(data)
    self.data = data
    self.id = data.id
    self.config = ReturnActivityProxy.Instance:GetInviteTaskConfig(self.id)
    self.taskLabel.text = self.config and self.config.Desc or ""
    local rewards = self.config
        and ReturnActivityProxy.Instance:GetInviteRewardItems(self.config.Reward)
    local datas = {}
    local num = 1
    local value = rewards or {}
    for i = num, #value do
        local reward = rewards[i]
        reward.itemData:SetItemNum(reward.num)
        datas[i] = reward.itemData
    end
    self.itemGridCtrl:ResetDatas(datas)
    self.awarded = data.awarded == true
    if self.awarded then
        self.processInfo:SetActive(false)
        self.finishSymbol:SetActive(true)
        return
    end
    self.processInfo:SetActive(true)
    self.finishSymbol:SetActive(false)
    local curProcess = data.process or 0
    local maxProcess = data.goal or 0
    if maxProcess <= 0 then
        maxProcess = 1
    end
    self.processLabel.text = curProcess .. "/" .. maxProcess
    self.processSlider.value = curProcess / maxProcess
    self.rewardReady = data.finish == true
    local canGoto = self.config and self.config.Goto and self.config.Goto ~= _EmptyTable
    self.funcBtn:SetActive(self.rewardReady)
    local gotoBtn = self.gotoBtn
    local SetActive = gotoBtn.SetActive
    local ok
    if self.rewardReady then
        ok = false
    else
        ok = canGoto
    end
    SetActive(gotoBtn, ok)
    if self.rewardReady then
        self.funcBtnLabel.text = ZhString.AdventureAppendRewardPanel_Reward
    elseif canGoto then
        self.gotoBtnLabel.text = ZhString.WorldMapMenuPopUp_MoveTo
    end
end

function ReturnInviteReturnerTaskCell:HandleClickTaskReward(cellCtrl)
    self:PassEvent(ReturnActivityEvent.ClickTaskReward, cellCtrl)
end
