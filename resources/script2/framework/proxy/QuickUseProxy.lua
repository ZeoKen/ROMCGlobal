-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/QuickUseProxy.txt

autoImport("CompareItemData")
QuickUseProxy = class("QuickUseProxy", pm.Proxy)
QuickUseProxy.Instance = nil
QuickUseProxy.NAME = "QuickUseProxy"
QuickUseProxy.CommonUseEvent = "QuickUseProxy.CommonUseEvent"
QuickUseProxy.Type = {
    Common = 0,
    Quest = 1,
    Equip = 2,
    Fashion = 3,
    Trigger = 4,
    Item = 5,
    CatchPet = 6,
    TwelvePVPTrigger = 7,
    Skill = 8,
    StealthGame_Item = 9
}

function QuickUseProxy:ctor(proxyName, data)
    self.proxyName = proxyName or QuickUseProxy.NAME
    if QuickUseProxy.Instance == nil then
        QuickUseProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function QuickUseProxy:Init()
    self.priorityQueues = {}
    self.fashionsMap = {}
    self.betterEquipsMap = {}
    self.itemUse = {}
    self.priorityQueues[1] = {}
    self.priorityQueues[2] = {}
    self.rewardSelectQueue = {}
    self.isRewardSelectQueue = false
end

function QuickUseProxy:GetFirstNotEmptyQueue()
    for i = 1, #self.priorityQueues do
        if 0 < #self.priorityQueues[i] then
            return self.priorityQueues[i]
        end
    end
    return self:GetQueue(1)
end

function QuickUseProxy:GetQueue(index, autoCreate)
    if not autoCreate then
        autoCreate = true
    end
    local queue = self.priorityQueues[index]
    if not queue and autoCreate then
        queue = {}
        self.priorityQueues[index] = queue
    end
    return queue
end

function QuickUseProxy:onRegister()

end

function QuickUseProxy:onRemove()

end

function QuickUseProxy:ContainsFashion(staticID)
    local map = self.fashionsMap[staticID]
    return map ~= nil and 0 < #map
end

function QuickUseProxy:ContainsEquip(item)
    if item == nil or item.equipInfo == nil then
        return false
    end
    do
        local sites = item.equipInfo:GetEquipSite()
        for i = 1, #sites do
            local find = self.betterEquipsMap[ sites[i] ]
            if find ~= nil and find.staticData == item.staticData then
                return true
            end
        end
    end
    return false
end

function QuickUseProxy:AddCommonCallBack(data)
    if data then
        self:AddQuickDataToQueue(QuickUseProxy.Type.Common, data, 2)
        GameFacade.Instance:sendNotification(QuickUseProxy.CommonUseEvent)
    end
end

function QuickUseProxy:AddSkillCallBack(data)
    self:AddQuickDataToQueue(QuickUseProxy.Type.Skill, data, 2)
    GameFacade.Instance:sendNotification(QuickUseProxy.CommonUseEvent)
end

function QuickUseProxy:AddNeverEquipedFashion(item)
    if not item then
        return false
    end
    local sameFashions = self.fashionsMap[item.staticData.id]
    if sameFashions == nil then
        sameFashions = {}
        self.fashionsMap[item.staticData.id] = sameFashions
    end
    if TableUtil.ArrayIndexOf(sameFashions, item) == 0 then
        sameFashions[#sameFashions + 1] = item
        self:AddQuickDataToQueue(QuickUseProxy.Type.Fashion, item.staticData.id, 2)
        return true
    else
        return false
    end
end

function QuickUseProxy:AddBetterEquip(item, site)
    if not item then
        return false
    end
    local oldItem = self.betterEquipsMap[site]
    if not item:CompareTo(oldItem) then
        return false
    end
    self:RemoveBetterEquip(oldItem)
    if item.staticData then
        local compare = CompareItemData.new(item.id, item.staticData.id)
        compare:SetComparedSite(site)
        self.betterEquipsMap[site] = compare
        self:AddQuickDataToQueue(QuickUseProxy.Type.Equip, compare, 2)
        return true
    else
        return false
    end
end

function QuickUseProxy:AddItemUse(item)
    local find
    if not item or find ~= nil then
        return false
    end
    self.itemUse[item.id] = item
    self:AddQuickDataToQueue(QuickUseProxy.Type.Item, item, 2)
    return true
end

function QuickUseProxy:AddQuestEnterAreaData(data)
    self:AddQuickDataToQueue(QuickUseProxy.Type.Quest, data, 2)
    GameFacade.Instance:sendNotification(QuestEvent.QuestEnterArea)
end

function QuickUseProxy:AddTriggerData(trigger)
    self:AddQuickDataToQueue(QuickUseProxy.Type.Trigger, trigger, 1)
    GameFacade.Instance:sendNotification(TriggerEvent.AddTrigger)
end

function QuickUseProxy:AddCatchPetData(npcguid, data)
    if self.cacheCatchPetMap == nil then
        self.cacheCatchPetMap = {}
    end
    if self.cacheCatchPetMap[npcguid] == nil then
        self.cacheCatchPetMap[npcguid] = data
        self:AddQuickDataToQueue(QuickUseProxy.Type.CatchPet, data, 1)
        GameFacade.Instance:sendNotification(PetEvent.AddCatchPetBord)
    end
end

function QuickUseProxy:AddQuickDataToQueue(t, data, queueIndex)
    if not queueIndex then
        queueIndex = 1
    end
    local queue = self:GetQueue(queueIndex)
    if not queue then
        return
    end
    do
        local found = 0
        local queueData = nil
        for i = 1, #queue do
            queueData = queue[i]
            if queueData.type == t and queueData.data == data then
                found = i
                break
            end
        end
        if found == 0 then
            queue[#queue + 1] = { type = t, data = data }
        end
    end
end

function QuickUseProxy:RemoveCommonNow(data)
    self:RemoveCommon(data)
    GameFacade.Instance:sendNotification(QuickUseProxy.CommonUseEvent)
end

function QuickUseProxy:RemoveCommon(data)
    if data then
        self:RemoveQuickData(data, 2)
        local queue = self:GetQueue(2)
        printOrange(#queue)
    end
    return false
end

function QuickUseProxy:RemoveItemUse(item)
    local find
    if not item or find == nil then
        return false
    end
    item.tempHint = false
    self.itemUse[item.id] = nil
    self:RemoveQuickData(item, 2)
    return true
end

function QuickUseProxy:RemoveBetterEquip(item)
    if not item then
        return false
    end
    do
        local sites = item.equipInfo:GetEquipSite()
        for i = 1, #sites do
            local current = self.betterEquipsMap[ sites[i] ]
            if current then
                if current == item or current.id == item.id then
                    self.betterEquipsMap[ sites[i] ] = nil
                    self:RemoveQuickData(current, 2)
                    return true
                end
            end
        end
    end
    return false
end

function QuickUseProxy:RemoveNeverEquipedFashion(item, removeAll)
    if not item then
        return false
    end
    local sameFashions = self.fashionsMap[item]
    if not sameFashions then
        return false
    end
    if removeAll then
        sameFashions = {}
        self.fashionsMap[item] = sameFashions
    else
        table.remove(sameFashions, 1)
    end
    if #sameFashions == 0 then
        self:RemoveQuickData(item, 2)
        return true
    else
        return false
    end
end

function QuickUseProxy:RemoveQuestData(data)
    self:RemoveQuickData(data, 2)
    GameFacade.Instance:sendNotification(QuestEvent.QuestExitArea, data)
end

function QuickUseProxy:RemoveTrigger(trigger)
    self:RemoveQuickData(trigger, 1)
    GameFacade.Instance:sendNotification(TriggerEvent.RemoveTrigger, trigger)
end

function QuickUseProxy:RemoveCatchPetData(npcguid)
    if self.cacheCatchPetMap == nil then
        self.cacheCatchPetMap = {}
    end
    local data = self.cacheCatchPetMap[npcguid]
    if data then
        self.cacheCatchPetMap[npcguid] = nil
        self:RemoveQuickData(data, 1)
        GameFacade.Instance:sendNotification(PetEvent.RemoveCatchPetBord, npcguid)
    end
end

function QuickUseProxy:RemoveQuickData(data, queueIndex)
    if not queueIndex then
        queueIndex = 1
    end
    local queue = self:GetQueue(queueIndex)
    if not queue then
        return
    end
    local queueData = nil
    local found = 0
    for i = 1, #queue do
        queueData = queue[i]
        if queueData.data == data then
            found = i
            break
        end
    end
    if found == 0 then
        return
    else
        return table.remove(queue, found)
    end
end

local TwelveShopIcon = { [1] = "12pvp_bg_01s", [2] = "12pvp_bg_02s" }

function QuickUseProxy:AddTwelveTriggerData(trigger, camp)
    if camp then
        trigger.btnStr = ZhString.TwelvePVPShop_ShopTip
        trigger.iconID = TwelveShopIcon[camp]
        trigger.canClose = true
    end
    self:AddQuickDataToQueue(QuickUseProxy.Type.TwelvePVPTrigger, trigger, 1)
    GameFacade.Instance:sendNotification(TriggerEvent.Enter_TwelvePVPShopTrigger)
end

function QuickUseProxy:RemoveTwelveTriggerData(trigger)
    self:RemoveQuickData(trigger, 1)
    GameFacade.Instance:sendNotification(TriggerEvent.Remove_TwelvePVPShopTrigger, trigger)
end

function QuickUseProxy:AddRewardSelectQueue(item)
    table.insert(self.rewardSelectQueue, item)
    if not self.isRewardSelectQueue then
        self.isRewardSelectQueue = true
        self:PlayRewardSelectQueue()
    end
end

function QuickUseProxy:PlayRewardSelectQueue()
    if not self.rewardSelectQueue or not (0 < #self.rewardSelectQueue) then
        self.isRewardSelectQueue = false
    else
        local item = self.rewardSelectQueue[1]
        local callbackList = {
            {
                func = function()
                    QuickUseProxy.Instance:PlayRewardSelectQueue()
                end
            }
        }
        local useEffect = Table_UseItem[item.staticData.id].UseEffect
        local count = nil
        if item.oldNum then
            count = item.num - item.oldNum
        else
            count = item.num
        end
        if not BagProxy.Instance.barrowOpen
            and not UIManagerProxy.Instance:HasUINode(PanelConfig.RepositoryView) then
            if useEffect.type == "selectreward" then
                GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                    {
                        view = PanelConfig.OptionalGiftRewardView,
                        viewdata = {
                            gift = item.staticData.id,
                            reward = useEffect.item,
                            callbackList = callbackList
                        }
                    })
            elseif useEffect.type == "headwear_box" then
                GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                    {
                        view = PanelConfig.SingleGiftRewardView,
                        viewdata = { gift = item.staticData.id, callbackList = callbackList }
                    })
            elseif useEffect.type == "recommendreward" then
                GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                    {
                        view = PanelConfig.RecommendRewardView,
                        viewdata = {
                            gift = item.staticData.id,
                            reward = useEffect.item,
                            useCount = count,
                            callbackList = callbackList
                        }
                    })
            end
        end
        table.remove(self.rewardSelectQueue, 1)
    end
end
