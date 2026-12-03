-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Adventure/AdventureItemData.txt

autoImport("EquipInfo")
autoImport("AdventureAppendData")
AdventureItemData = class("AdventureItemData")

local function CheckInvalid(id)
    return not (not Table_FuncState[136]
        or 0 == TableUtility.ArrayFindIndex(Table_FuncState[136].ItemID, id)
        or FunctionUnLockFunc.checkFuncStateValid(136))
end

function AdventureItemData:ctor(serverData, type)
    self.type = type
    self.cardSlotNum = 0
    self.num = 0
    self.tabData = nil
    self.staticId = serverData.id
    self.savedItemDatas = {}
    self.savedItemDatasMap = {}
    self:updateManualData(serverData)
    self:initStaticData(self.staticId, serverData)
    self.isAdventureItemData = true
end

function AdventureItemData:test()
    if not (0 < #self.setAppendDatas) then
        return
    end
    self.status = SceneManual_pb.EMANUALSTATUS_UNLOCK_STEP
    for i = 1, #self.setAppendDatas do
        local single = self.setAppendDatas[i]
        single.finish = true
        single.rewardget = false
    end
end

function AdventureItemData:GetFoodSData()

end

function AdventureItemData:IsLimitUse()
    return false
end

function AdventureItemData:isCollectionGroup()
    if self.type == nil then
        return true
    else
        return
    end
end

function AdventureItemData:canBeClick()
    if self.status == SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT then
        return true
    end
    local tmpList = ReusableTable.CreateArray()
    local cps = self:getCompleteNoRewardAppend(tmpList)
    local haveReward = false
    if cps and 0 < #cps then
        haveReward = true
    end
    ReusableTable.DestroyAndClearArray(tmpList)
    return haveReward
end

function AdventureItemData:updateManualData(serverData)
    if self.type == SceneManual_pb.EMANUALTYPE_ITEM then
        self.status = SceneManual_pb.EMANUALSTATUS_UNLOCK
    else
        self.status = serverData.status
    end
    self.attrUnlock = serverData.unlock
    self.store = serverData.store
    if serverData.data_params and self.type == SceneManual_pb.EMANUALTYPE_SCENERY then
        self:updateSceneData(serverData.data_params)
    end
    if serverData.quests then
        self:updateAppendData(serverData.quests)
    end
    local storeditems = serverData.storeditems
    TableUtility.TableClear(self.savedItemDatas)
    TableUtility.TableClear(self.savedItemDatasMap)
    if storeditems and 0 < #storeditems then
        local serverItem, itemData = nil
        for i = 1, #storeditems do
            serverItem = storeditems[i].base
            if serverItem.id and serverItem.id ~= 0 then
                itemData = ItemData.new(serverItem.guid, serverItem.id)
                itemData:ParseFromServerData(storeditems[i])
                self.savedItemDatas[#self.savedItemDatas + 1] = itemData
                self.savedItemDatasMap[itemData.staticData.id] = true
            end
        end
    end
    local item = serverData.item
    if self.equipInfo and item and item.id and item.id ~= 0 then
        self:SetStrength(item)
        self.equipInfo:SetRefine(item.equip.refinelv)
    end
    if self.equipInfo then
        self.equipInfo:SetRefine(self:TryGetRefineLv(serverData.storeditems))
    end
    self.cup_name = self:TryGetCupName(self.savedItemDatas)
    if Table_Card[self.staticId] then
        self:SetCardLevel()
    end
end

function AdventureItemData:TryGetCupName(savedItemDatas)
    local config = GameConfig.GVGConfig.season_diff
    for i = 1, #config do
        if self.staticId == config[i].champion_cup_item then
            if savedItemDatas[1] == nil or not savedItemDatas[1].cup_name then
                return ZhString.AdventureTip_CupDefaultName
            else
                return savedItemDatas[1].cup_name
            end
        end
    end
end

function AdventureItemData:updateSceneData(params)
    self.anglez = params[1] or 0
    self.anglez = tonumber(self.anglez)
    self.time = params[2] == "" and 0 or params[2] or 0
    self.time = tonumber(self.time)
    self.roleId = params[3]
    if not self.oldRoleId then
        self.oldRoleId = self.roleId
    end
    if self.roleId then
        self.roleId = tonumber(self.roleId)
    end
    if self.oldRoleId then
        self.oldRoleId = tonumber(self.oldRoleId)
    end
    MySceneryPictureManager.Instance():log("updateSceneData:", self.staticId, tostring(self.roleId),
        tostring(self.time), self.anglez, self.oldRoleId)
end

function AdventureItemData:updateAppendData(appends)
    self.setAppendDatas = self.setAppendDatas or {}
    for i = 1, #appends do
        local single = appends[i]
        local appData = self:getAppendDataById(single.id)
        if appData then
            appData:updateData(single)
        else
            appData = AdventureAppendData.new(single)
            if appData and appData.staticData then
                table.insert(self.setAppendDatas, appData)
            end
        end
    end
    table.sort(self.setAppendDatas,
        function(l, r)
            return l.staticId < r.staticId
        end)
end

function AdventureItemData:getAppendDataById(appendId)
    if not self.setAppendDatas then
        return
    end
    for i = 1, #self.setAppendDatas do
        local single = self.setAppendDatas[i]
        if single.staticId == appendId then
            return single
        end
    end
end

function AdventureItemData:setIsSelected(isSelected)
    if self.isSelected ~= isSelected then
        self.isSelected = isSelected
    end
end

function AdventureItemData:TryGetRefineLv(savedItemDatas)
    if not savedItemDatas then
        return 0
    end
    for _, v in pairs(savedItemDatas) do
        if v and v.equip and v.equip.refinelv then
            return v.equip.refinelv
        end
    end
    return 0
end

function AdventureItemData:initStaticData(staticId, serverData)
    self.staticId = staticId
    self.validDateArray = {}
    if self.type == SceneManual_pb.EMANUALTYPE_NPC then
        self.staticData = Table_Npc[staticId]
    elseif self.type == SceneManual_pb.EMANUALTYPE_MONSTER
        or self.type == SceneManual_pb.EMANUALTYPE_MATE
        or self.type == SceneManual_pb.EMANUALTYPE_PET then
        self.staticData = Table_Monster[staticId]
        if self.type == SceneManual_pb.EMANUALTYPE_PET then
            self.validDateArray = ItemUtil.GetValidDateByPetId(staticId)
        end
    elseif self.type == SceneManual_pb.EMANUALTYPE_MAP then
        self.staticData = Table_Map[staticId]
    elseif self.type == SceneManual_pb.EMANUALTYPE_ACHIEVE then
        self.staticData = Table_Achievement[staticId]
    elseif self.type == SceneManual_pb.EMANUALTYPE_SCENERY then
        self.staticData = Table_Viewspot[staticId]
    elseif self.type == SceneManual_pb.EMANUALTYPE_PRESTIGE then
        self.staticData = Table_Prestige[staticId]
    else
        self.staticData = Table_Item[staticId]
        if not self.staticData then
            return
        end
        self.validDateArray[1] = self.staticData.ValidDate
        self.validDateArray[2] = self.staticData.TFValidDate
        local equipData = Table_Equip[staticId]
        if equipData == nil then
            self.equipInfo = nil
        else
            self.equipInfo = EquipInfo.new(equipData)
            local item = serverData.item
            if item then
                self:SetStrengthLv(item)
                self.equipInfo:SetRefine(item.equip.refinelv)
            end
            self.equipInfo:SetRefine(self:TryGetRefineLv(serverData.storeditems))
        end
        self.cardInfo = Table_Card[staticId]
        self.monthCardInfo = Table_MonthCard[staticId]
        if serverData.data_params and 0 < #serverData.data_params then
            self.monthCardURl = serverData.data_params[1]
        end
        self.furnitureInfo = Table_HomeFurniture[staticId]
        self.homeMaterialInfo = Table_HomeFurnitureMaterial[staticId]
    end
    if not self.staticData
        or not self.staticData.AdventureValue
        or not (0 < self.staticData.AdventureValue) then
        self.AdventureValue = 0
    else
        self.AdventureValue = self.staticData.AdventureValue
    end
end

function AdventureItemData:SetStrengthLv(server_item)
    local guid = server_item.base.guid
    local pos = server_item.base.index
    local lv = BagProxy.Instance:GetItemSiteStrengthLv(guid, pos)
    self.equipInfo:SetEquipStrengthLv(lv)
end

function AdventureItemData:SetStrengthLv(server_item)
    local guid = server_item.base.guid
    local pos = server_item.base.index
    local lv = BagProxy.Instance:GetItemSiteStrengthLv(guid, pos)
    self.equipInfo:SetEquipStrengthLv(lv)
end

function AdventureItemData:SetStrengthLv(server_item)
    local guid = server_item.base.guid
    local pos = server_item.base.index
    local lv = BagProxy.Instance:GetItemSiteStrengthLv(guid, pos)
    self.equipInfo:SetEquipStrengthLv(lv)
end

function AdventureItemData:SetStrengthLv(server_item)
    local guid = server_item.base.guid
    local pos = server_item.base.index
    local lv = BagProxy.Instance:GetItemSiteStrengthLv(guid, pos)
    self.equipInfo:SetEquipStrengthLv(lv)
end

function AdventureItemData:SetCardSlot()
    if self.equipInfo then
        self.cardSlotNum = self.equipInfo:GetCardSlot()
        self.maxCardSlot = self.equipInfo:GetMaxCardSlot()
    end
end

function AdventureItemData:GetMaxCardSlot()
    if self.maxCardSlot then
        return self.maxCardSlot
    else
        return
    end
end

function AdventureItemData:CanEquip()
    return false
end

function AdventureItemData:getAdventureValue()
    return self.AdventureValue
end

function AdventureItemData:GetName()
    local result = ""
    if not self.staticData then
        return OverSea.LangManager.Instance():GetLangByKey(result)
    end
    if self.type == SceneManual_pb.EMANUALTYPE_SCENERY then
        result = self.staticData.SpotName
    elseif self.type == SceneManual_pb.EMANUALTYPE_CARD then
        local savedItem = self.savedItemDatas and self.savedItemDatas[1]
        if savedItem and savedItem.GetName then
            result = savedItem:GetName(true)
        end
        if result == nil or result == "" then
            local cardName = self.cardInfo and self.cardInfo.Name
            if cardName == nil or cardName == "" then
                cardName = self.staticData and self.staticData.NameZh
            end
            if cardName == nil or cardName == "" then
                cardName = ZhString.AdventureHomePage_CardName
            end
            result = cardName
        end
    elseif self:IsWeapon() or self:IsShield() then
        local name = self.staticData.NameZh
        local pos = string.find(name, "[[%d]")
        if pos then
            local sub = string.sub(name, 1, pos - 1)
            result = sub or name
        else
            result = name
        end
    else
        result = self.staticData.NameZh
    end
    return OverSea.LangManager.Instance():GetLangByKey(result)
end

function AdventureItemData:IsEquip()
    return self.equipInfo ~= nil
end

function AdventureItemData:IsWeapon()
    local result
    if self.equipInfo == nil then
        result = false
    else
        result = self.equipInfo:IsWeapon()
    end
    return result
end

function AdventureItemData:IsShield()
    local equipType = self.equipInfo and self.equipInfo:GetEquipType()
    return (equipType and equipType == EquipTypeEnum.Shield) == true
end

function AdventureItemData:IsTrolley()
    return self.staticData.Type == 91
end

function AdventureItemData:IsFashion()
    if not self.staticData or not self.staticData.Type then
        return
    else
        return BagProxy.fashionType[self.staticData.Type]
    end
end

function AdventureItemData:IsMount()
    return self.staticData.Type == 90 or self:IsPetMount()
end

function AdventureItemData:IsPetMount()
    local ok
    if self.staticData.Type == 101 then
        ok = self.equipInfo and self.equipInfo:IsMount()
    else
        ok = false
    end
    return ok == true
end

function AdventureItemData:IsFurniture()
    return self.furnitureInfo ~= nil
end

function AdventureItemData:IsHomeMaterial()
    return self.homeMaterialInfo ~= nil
end

function AdventureItemData:IsNew()
    return self.isNew or false
end

function AdventureItemData:IsLimitPackageByLv()
    if NewRechargeProxy.Ins:AmIMonthlyVIP() then
        return false
    end
    local result = Game.Myself.data.userdata:Get(UDEnum.ROLELEVEL)
    if (GameConfig.AdventureEquipStoreLv or 40) <= result then
        return false
    end
    local equipType = self.equipInfo and self.equipInfo:GetEquipType()
    if not equipType then
        return false
    end
    return equipType == EquipTypeEnum.Weapon or equipType == EquipTypeEnum.Shield
end

function AdventureItemData:Clone()
    local id = self.savedItemDatas[1] and self.savedItemDatas[1].id
    local sId = self.staticData and self.staticData.id or 0
    if id == nil or id == "" then
        id = "Adventure" .. sId
    end
    local item = ItemData.new(id, sId)
    if item.equipInfo then
        item.equipInfo:Clone(self.equipInfo)
    end
    item.isAdv = true
    item.cardLv = self.cardLv
    item.collector = self.collector
    if item.SetCollector then
        item:SetCollector(self.collector)
    end
    return item
end

function AdventureItemData:getCompleteNoRewardAppend(tarList)
    local list = tarList or {}
    if self.setAppendDatas then
        for i = 1, #self.setAppendDatas do
            local single = self.setAppendDatas[i]
            if single.finish and not single.rewardget then
                table.insert(list, single)
            end
        end
    end
    if 0 < #list then
        table.sort(list,
            function(a, b)
                if not a or not b then
                    return false
                else
                    return a:IsPreAppendOf(b)
                end
            end)
    end
    return list
end

function AdventureItemData:getNoRewardAppend()
    local list = {}
    if not self.setAppendDatas then
        return list
    end
    for i = 1, #self.setAppendDatas do
        local single = self.setAppendDatas[i]
        if not single.rewardget then
            table.insert(list, single)
        end
    end
    return list
end

function AdventureItemData:getNoRewardKillAppend()
    local list = {}
    if not self.setAppendDatas then
        return list
    end
    for i = 1, #self.setAppendDatas do
        local single = self.setAppendDatas[i]
        if single:isKill() and not single.rewardget then
            table.insert(list, single)
        end
    end
    return list
end

function AdventureItemData:getAppendDatas()
    return self.setAppendDatas
end

function AdventureItemData:getKillNum()
    local list = self:getNoRewardKillAppend()
    if list and 0 < #list then
        return
    end
    local maxProcess = 0
    local total = 0
    local extend = 0
    if not self.setAppendDatas then
        total = total + extend
        return total
    end
    for i = 1, #self.setAppendDatas do
        local single = self.setAppendDatas[i]
        if single:isKill() then
            local process = single.process
            local max = single.staticData.Params and single.staticData.Params[1] or 0
            if process and process ~= 0 and maxProcess < max then
                maxProcess = max
            end
        end
    end
    for i = 1, #self.setAppendDatas do
        local single = self.setAppendDatas[i]
        if single:isKill() then
            local process = single.process
            local max = single.staticData.Params and single.staticData.Params[1] or 0
            if max < maxProcess then
                total = total + max
            elseif max == maxProcess then
                total = total + max
                extend = process - max
            end
        end
    end
    total = total + extend
    return total
end

function AdventureItemData:getCatId()
    return self.CatId
end

function AdventureItemData:setCatId(CatId)
    self.CatId = CatId
end

function AdventureItemData:CheckEquipCanShowInFashion()
    if not self.staticData.Condition then
        return false
    end
    if not self:IsWeapon() and not self:IsShield() then
        return true
    end
    local config = GameConfig.AdventureHideEquips
    return self.status ~= SceneManual_pb.EMANUALSTATUS_DISPLAY
        or not config
        or not (0 < TableUtility.ArrayFindIndex(config, self.staticId))
end

function AdventureItemData:CheckEquipCanShowInEquipCompose()
    return true
end

function AdventureItemData:GetAttrPercentByQuench()
    return 1
end

function AdventureItemData:IsValid()
    if self.type == SceneManual_pb.EMANUALTYPE_PRESTIGE then
        return FunctionUnLockFunc.Me():CheckCanOpen(self.staticData.MenuID)
    end
    local forbidden = false
    if not self.cardInfo or not CheckInvalid(self.cardInfo.id) then
        if self.type ~= SceneManual_pb.EMANUALTYPE_FURNITURE or not CheckInvalid(self.staticId) then
            if self.type ~= SceneManual_pb.EMANUALTYPE_EQUIP or not CheckInvalid(self.staticId) then
                if self.type == SceneManual_pb.EMANUALTYPE_COLLECTION
                    and self.collectionGroupId == 50 then
                    forbidden = self.status ~= SceneManual_pb.EMANUALSTATUS_UNLOCK_STEP
                        or self.status ~= SceneManual_pb.EMANUALSTATUS_UNLOCK
                end
            else
                forbidden = true
            end
        else
            forbidden = true
        end
    else
        forbidden = true
    end
    if forbidden then
        return false
    else
        return ItemUtil.CheckDateValid(self.validDateArray)
    end
end

function AdventureItemData:setCollectionGroupId(groupId)
    self.collectionGroupId = groupId
end

function AdventureItemData:getCollectionGroupId()
    return self.collectionGroupId
end

function AdventureItemData:SetQuestId(questId)
    self.questId = questId
end

function AdventureItemData:GetQuestData()
    if self.questId then
        return QuestProxy.Instance:GetQuestDataBySameQuestID(self.questId)
    else
        return
    end
end

function AdventureItemData:CompareTo(item)
    if item then
        return self.battlepoint - item.battlepoint
    else
        return self.battlepoint
    end
end

function AdventureItemData.GetCdTimeOfAnySavedItem(advItemData)
    if type(advItemData) ~= "table" or type(advItemData.savedItemDatas) ~= "table" then
        return 0
    end
    local item = advItemData.savedItemDatas[1]
    if item then
        return ItemUtil.GetCdTime(item)
    else
        return 0
    end
end

function AdventureItemData:SetVID()
    self.equipVID = Table_Equip[self.staticId] and Table_Equip[self.staticId].VID
    self.VIDType = math.floor(self.equipVID / 10000)
    self.VID = self.equipVID % 1000
end

function AdventureItemData:SetCardLevel()
    local itemData = self.savedItemDatas[1]
    self.cardLv = itemData and itemData.cardLv or 0
    self.collector = itemData and itemData.IsCollectorCard and itemData:IsCollectorCard() or false
end

function AdventureItemData:IsCollectorCard()
    return self.collector == true
end

function AdventureItemData:GetCardPicture()
    local itemData = self.savedItemDatas and self.savedItemDatas[1]
    if itemData and itemData.GetCardPicture then
        return itemData:GetCardPicture()
    end
    return self.cardInfo and self.cardInfo.Picture
end

function AdventureItemData:GetCardQuality()
    if not self.cardLv or not (5 <= self.cardLv) then
        return self.staticData.Quality
    else
        return 5
    end
end

function AdventureItemData:GetCardAttrs(iconPrefix)
    local itemData = self.savedItemDatas[1]
    if itemData then
        return itemData:GetCardAttrs(iconPrefix)
    else
        return
    end
end
