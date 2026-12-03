-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/UIAchievementPopupTipView.txt

UIAchievementPopupTipView = class("UIAchievementPopupTipView", BaseView)
local processFormat = {
    [1] = { formatStr = "%%s/%d+", minusStart = 3 },
    [2] = { formatStr = "%%s%%%%/%d+", minusStart = 5 },
    [3] = { formatStr = "%+%%s/%+%d+", minusStart = 4 },
    [4] = { formatStr = "%+%%s%%%%/%+%d+", minusStart = 7 }
}

function UIAchievementPopupTipView:ctor()

end

function UIAchievementPopupTipView:Init()
    if self.uiWidget ~= nil then
        self.uiWidget.alpha = 0
    end
end

function UIAchievementPopupTipView:SetGameObject(game_object)
    self.gameObject = game_object
end

function UIAchievementPopupTipView:GetGameObjects()
    self.uiWidget = self.gameObject:GetComponent(UIWidget)
    local tempGO = self:FindGO("Icon", self.gameObject)
    self.goIcon = self:FindGO("Icon", tempGO)
    self.spIcon = self.goIcon:GetComponent(UISprite)
    self.goName = self:FindGO("Name", self.gameObject)
    self.labName = self.goName:GetComponent(UILabel)
    self.goDetail = self:FindGO("Detail", self.gameObject)
    self.labDetail = self.goDetail:GetComponent(UILabel)
    self.goButtonClose = self:FindGO("BTN_Close", self.gameObject)
    self.goReward = self:FindGO("Reward", self.gameObject)
    self.spReward1 = self:FindGO("1", self.goReward):GetComponent(UISprite)
    self.spReward2 = self:FindGO("2", self.goReward):GetComponent(UISprite)
    self.spReward3 = self:FindGO("3", self.goReward):GetComponent(UISprite)
    self.tabSpReward = {}
    table.insert(self.tabSpReward, self.spReward1)
    table.insert(self.tabSpReward, self.spReward2)
    table.insert(self.tabSpReward, self.spReward3)
    local l_sprCompleteIcon = self:FindComponent("CompleteIcon", UISprite)
    IconManager:SetArtFontIcon("Rewardtask_txt_1", l_sprCompleteIcon)
end

function UIAchievementPopupTipView:SetAchievementConfID(achievement_conf_id)
    self.achievementConfID = achievement_conf_id
end

function UIAchievementPopupTipView:GetModelSet()
    self.achievementConf = Table_Achievement[self.achievementConfID]
end

function UIAchievementPopupTipView:LoadView()
    if self.spIcon ~= nil then
        local atlasGroupName = self.achievementConf.Atlas
        if atlasGroupName ~= nil and 0 < string.len(atlasGroupName) then
            local spriteName = self.achievementConf.Icon
            if spriteName ~= nil and 0 < string.len(spriteName) then
                IconManager:SetIconByType(spriteName, self.spIcon, atlasGroupName)
                self.spIcon:MakePixelPerfect()
                self.spIcon.gameObject.transform.localScale = LuaGeometry.GetTempVector3(0.8, 0.8,
                    0.8)
            end
        end
    end
    self.labName.text = self.achievementConf.Name
    local combination = self.achievementConf.combination
    local strProcessedDetail = OverSea.LangManager.Instance():GetLangByKey(combination)
    local fit = false
    local start, over = nil
    for i = 1, #processFormat do
        start, over = string.find(strProcessedDetail, processFormat[i].formatStr)
        if not (not start or not over) then
            local totalNum = tonumber(string.sub(strProcessedDetail,
                start + processFormat[i].minusStart, over))
            if totalNum then
                fit = true
                strProcessedDetail = string.format(strProcessedDetail, totalNum)
                break
            end
        end
    end
    if not fit then
        strProcessedDetail = string.gsub(strProcessedDetail, "/", "")
        strProcessedDetail = string.gsub(strProcessedDetail, "%%s", "")
    end
    self.labDetail.text = strProcessedDetail
    local rewards = self.achievementConf.RewardItems
    self.spReward1.atlas = nil
    self.spReward2.atlas = nil
    self.spReward3.atlas = nil
    for i = 1, #rewards do
        local spReward = self.tabSpReward[i]
        local reward = rewards[i]
        local itemConfID = reward[1]
        local itemConf = Table_Item[itemConfID]
        local itemType = itemConf.Type
        if itemType == 10 then
            local ui1Atlas = RO.AtlasMap.GetAtlas("NewUI1")
            spReward.atlas = ui1Atlas
            spReward.spriteName = "Adventure_icon_badge"
            spReward.width = 28
            spReward.height = 36
        else
            IconManager:SetItemIcon(itemConf.Icon, spReward)
            spReward.width = 30
            spReward.height = 30
        end
    end
end

function UIAchievementPopupTipView:Show(achievement_conf_id)
    self:SetAchievementConfID(achievement_conf_id)
    self:GetModelSet()
    self:LoadView()
    if self.timer == nil then
        self.timer = TimeTickManager.Me():CreateTick(0, 100, self.OnTick, self, 1)
    end
    self.timer:StartTick()
    self.fadeInFlag = true
    self.showFlag = false
    self.fadeOutFlag = false
end

function UIAchievementPopupTipView:SetOnComplete(on_complete)
    self.onComplete = on_complete
end

function UIAchievementPopupTipView:ShowStraightly()
    self.uiWidget.alpha = 1
end

function UIAchievementPopupTipView:StopShow()
    local ta = self.gameObject:GetComponent(TweenAlpha)
    ta.value = 0
    if ta ~= nil then
        ta.enabled = false
    end
    self.fadeInFlag = false
    self.showFlag = false
    self.fadeOutFlag = false
end

function UIAchievementPopupTipView:OnTick()
    if self.fadeInFlag then
        local fadeInDuration = 1
        local originAlpha = 0
        local destinationAlpla = 1
        self.uiWidget.alpha = originAlpha
        local ta = TweenAlpha.Begin(self.gameObject, fadeInDuration, destinationAlpla)
        ta:SetOnFinished(function()
            self.showFlag = true
        end)
        self.fadeInFlag = false
    elseif self.showFlag then
        local showDuration = 3
        local destinationAlpla = 1
        local ta = TweenAlpha.Begin(self.gameObject, showDuration, destinationAlpla)
        ta:SetOnFinished(function()
            self.fadeOutFlag = true
        end)
        self.showFlag = false
    elseif self.fadeOutFlag then
        local fadeOutDuration = 1
        local destinationAlpla = 0
        local ta = TweenAlpha.Begin(self.gameObject, fadeOutDuration, destinationAlpla)
        ta:SetOnFinished(function()
            if self.onComplete ~= nil then
                self.onComplete()
            end
        end)
        self.fadeOutFlag = false
        self.timer:StopTick()
    end
end

function UIAchievementPopupTipView:RegisterClickEvent()
    self:AddClickEvent(self.goButtonClose,
        function(go)
            if Game.MapManager:Previewing() then
                return
            end
            self:OnButtonCloseClick()
        end)
    self:AddClickEvent(self.gameObject,
        function()
            if Game.MapManager:Previewing() then
                return
            end
            self:OnViewClick()
        end)
end

function UIAchievementPopupTipView:OnButtonCloseClick()
    UIViewAchievementPopupTip.Instance:StopShowAchievementPopupTip()
    UIViewAchievementPopupTip.Instance:ShowTopAchievementPopupTip()
end

function UIAchievementPopupTipView:OnViewClick()
    UIViewAchievementPopupTip.Instance:StopShowAchievementPopupTip()
    UIViewAchievementPopupTip.Instance:OpenAchievementDetailUI(self.achievementConfID)
end
