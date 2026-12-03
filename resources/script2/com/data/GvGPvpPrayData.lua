-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/GvGPvpPrayData.txt

local PrayConfigData = class("PrayConfigData")

function PrayConfigData:ctor(serviceData)
    self.id = serviceData.prayid
    self.staticData = Table_Guild_Faith[self.id]
    self.lv = serviceData.praylv
    self.type = serviceData.type
    local serviceAttr = serviceData.attrs
    if not serviceAttr or not (0 < #serviceAttr) then
        self.attrValue = 0
    else
        local attrId = serviceAttr[1].type
        self.attrStaticData = Table_RoleData[attrId]
        self.attrValue = serviceAttr[1].value
        if 1 < #serviceAttr then
            local attrId2 = serviceAttr[2].type
            self.attrStaticData2 = Table_RoleData[attrId2]
            self.attrValue2 = serviceAttr[2].value
        end
    end
    local itemInfo = serviceData.costs
    if not itemInfo or not (0 < #itemInfo) then
        return
    end
    do
        local item = ItemData.new(itemInfo[1].guid, itemInfo[1].id)
        item.num = itemInfo[1].count
        self.itemCost = item
        if 1 < #itemInfo then
            local item2 = ItemData.new(itemInfo[2].guid, itemInfo[2].id)
            item2.num = itemInfo[2].count
            self.itemCost2 = item2
        end
    end
end

GvGPvpPrayData = class("GvGPvpPrayData")

function GvGPvpPrayData:ctor(data)
    self.nextPrays = {}
    self.staticId = data.pray
    self.staticData = Table_Guild_Faith[self.staticId]
    self.faithType = self.staticData.Type
    self.lv = data.lv
    self.curPray = PrayConfigData.new(data.cur)
    if 0 < #data.next then
        self.nextPray = PrayConfigData.new(data.next[1])
        self:SetNextPrayArray(data.next)
    else
        self.nextPray = nil
        TableUtility.ArrayClear(self.nextPrays)
    end
    self:_SetPrayType()
    if not self.type then
        self:SetCostName()
        return
    end
    self.id = 0 == self.curPray.lv and self.nextPray.id or self.curPray.id
    self:SetCostName()
end

function GvGPvpPrayData:SetCostName()
    self.costName = ""
    if not self.nextPray or not self.nextPray.itemCost then
        if self.curPray and self.curPray.itemCost then
            self.costName = self.curPray.itemCost.staticData.NameZh
        end
    else
        self.costName = self.nextPray.itemCost.staticData.NameZh
    end
end

function GvGPvpPrayData:_SetPrayType()
    if 0 == self.curPray.lv then
        if self.nextPray then
            self.type = self.nextPray.type
        end
    else
        self.type = self.curPray.type
    end
end

function GvGPvpPrayData:IsMax(pray_count)
    if self:IsRealMax() then
        return true
    else
        return self:IsLimitedByLevelConfig(pray_count)
    end
end

function GvGPvpPrayData:IsLimitedByLevelConfig(pray_count)
    local uplv = GuildPrayProxy.Instance:GetMaxConfigPrayLv(self.faithType)
    if uplv and uplv <= self.lv then
        return true
    end
    if not pray_count then
        return false
    end
    return uplv <= self.lv + pray_count
end

function GvGPvpPrayData:IsRealMax()
    return not self.nextPray or 0 == self.nextPray.lv
end

local args = {}

function GvGPvpPrayData:GetAddAttrValue()
    if self:IsMax() then
        args[1] = false
        args[2] = self.curPray.staticData.AttrName
        args[12] = self.curPray.staticData.Name
        local cur = self.curPray.attrValue
        local value = self.curPray.attrStaticData.IsPercent == 1
            and string.format("%s%%", cur / 100)
            or cur / 10000
        args[3] = value
    else
        args[1] = true
        args[2] = self.nextPray.staticData.AttrName
        args[12] = self.nextPray.staticData.Name
        local curAttrValue = self.curPray.attrValue
        local nextAttrVal = self.nextPray.attrValue
        local IsPercent = self.nextPray.attrStaticData and self.nextPray.attrStaticData.IsPercent
            or self.curPray.attrStaticData.IsPercent
        local value = IsPercent == 1 and string.format("%s%%", curAttrValue / 100)
            or curAttrValue / 10000
        args[3] = value
        local deltaValue = nextAttrVal - curAttrValue
        local value2 = IsPercent == 1 and string.format("%s%%", deltaValue / 100)
            or deltaValue / 10000
        args[4] = value2
        if self.nextPray.itemCost then
            args[5] = self.nextPray.itemCost.num
            args[6] = self.nextPray.itemCost.staticData.NameZh
            args[10] = self.nextPray.itemCost.staticData.id
        end
        if self.nextPray.itemCost2 then
            args[8] = self.nextPray.itemCost2.num
            args[9] = self.nextPray.itemCost2.staticData.NameZh
        end
    end
    args[7] = self.type
    local value = self.staticData and self.staticData.ColorID
    args[11] = value
    return args
end

function GvGPvpPrayData:SetNextPrayArray(nexts)
    for i = 1, #nexts do
        local data = PrayConfigData.new(nexts[i])
        self.nextPrays[#self.nextPrays + 1] = data
    end
end

local _Max_PrayCount = GameConfig.Guild.max_pray_count or 20
local _GuildCertificateId = GameConfig.Guild.praydeduction[1]
local _GuildCertificateZenyRate = GameConfig.Guild.praydeduction[2]

function GvGPvpPrayData:CalcMaxPrayCount(useCertificate)
    if not self.nextPray then
        return 0
    end
    local own = nil
    if useCertificate then
        local ownCertificate = BagProxy.Instance:GetItemNumByStaticID(_GuildCertificateId,
            GameConfig.PackageMaterialCheck.guilddonate)
        own = BagProxy.Instance:GetItemNumByStaticID(self.nextPray.itemCost.staticData.id)
            + _GuildCertificateZenyRate * ownCertificate
    else
        own = BagProxy.Instance:GetItemNumByStaticID(self.nextPray.itemCost.staticData.id)
    end
    local c = 0
    local length = math.min(_Max_PrayCount, #self.nextPrays)
    local uplv = GuildPrayProxy.Instance:GetMaxConfigPrayLv(self.faithType)
    local lvLength = uplv - self.lv
    length = math.min(lvLength, length)
    for i = 1, length do
        c = c + self.nextPrays[i].itemCost.num
        if own < c then
            return i - 1
        end
        if i == length then
            return i
        end
    end
    return 0
end

local max_args = {}

function GvGPvpPrayData:GetMaxPrayParam(useCertificate, useMax)
    if self:IsMax() then
        max_args[1] = false
        max_args[2] = self.curPray.staticData.AttrName
    else
        local maxCount = self:CalcMaxPrayCount(useCertificate)
        max_args[1] = maxCount
        max_args[2] = self.nextPray.staticData.AttrName
        local IsPercent = self.nextPray.attrStaticData and self.nextPray.attrStaticData.IsPercent
        local maxCost = 0
        local maxAttrValue
        if not useMax or not (0 < maxCount) then
            maxAttrValue, maxCost = self.nextPray.attrValue, self.nextPray.itemCost.num
        else
            maxAttrValue = self.nextPrays[maxCount].attrValue
            for i = 1, maxCount do
                maxCost = maxCost + self.nextPrays[i].itemCost.num
            end
        end
        local curAttrValue = self.curPray.attrValue
        local deltaValue = maxAttrValue - curAttrValue
        local value = IsPercent == 1 and string.format("%s%%", deltaValue / 100)
            or deltaValue / 10000
        max_args[4] = value
        max_args[5] = maxCost
        max_args[6] = self.nextPray.itemCost.staticData.NameZh
        if max_args[5] == GameConfig.MoneyId.Zeny then
            local costMoney = math.floor(max_args[5] / _GuildCertificateZenyRate)
            local own = BagProxy.Instance:GetItemNumByStaticID(self.nextPray.itemCost.staticData.id)
            costMoney = math.min(costMoney, own)
            max_args[7] = costMoney
        end
    end
    return max_args
end
