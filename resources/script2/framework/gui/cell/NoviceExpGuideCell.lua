-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/NoviceExpGuideCell.txt

local baseCell = autoImport("BaseCell")
NoviceExpGuideCell = reusableClass("NoviceExpGuideCell", baseCell)
local tempVector3 = LuaVector3.Zero()

function NoviceExpGuideCell:Init()
    self:FindObjs()
end

function NoviceExpGuideCell:FindObjs()
    self.icon = self:FindGO("Icon"):GetComponent(UISprite)
    self.name = self:FindGO("Name"):GetComponent(UILabel)
    self.desc = self:FindGO("Desc"):GetComponent(UIRichLabel)
    self.desc = SpriteLabel.new(self.desc, nil, 20, 20, true)
    self.goToBtn = self:FindGO("GoToBtn")
    self.finishSymbol = self:FindGO("FinishSymbol")
    self:AddClickEvent(self.goToBtn,
        function()
            self:PassEvent(MouseEvent.MouseClick, self)
        end)
end

function NoviceExpGuideCell:SetData(data)
    self.data = data
    self.name.text = data.Text
    local descStr = data.Desc
    if descStr then
        self.desc:SetText(descStr)
        self.desc:SetText(descStr)
    end
    local iconName = data.Icon
    if iconName and not IconManager:SetItemIcon(iconName, self.icon) then
        IconManager:SetUIIcon(iconName, self.icon)
    end
    local hasShortcut = data.Shortcutpower
    if not hasShortcut then
        self.goToBtn:SetActive(hasShortcut)
        self:RefreshStatus()
        return
    end
    hasShortcut = next(data.Shortcutpower) ~= nil
    self.goToBtn:SetActive(hasShortcut)
    self:RefreshStatus()
end

function NoviceExpGuideCell:SetStatus(bool)
    xdlog("SetStatus", bool, self.name.text)
    self.finishSymbol:SetActive(bool)
    self.isFinish = bool
end

function NoviceExpGuideCell:RefreshStatus()
    local params = self.data and self.data.Params
    local completeType = self.data and self.data.complete_con
    if completeType == "BattleTime" then
        self:SetStatus(false)
        return
    end
    if completeType == "Quest" then
        do
            local list = QuestProxy.Instance:getValidAcceptQuestList()
            if not list or #list == 0 then
                self:SetStatus(true)
            else
                self:SetStatus(false)
            end
        end
        return
    end
    if completeType == "Wanted" then
        do
            local finishCount = 0
            local questListData = QuestProxy.Instance:getWantedQuest()
            for i = 1, #questListData do
                local single = questListData[i]:getQuestListType()
                if single == SceneQuest_pb.EQUESTLIST_SUBMIT then
                    finishCount = finishCount + 1
                end
            end
            local maxCount = QuestProxy.Instance:getMaxWanted()
            xdlog("委托进度", finishCount, maxCount)
            self:SetStatus(maxCount <= finishCount)
        end
        return
    end
    if completeType ~= "WorldQuest" then
        self:SetStatus(false)
        return
    end
    local mapid = params and params.mapid or 149
    do
        local worldQuestGroup = Game.MapManager:GetWorldQuestGroupByMapID(mapid)
        if not worldQuestGroup then
            redlog("当前地图不在冒险任务组内")
            return
        end
        local curProcess = QuestProxy.Instance:GetWorldCount(worldQuestGroup)
        xdlog("当前组的进度", worldQuestGroup, curProcess)
        self:SetStatus(4 <= curProcess)
    end
end
