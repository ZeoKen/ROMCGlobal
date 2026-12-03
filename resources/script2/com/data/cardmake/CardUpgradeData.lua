-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/CardMake/CardUpgradeData.txt

autoImport("CardUpgradeMaterialData")
CardUpgradeData = class("CardUpgradeData")

function CardUpgradeData:ctor(bagItemData)
    self:SetData(bagItemData)
end

function CardUpgradeData:SetData(bagItemData)
    self.guid = bagItemData.id
    self.itemData = bagItemData
    self.levelConfigs = Game.CardUpgradeMap and Game.CardUpgradeMap[self.itemData.staticData.id]
    self.materials = {}
end

function CardUpgradeData:IsLocked()
    return self.itemData.num <= 0
end

function CardUpgradeData:CanJump()
    local itemData = self.itemData
    if not itemData or not itemData.IsCollectorCard or not itemData:IsCollectorCard() then
        return false
    end
    local cardId = itemData.staticData and itemData.staticData.id
    local cardCfg = cardId and Table_Card[cardId]
    return cardCfg and cardCfg.AllowJump == 1
end

function CardUpgradeData:GetMaxLv()
    if self.levelConfigs then
        return self.levelConfigs[#self.levelConfigs].Level
    else
        return 0
    end
end

function CardUpgradeData.HasJumpableCard()
    if not Game.CardUpgradeMap or not Table_Card or not BagProxy.Instance then
        return false
    end
    local bagProxy = BagProxy.Instance
    for id, _ in pairs(Game.CardUpgradeMap) do
        local items = bagProxy:GetItemsByStaticID(id)
        if items then
            for i = 1, #items do
                local data = CardUpgradeData.new(items[i])
                if data:IsTimeValid() and data:CanJump() then
                    return true
                end
            end
        end
    end
    return false
end

function CardUpgradeData.GetTicketDestLv(ticket)
    local sid = ticket and ticket.staticData and ticket.staticData.id
    local useItem = sid and Table_UseItem[sid]
    local useEffect = useItem and useItem.UseEffect
    if not useEffect then
        return nil
    end
    local dest_lv = useEffect.dest_lv
    if dest_lv then
        return dest_lv
    end
    return useEffect.card_lv or useEffect.level
end

function CardUpgradeData.IsJumpTicket(ticket)
    local sid = ticket and ticket.staticData and ticket.staticData.id
    local useItem = sid and Table_UseItem[sid]
    local useEffect = useItem and useItem.UseEffect
    return useEffect and useEffect.type == "card_lvup_ticket"
end

function CardUpgradeData:GetNextLvMaterials(isDiscount, discountItem, discount)
    if not self.levelConfigs then
        return
    end
    TableUtility.ArrayClear(self.materials)
    local curLv = self.itemData.cardLv or 0
    local nextLv = curLv + 1
    local zeny = 0
    local myZeny = MyselfProxy.Instance:GetROB()
    local isLack = false
    local cfg = self.levelConfigs[nextLv]
    if not cfg then
        return self.materials, zeny, isLack
    end
    do
        local packageCheck = GameConfig.PackageMaterialCheck.cardupgrade
        for i = 1, #cfg.Cost do
            local cost = cfg.Cost[i]
            local id = cost[1]
            local num = cost[2]
            if id == GameConfig.MoneyId.Zeny then
                zeny = zeny + num
            else
                if isDiscount and id == discountItem then
                    num = num - discount
                end
                local data = CardUpgradeMaterialData.new(cost, num)
                TableUtility.ArrayPushBack(self.materials, data)
                local bagNum = CardMakeProxy.Instance:GetItemNumAsMaterial(id, packageCheck)
                if bagNum < num then
                    isLack = true
                end
            end
        end
        if isLack then
            return self.materials, zeny, isLack
        end
        isLack = myZeny < zeny
    end
    return self.materials, zeny, isLack
end

local ItemTipDefaultUiIconPrefix = "{uiicon=new-com_icon_tips}"

function CardUpgradeData:GetAttrs(level)
    if not self.levelConfigs then
        return
    end
    local cfg = self.levelConfigs[level]
    if not cfg then
        return
    end
    local attrs = {}
    local desc = cfg.Desc
    if not desc then
        return attrs
    end
    desc = OverSea.LangManager.Instance():GetLangByKey(desc)
    do
        local bufferStrs = string.split(desc, "\n")
        for i = 1, #bufferStrs do
            table.insert(attrs, ItemTipDefaultUiIconPrefix .. bufferStrs[i])
        end
    end
    return attrs
end

function CardUpgradeData:IsTimeValid()
    if not self.levelConfigs then
        return
    end
    local validDate = self.levelConfigs[1].ValidDate
    if EnvChannel.IsTFBranch() then
        validDate = self.levelConfigs[1].TFValidDate
    end
    local validTime = ClientTimeUtil.GetOSDateTime(validDate)
    if not validTime then
        return true
    end
    local curTime = ServerTime.CurServerTime() / 1000
    return validTime <= curTime
end
