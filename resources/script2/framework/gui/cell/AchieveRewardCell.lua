-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/AchieveRewardCell.txt

AchieveRewardCell = class("AchieveRewardCell", BaseCell)

function AchieveRewardCell:Init()
    self:FindObjs()
    self:AddEvts()
end

function AchieveRewardCell:FindObjs()
    self.achieveName = self:FindComponent("AchieveName", UILabel)
    self.desc = self:FindComponent("Desc", UILabel)
    self.finishSymbol = self:FindComponent("FinishSymbol", UISprite)
    self.statusLabel = self:FindComponent("StatusLabel", UILabel)
    self.conditionLabel = self:FindComponent("Condition", UILabel)
    self.recvBtn = self:FindGO("RecvBtn")
    self:AddClickEvent(self.recvBtn,
        function()
            xdlog("点击领取", self.data.id)
            ServiceAchieveCmdProxy.Instance:CallGetNpcAchieveRewardAchCmd(self.data.id)
        end)
    self.cellContainer = self:FindGO("CellContainer")
    if self.cellContainer then
        local obj = self:LoadPreferb("cell/ItemCell", self.cellContainer)
        obj.transform.localPosition = LuaGeometry.Const_V3_zero
        self.itemCell = ItemCell.new(obj)
        self.cellContainer:AddComponent(UIDragScrollView)
    end
    self:AddClickEvent(self.cellContainer,
        function()
            local itemData = self.itemCell.data
            if itemData then
                local funcData = {}
                funcData.itemdata = itemData
                self:ShowItemTip(funcData, self.itemCell.icon, NGUIUtil.AnchorSide.Center,
                    { -300, -37 })
            end
        end)
end

function AchieveRewardCell:AddEvts()

end

function AchieveRewardCell:SetData(data)
    self.data = data
    local emptyData = data == nil
    self.gameObject:SetActive(not emptyData)
    if emptyData then
        return
    end
    local staticData = Table_NpcAchieve[data.id]
    if staticData then
        self.achieveName.text = staticData.Title
        local process = data.process
        local maxProcess = staticData.TargetNum
        if maxProcess < process then
            process = maxProcess
        end
        self.desc.text = string.format(staticData.Desc, process)
        local reward = staticData.Reward
        if reward and 0 < #reward then
            local showReward = reward[1]
            local itemid = showReward[1]
            local num = showReward[2]
            local itemData = ItemData.new("Reward", itemid)
            itemData:SetItemNum(num)
            if itemData then
                self.itemCell:SetData(itemData)
            end
        end
    end
    local isFinish = data.finish_time and 0 < data.finish_time
    local isRewardGet = data.reward_get
    local isLock = data.can_get_reward == false
    local gameObject = self.conditionLabel.gameObject
    gameObject:SetActive(isLock and not isRewardGet)
    local gameObject2 = self.desc.gameObject
    local SetActive = gameObject2.SetActive
    local ok
    if isLock then
        ok = isRewardGet
    else
        ok = true
    end
    SetActive(gameObject2, ok)
    if isLock then
        local condition = staticData.Condition
        local type = condition.type
        if type == "prestige" then
            local group = condition.group
            local level = condition.level
            local titleConfig = GameConfig.Prestige and GameConfig.Prestige.PrestigeTitle
            if not titleConfig or not titleConfig[group] then
                self.conditionLabel.text = ZhString.NewbieTechTree_Unenabled
            else
                self.conditionLabel.text = string.format(ZhString.NpcAchieve_Lock_Prestige,
                    titleConfig[group].level_name, level)
            end
        else
            self.conditionLabel.text = ZhString.NewbieTechTree_Unenabled
        end
    end
    self.statusLabel.text = isLock and ZhString.NewbieTechTree_Unenabled
        or ZhString.NpcAchieve_Status_InProcess
    local gameObject3 = self.recvBtn.gameObject
    local SetActive2 = gameObject3.SetActive
    local ok2
    if isFinish then
        if isRewardGet then
            ok2 = false
        else
            ok2 = not isLock
        end
    else
        ok2 = isFinish
    end
    SetActive2(gameObject3, ok2)
    local gameObject4 = self.statusLabel.gameObject
    local SetActive3 = gameObject4.SetActive
    local ok3
    if not isLock or isRewardGet then
        if isFinish then
            ok3 = false
        else
            ok3 = not isRewardGet
        end
    else
        ok3 = true
    end
    SetActive3(gameObject4, ok3)
    local gameObject5 = self.finishSymbol.gameObject
    gameObject5:SetActive(isFinish and isRewardGet)
end
