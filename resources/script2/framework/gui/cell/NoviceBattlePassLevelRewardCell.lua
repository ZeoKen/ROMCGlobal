-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/NoviceBattlePassLevelRewardCell.txt

autoImport("BaseCell")
NoviceBattlePassLevelRewardCell = class("NoviceBattlePassLevelRewardCell", BaseCell)

function NoviceBattlePassLevelRewardCell:SetBPType(bPType)
    self.bPType = bPType
end

function NoviceBattlePassLevelRewardCell:GetIsNormalRewardReceived(level)
    if self.bPType == 2 then
        return NoviceBattlePassProxy.Instance:IsNormalReturnRewardReceived(level)
    else
        return NoviceBattlePassProxy.Instance:IsNormalRewardReceived(level)
    end
end

function NoviceBattlePassLevelRewardCell:GetIsNormalRewardLocked(level)
    if self.bPType == 2 then
        return NoviceBattlePassProxy.Instance:IsNormalReturnRewardLocked(level)
    else
        return NoviceBattlePassProxy.Instance:IsNormalRewardLocked(level)
    end
end

function NoviceBattlePassLevelRewardCell:GetIsProRewardReceived(level)
    if self.bPType == 2 then
        return NoviceBattlePassProxy.Instance:IsProReturnRewardReceived(level)
    else
        return NoviceBattlePassProxy.Instance:IsProRewardReceived(level)
    end
end

function NoviceBattlePassLevelRewardCell:GetIsProRewardLocked(level)
    if self.bPType == 2 then
        return NoviceBattlePassProxy.Instance:IsProReturnRewardLocked(level)
    else
        return NoviceBattlePassProxy.Instance:IsProRewardLocked(level)
    end
end

function NoviceBattlePassLevelRewardCell:CallBPTargetRewardCmd(is_all, lv)
    if self.bPType == 2 then
        ServiceNoviceBattlePassProxy.Instance:CallReturnBPTargetRewardCmd(is_all, lv)
        return
    end
    ServiceNoviceBattlePassProxy.Instance:CallNoviceBPTargetRewardCmd(is_all, lv)
end

function NoviceBattlePassLevelRewardCell:Init()
    NoviceBattlePassLevelRewardCell.super.Init(self)
    self:FindObjs()
end

function NoviceBattlePassLevelRewardCell:FindObjs()
    self.bg1 = self:FindGO("BGA")
    self.bg2 = self:FindGO("BGB")
    self.levelLabel = self:FindComponent("Level", UILabel)
    local basic = self:FindGO("Basic")
    self.basicReceivedCheck = self:FindGO("get", basic)
    self.basicLock = self:FindGO("lock", basic)
    self.basicHolder = self:FindGO("holder", basic)
    local advGridGO = self:FindGO("AdvGrid")
    self.advGrid = advGridGO:GetComponent(UIGrid)
    self.adv = self:FindGO("Adv", advGridGO)
    self.advReceivedCheck = self:FindGO("get", self.adv)
    self.advLock = self:FindGO("lock", self.adv)
    self.advHolder = self:FindGO("holder", self.adv)
    self.adv2 = self:FindGO("Adv2", advGridGO)
    self.advReceivedCheck2 = self:FindGO("get", self.adv2)
    self.advLock2 = self:FindGO("lock", self.adv2)
    self.advHolder2 = self:FindGO("holder", self.adv2)
    self.basicMask = self:FindGO("BasicCover")
    self.advMask = self:FindGO("AdvCover")
    self.basicGetBtn = self:FindGO("BasicGetBtn")
    self.advGetBtn = self:FindGO("AdvGetBtn")
    self.advGetBtn:SetActive(false)
    self:AddClickEvent(self.basicGetBtn,
        function()
            self:CallBPTargetRewardCmd(false, self.level)
        end)
    self:AddClickEvent(basic,
        function()
            self:HandleClickRewardIcon(self.basicItemCell)
        end)
    self:AddClickEvent(self.adv,
        function()
            self:HandleClickRewardIcon(self.advItemCell1)
        end)
    self:AddClickEvent(self.adv2,
        function()
            self:HandleClickRewardIcon(self.advItemCell2)
        end)
    self:SetShowType()
    self.tipData = {}
    self.tipData.funcConfig = {}
end

function NoviceBattlePassLevelRewardCell:SetData(data)
    if not data then
        return
    end
    self.level = data.Level
    self.levelLabel.text = string.format(ZhString.GuildFindPage_NeedLv, self.level)
    do
        local basicRewardItem = data.RewardItems[1]
        local proRewardItem1 = data.ProRewardItems[1]
        local proRewardItem2 = data.ProRewardItems[2]
        if self.basicItemCell then
            local data2 = self.basicItemCell.data
            data2:ResetData(basicRewardItem.itemid, basicRewardItem.itemid)
            data2:SetItemNum(basicRewardItem.num)
            self.basicItemCell:SetData(data2)
        else
            self.basicItemCell = self:SetRewardIcon(basicRewardItem, self.basicHolder)
        end
        if self.advItemCell1 then
            local data2 = self.advItemCell1.data
            data2:ResetData(proRewardItem1.itemid, proRewardItem1.itemid)
            data2:SetItemNum(proRewardItem1.num)
            self.advItemCell1:SetData(data2)
        else
            self.advItemCell1 = self:SetRewardIcon(proRewardItem1, self.advHolder)
        end
        if self.advItemCell2 then
            local data2 = self.advItemCell2.data
            data2:ResetData(proRewardItem2.itemid, proRewardItem2.itemid)
            data2:SetItemNum(proRewardItem2.num)
            self.advItemCell2:SetData(data2)
        else
            self.advItemCell2 = self:SetRewardIcon(proRewardItem2, self.advHolder2)
        end
        if not self.advItemCell2 then
            self.adv2:SetActive(false)
        end
        self.advGrid:Reposition()
        self:RefreshRecvState(self.level)
    end
end

function NoviceBattlePassLevelRewardCell:SetRewardIcon(data, holder)
    if data then
        local itemCell = BagItemCell.new(holder)
        itemCell:AddCellClickEvent()
        local itemData = ItemData.new(data.itemid, data.itemid)
        itemData:SetItemNum(data.num)
        itemCell:SetData(itemData)
        return itemCell
    else
        return
    end
end

function NoviceBattlePassLevelRewardCell:SetShowType(type)
    self.showType = type
    if type == 2 then
        self.bg1:SetActive(false)
        self.bg2:SetActive(true)
        self.basicMask:SetActive(false)
        self.advMask:SetActive(false)
    else
        self.bg1:SetActive(true)
        self.bg2:SetActive(false)
    end
end

function NoviceBattlePassLevelRewardCell:RefreshRecvState(level)
    local isBasicReceived = self:GetIsNormalRewardReceived(level)
    local isBasicLocked = self:GetIsNormalRewardLocked(level)
    self.basicReceivedCheck:SetActive(isBasicReceived)
    self.basicLock:SetActive(isBasicLocked)
    local basicMask = self.basicMask
    local SetActive = basicMask.SetActive
    local ok
    if self.showType == 2 then
        ok = false
    else
        ok = isBasicLocked
    end
    SetActive(basicMask, ok)
    local isAdvReceived = self:GetIsProRewardReceived(level)
    local isAdvLocked = self:GetIsProRewardLocked(level)
    self.advReceivedCheck:SetActive(isAdvReceived)
    self.advReceivedCheck2:SetActive(isAdvReceived)
    self.advLock:SetActive(isAdvLocked)
    self.advLock2:SetActive(isAdvLocked)
    local advMask = self.advMask
    local SetActive2 = advMask.SetActive
    local ok2
    if self.showType == 2 then
        ok2 = false
    else
        ok2 = isAdvLocked
    end
    SetActive2(advMask, ok2)
    local basicGetBtn = self.basicGetBtn
    local SetActive3 = basicGetBtn.SetActive
    local ok3
    if isBasicLocked or isBasicReceived then
        if isAdvLocked then
            ok3 = false
        else
            ok3 = not isAdvReceived
        end
    else
        ok3 = true
    end
    SetActive3(basicGetBtn, ok3)
end

function NoviceBattlePassLevelRewardCell:HandleClickRewardIcon(cellCtrl)
    if not cellCtrl or not cellCtrl.data then
        return
    end
    self.tipData.itemdata = cellCtrl.data
    do
        local x, y, z = NGUIUtil.GetUIPositionXYZ(cellCtrl.icon.gameObject)
        if 0 < x then
            self:ShowItemTip(self.tipData, cellCtrl.icon, NGUIUtil.AnchorSide.Left, { -280, 0 })
        else
            self:ShowItemTip(self.tipData, cellCtrl.icon, NGUIUtil.AnchorSide.Right, { 280, 0 })
        end
    end
end
