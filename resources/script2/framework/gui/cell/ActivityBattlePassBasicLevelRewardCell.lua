-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ActivityBattlePassBasicLevelRewardCell.txt

autoImport("ActivityBattlePassLevelRewardCell")
ActivityBattlePassBasicLevelRewardCell = class("ActivityBattlePassBasicLevelRewardCell",
    ActivityBattlePassLevelRewardCell)

function ActivityBattlePassBasicLevelRewardCell:FindObjs()
    self.levelLabel = self:FindComponent("Level", UILabel)
    self.receivedSp = self:FindGO("get")
    self.locker = self:FindGO("Locker")
    self.getLabel = self:FindGO("GetLabel")
    local basic = self:FindGO("Basic")
    self.basicHolder = self:FindGO("holder", basic)
    self:AddClickEvent(basic,
        function()
            self:HandleClickRewardIcon(self.basicItemCell)
        end)
    self.nameLabel = self:FindComponent("Name", UILabel)
    self.tipData = {}
    self.tipData.funcConfig = {}
    self.buyBtn = self:FindGO("BuyBtn")
    self.buyBtn_Price = self:FindGO("Label", self.buyBtn):GetComponent(UILabel)
    self.buyBtn_Icon = self:FindGO("icon", self.buyBtn):GetComponent(UISprite)
    self.buyBtn_LimitLabel = self:FindGO("LimitLabel", self.buyBtn):GetComponent(UILabel)
    self:AddClickEvent(self.buyBtn,
        function()
            self:PassEvent(UICellEvent.OnCellClicked, self)
        end)
end

function ActivityBattlePassBasicLevelRewardCell:SetData(data)
    self.data = data
    self.level = data.Level
    self.levelLabel.text = "Lv." .. self.level
    local basicRewardItem = data.RewardItems[1]
    if self.basicItemCell then
        local data2 = self.basicItemCell.data
        data2:ResetData(basicRewardItem.itemid, basicRewardItem.itemid)
        data2:SetItemNum(basicRewardItem.num)
        self.basicItemCell:SetData(data2)
    else
        self.basicItemCell = self:SetRewardIcon(basicRewardItem.itemid, basicRewardItem.num,
            self.basicHolder)
    end
    local config = Table_Item[basicRewardItem.itemid]
    self.nameLabel.text = config and config.NameZh or ""
    self:RefreshRecvState(self.level)
end

function ActivityBattlePassBasicLevelRewardCell:RefreshRecvState(level)
    local isBasicReceived = self:GetIsNormalRewardReceived(level)
    local isBasicLocked = self:GetIsNormalRewardLocked(level)
    local isRewardAvailable
    if isBasicLocked then
        isRewardAvailable = false
    else
        isRewardAvailable = not isBasicReceived
    end
    self.receivedSp:SetActive(isBasicReceived or false)
    self.locker:SetActive(isBasicLocked or false)
    self.getLabel:SetActive(isRewardAvailable)
    self.buyBtn:SetActive(false)
    if isBasicReceived then
        self:UpdateBuyInfo()
    end
end
