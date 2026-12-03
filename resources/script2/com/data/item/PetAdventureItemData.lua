-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Item/PetAdventureItemData.txt

autoImport("PetDropItemData")
PetAdventureItemData = class("PetAdventureItemData")

function PetAdventureItemData:SetData(serviceItemData)
    self.id = serviceItemData.id
    self.specid = serviceItemData.specid
    self.staticData = Table_Pet_Adventure[self.id]
    self.startTime = serviceItemData.starttime
    self.status = serviceItemData.status
    self.activityStartTime = serviceItemData.limitstart or 0
    self.activityEndTime = serviceItemData.limitend or 0
    local isActivity = 0 < self.activityStartTime and 0 < self.activityEndTime
    if not isActivity and self.staticData then
        local DailyAdventureCount = self.staticData.DailyAdventureCount
        isActivity = DailyAdventureCount and 0 < self.staticData.DailyAdventureCount
    end
    if isActivity then
        self.statusSortID = PetAdventureProxy.QuestPhase.Activity
    else
        self.statusSortID = serviceItemData.status
    end
    self.rareReward = {}
    local raresreward = serviceItemData.raresreward
    if raresreward then
        for i = 1, #raresreward do
            local rareItem = raresreward[i]
            local rareBase = rareItem and rareItem.base
            if rareBase then
                local dropItemData = PetDropItemData.new(rareBase.guid, rareBase.id)
                dropItemData:SetCount(rareBase.count)
                self.rareReward[#self.rareReward + 1] = dropItemData
            end
        end
    end
    local rewardinfo = serviceItemData.rewardinfo
    local isSpecial = self.staticData and self.staticData.QuestType == 1
    self.rewardMap = {}
    local multiMonsterReward
    if self.status == PetAdventureProxy.QuestPhase.MATCH then
        multiMonsterReward = not isSpecial
    else
        multiMonsterReward = false
    end
    self.multiMonsterReward = multiMonsterReward
    if rewardinfo and 0 < #rewardinfo then
        if self.multiMonsterReward then
            for i = 1, #rewardinfo do
                local reward = rewardinfo[i]
                local items = reward and reward.items
                if items then
                    local monsID = reward.monsterid
                    local petDropItem = {}
                    for j = 1, #items do
                        local itemBase = items[j] and items[j].base
                        if itemBase then
                            local dropItemData = PetDropItemData.new(itemBase.guid, itemBase.id)
                            dropItemData:SetCount(itemBase.count)
                            dropItemData.DynamicReward = true
                            petDropItem[#petDropItem + 1] = dropItemData
                        end
                    end
                    self.rewardMap[monsID] = petDropItem
                end
            end
        else
            local servItem = rewardinfo[1] and rewardinfo[1].items
            if servItem then
                local petDropItem = {}
                for i = 1, #servItem do
                    local itemBase = servItem[i] and servItem[i].base
                    if itemBase then
                        local dropItemData = PetDropItemData.new(itemBase.guid, itemBase.id)
                        dropItemData:SetCount(itemBase.count)
                        dropItemData.DynamicReward = true
                        petDropItem[#petDropItem + 1] = dropItemData
                    end
                end
                self.rewardMap = petDropItem
            end
        end
    end
    self.petEggs = {}
    local serviceEggs = serviceItemData.eggs
    if not serviceEggs then
        return
    end
    for i = 1, #serviceEggs do
        local itemInfo = serviceEggs[i].base
        if not itemInfo or not itemInfo.guid or "" == itemInfo.guid then
            table.insert(self.petEggs, 0)
        else
            local item = ItemData.new(itemInfo.guid, itemInfo.id)
            local PetInfo = PetEggInfo.new(item.staticData)
            PetInfo:Server_SetData(serviceEggs[i].egg)
            PetInfo.guid = itemInfo.guid
            table.insert(self.petEggs, PetInfo)
        end
    end
end

function PetAdventureItemData:GetServerPet()
    local data = {}
    for k, v in pairs(self.petEggs) do
        if v ~= 0 then
            data[#data + 1] = v
        end
    end
    return data
end
