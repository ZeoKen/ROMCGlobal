-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/MapBoardQuestCell.txt

local BaseCell = autoImport("BaseCell")
MapBoardQuestCell = class("BMLeftChildCell", BaseCell)
autoImport("CommonRewardCell")
local calSize = NGUIMath.CalculateRelativeWidgetBounds

function MapBoardQuestCell:Init()
    self.bg = self:FindGO("QuestInfoBG")
    self.bgSprite = self:FindComponent("QuestInfoBG", UIWidget)
    self.label = self:FindComponent("Label", UILabel)
    self.Img = self:FindComponent("Img", UISprite)
    self.title = self:FindComponent("Title", UILabel)
    self.indexLabel = self:FindComponent("IndexLabel", UILabel)
    self.desc = self:FindComponent("Desc", UIRichLabel)
    self.desc = SpriteLabel.new(self.desc, nil, 20, 20)
    self.line = self:FindGO("Line")
    self.table = self:FindComponent("Table", UITable)
    self.tableGO = self:FindGO("Table")
    self.multiReward = self:FindGO("MultiReward")
    self.describeBtn = self:FindGO("DescribeBtn")
    self.rewardGrid = self:FindComponent("RewardGrid", UIGrid)
    self.rewardCtl = UIGridListCtrl.new(self.rewardGrid, CommonRewardCell, "CommonRewardCell")
    self:SetEvent(self.bg,
        function()
            self:PassEvent(MouseEvent.MouseClick, self)
        end)
    self.showDescription = false
    self:AddClickEvent(self.describeBtn,
        function()
            self:SwitchDescription()
            self.table:Reposition()
            local size = calSize(self.table.transform)
            local height = size.size.y
            self.bgSprite.height = height + 60
            self:PassEvent("MapBoardQuestcell_ClickDescribeBtn", self)
        end)
end

function MapBoardQuestCell:SetData(data)
    if data == nil then
        return
    end
    self.data = data
    self.title.text = data.traceTitle
    self.indexLabel.text = self.indexInList .. "."
    local worldQuestTable = Table_WorldQuest
    if not worldQuestTable or not worldQuestTable[self.data.id] then
        self.describeBtn.gameObject:SetActive(false)
    else
        self.describeBtn.gameObject:SetActive(true)
    end
    local desStr = data:parseTranceInfo()
    if desStr == "" and data.map then
        desStr = Table_Map[data.map].NameZh
    end
    self.desc:SetText(desStr)
    self.multiReward:SetActive(false)
    local rewards = QuestProxy.Instance:GetReplacedRewardByQuestData(data)
    local rewardList = {}
    if data.rewards then
        for i = 1, #data.rewards do
            local single = data.rewards[i]
            if not single then
                break
            end
            local itemData = Table_Item[single.id]
            if itemData then
                itemData.num = single.count
                table.insert(rewardList, itemData)
            else
                redlog("Table_Item中找不到" .. single.id)
            end
        end
        self.rewardCtl:ResetDatas(rewardList)
    elseif not rewards or not (1 < #rewards) then
        if rewards and 0 < #rewards then
            self.line.gameObject:SetActive(true)
            local rewardId = rewards[1]
            if rewardId then
                local items = ItemUtil.GetRewardItemIdsByTeamId(rewardId)
                for i = 1, #items do
                    local item = items[i]
                    local itemData = Table_Item[item.id]
                    if itemData then
                        itemData.num = item.num
                        table.insert(rewardList, itemData)
                    else
                        redlog("Table_Item中找不到" .. item.id)
                    end
                end
                self.rewardCtl:ResetDatas(rewardList)
            else
                redlog("rewardID is nil")
            end
        end
    else
        self.line.gameObject:SetActive(true)
        self.multiReward:SetActive(true)
    end
    self.table:Reposition()
    local size = calSize(self.table.transform)
    local height = size.size.y
    self.bgSprite.height = height + 40
end

function MapBoardQuestCell:setISShowDir(bool)

end

function MapBoardQuestCell:SwitchDescription()
    if self.showDescription then
        local desStr = self.data:parseTranceInfo()
        self.desc:SetText(desStr)
        self.showDescription = false
    else
        local worldQuestTable = Table_WorldQuest
        if not worldQuestTable or not worldQuestTable[self.data.id] then
            redlog("世界任务ID" .. self.data.id .. "在worldquest表格中不存在Describe,请检查")
        else
            local desStr = worldQuestTable[self.data.id].Describe
            self.desc:SetText(desStr)
            self.showDescription = true
        end
    end
end
