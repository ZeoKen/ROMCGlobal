-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Home/HomeScorePage.txt

autoImport("HomeScoreCombineCell")
autoImport("WrapTagListCtrl")
HomeScorePage = class("HomeScorePage", SubView)

function HomeScorePage:Init()
    self:InitTagDatas()
    self:InitUI()
    self:AddEvts()
    self:AddViewEvts()
    self:InitView()
end

function HomeScorePage:InitTagDatas()
    self.tagDatasByHouseType = {
        [HomeProxy.HouseType.Home] = {
            { id = HomeProxy.HouseType.Home, name = ZhString.Home_IndoorScore, dataList = {} },
            { id = HomeProxy.HouseType.Garden, name = ZhString.Home_OutdoorScore, dataList = {} },
            { id = 10086, name = ZhString.Home_FurnitureSetScore, dataList = {} }
        },
        [HomeProxy.HouseType.Snow] = {
            { id = HomeProxy.HouseType.Snow, name = ZhString.Home_AllFurniture, dataList = {} }
        }
    }
end

function HomeScorePage:InitUI()
    self.gameObject = self:FindGO("HomeScorePage")
    self.labTotalScore = self:FindComponent("labTotalScore", UILabel)
    self.noneTip = self:FindGO("NoneTip")
    self.listHomeScores = WrapTagListCtrl.new(self:FindGO("ScoreWrap"), HomeScoreCombineCell,
        "HomeScoreCombineCell", WrapListCtrl_Dir.Vertical)
    self.listHomeScores:SetColNum(2)
end

function HomeScorePage:AddEvts()
    self:AddClickEvent(self:FindGO("BtnUseScore"),
        function(go)

        end)
    self:AddClickEvent(self:FindGO("BtnHelp"),
        function(go)
            self:ClickHelp()
        end)
end

function HomeScorePage:AddViewEvts()
    self:AddListenEvt(ServiceEvent.HomeCmdOptUpdateHomeCmd, self.UpdateHomeScores)
end

function HomeScorePage:InitView()
    self.curTagDatas = self:GetTagDatasByHouseType(self.houseType)
    self.listHomeScores:SetTagList(self.curTagDatas, self.GetFurnitureDatasByTag, self)
    self.listHomeScores:AddEventListener(MouseEvent.MouseClick, self.ClickScoreCell, self)
    self.itemDataCache = {}
end

function HomeScorePage:ClickHelp()
    local helpData = Table_Help[PanelConfig.HomeScorePage.id]
    self:OpenHelpView(helpData)
end

function HomeScorePage:UpdateHomeScores()
    local myHouseData = HomeProxy.__RealInstance:GetMyHouseData(self.houseType)
    if not myHouseData then
        redlog("Cannot Find My House Data!")
        return
    end
    self:GenerateHomeScoreList_Client()
    self.labTotalScore.text = myHouseData.score
    self.listHomeScores:UpdateList(true)
    self.noneTip:SetActive(#self.listHomeScores.datas < 1)
end

function HomeScorePage:GenerateHomeScoreList_Client()
    if self.houseType == HomeProxy.HouseType.Snow then
        local table = ReusableTable.CreateTable()
        local snowInvalidMap = ReusableTable.CreateTable()
        HomeProxy.Instance:GenerateSingleHouseScoreMap_Client(HomeProxy.HouseType.Snow, table,
            snowInvalidMap)
        local tagData = self:GetTagDataById(self.curTagDatas, HomeProxy.HouseType.Snow)
        if tagData then
            self:ProcessSingleTagData(tagData, table, snowInvalidMap)
        end
        ReusableTable.DestroyAndClearTable(table)
        ReusableTable.DestroyAndClearTable(snowInvalidMap)
        return
    end
    local table = ReusableTable.CreateTable()
    local homeInvalidMap = ReusableTable.CreateTable()
    local table2 = ReusableTable.CreateTable()
    local gardenInvalidMap = ReusableTable.CreateTable()
    HomeProxy.Instance:GenerateSingleHouseScoreMap_Client(HomeProxy.HouseType.Home, table,
        homeInvalidMap)
    HomeProxy.Instance:GenerateSingleHouseScoreMap_Client(HomeProxy.HouseType.Garden, table2,
        gardenInvalidMap)
    self:ProcessSingleScoreMap(table2, table)
    self:ProcessSingleScoreMap(table, table2)
    self:ProcessSingleInvalidMap(gardenInvalidMap, table, homeInvalidMap)
    self:ProcessSingleInvalidMap(homeInvalidMap, table2, gardenInvalidMap)
    local homeTagData = self:GetTagDataById(self.curTagDatas, HomeProxy.HouseType.Home)
    local gardenTagData = self:GetTagDataById(self.curTagDatas, HomeProxy.HouseType.Garden)
    if homeTagData then
        self:ProcessSingleTagData(homeTagData, table, homeInvalidMap)
    end
    if gardenTagData then
        self:ProcessSingleTagData(gardenTagData, table2, gardenInvalidMap)
    end
    ReusableTable.DestroyAndClearTable(table)
    ReusableTable.DestroyAndClearTable(homeInvalidMap)
    ReusableTable.DestroyAndClearTable(table2)
    ReusableTable.DestroyAndClearTable(gardenInvalidMap)
end

function HomeScorePage:ProcessSingleScoreMap(scoreMap, compareMap)
    local compareData = nil
    for typeID, furnitureSData in pairs(scoreMap) do
        compareData = compareMap[typeID]
        if compareData and compareData.HomeScore >= furnitureSData.HomeScore then
            scoreMap[typeID] = nil
        end
    end
end

function HomeScorePage:ProcessSingleInvalidMap(invalidMap, compareMap1, compareMap2)
    local compareData = nil
    for typeID, furnitureSData in pairs(invalidMap) do
        compareData = compareMap1[typeID]
        if not compareData or not (compareData.HomeScore >= furnitureSData.HomeScore) then
            compareData = compareMap2[typeID]
            if compareData and compareData.HomeScore >= furnitureSData.HomeScore then
                invalidMap[typeID] = nil
            end
        else
            invalidMap[typeID] = nil
        end
    end
end

function HomeScorePage:ProcessSingleTagData(tagData, scoreMap, invalidMap)
    self:ClearListInvalidSign(tagData.dataList)
    TableUtility.ArrayClear(tagData.dataList)
    tagData.totalScore = 0
    tagData.invalidScore = 0
    for typeID, furnitureSData in pairs(scoreMap) do
        furnitureSData.IsInvalidInHomeScorePage = false
        tagData.dataList[#tagData.dataList + 1] = furnitureSData
        tagData.totalScore = tagData.totalScore + furnitureSData.HomeScore
    end
    for typeID, furnitureSData in pairs(invalidMap) do
        furnitureSData.IsInvalidInHomeScorePage = true
        tagData.dataList[#tagData.dataList + 1] = furnitureSData
        tagData.invalidScore = tagData.invalidScore + furnitureSData.HomeScore
    end
end

function HomeScorePage:GetFurnitureDatasByTag(tagData)
    return tagData.dataList
end

function HomeScorePage:ClickScoreCell(cell)
    local itemData = self.itemDataCache[cell.staticID]
    if not itemData then
        itemData = ItemData.new("BPFurnitureItem", cell.staticID)
        self.itemDataCache[cell.staticID] = itemData
    end
    local tab = ReusableTable.CreateTable()
    tab.itemdata = itemData
    self:ShowItemTip(tab, cell.sprHeadIcon, NGUIUtil.AnchorSide.Right, { 200, -220 })
    ReusableTable.DestroyAndClearTable(tab)
end

function HomeScorePage:OnSwitch(isOpen, houseType)
    self.houseType = houseType
    self.curTagDatas = self:GetTagDatasByHouseType(self.houseType)
    self.listHomeScores:SetTagList(self.curTagDatas, self.GetFurnitureDatasByTag, self)
    self:UpdateHomeScores()
    self.listHomeScores:UpdateList(true)
    self.noneTip:SetActive(#self.listHomeScores.datas < 1)
end

function HomeScorePage:OnEnter()
    HomeScorePage.super.OnEnter(self)
end

function HomeScorePage:OnExit()
    HomeScorePage.super.OnExit(self)
end

function HomeScorePage:ClearListInvalidSign(dataList)
    if not dataList then
        return
    end
    for i = 1, #dataList do
        dataList[i].IsInvalidInHomeScorePage = nil
    end
end

function HomeScorePage:OnDestroy()
    if not self.tagDatasByHouseType then
        self.listHomeScores:Destroy()
        HomeScorePage.super.OnDestroy(self)
        return
    end
    for _, tagList in pairs(self.tagDatasByHouseType) do
        for i = 1, #tagList do
            self:ClearListInvalidSign(tagList[i].dataList)
        end
    end
    self.listHomeScores:Destroy()
    HomeScorePage.super.OnDestroy(self)
end

function HomeScorePage:GetTagDatasByHouseType(houseType)
    if not houseType then
        houseType = HomeProxy.HouseType.Home
    end
    local tagList = self.tagDatasByHouseType and self.tagDatasByHouseType[houseType]
    if tagList then
        return tagList
    end
    tagList = self.tagDatasByHouseType and self.tagDatasByHouseType[HomeProxy.HouseType.Home]
    return tagList
end

function HomeScorePage:GetTagDataById(tagList, tagId)
    if not tagList then
        return nil
    end
    for i = 1, #tagList do
        if tagList[i].id == tagId then
            return tagList[i]
        end
    end
end
