-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ArtifactItemData.txt

ArtifactItemData = class("ArtifactItemData")

function ArtifactItemData:ctor(data)
    self:SetItemData(data)
end

function ArtifactItemData:SetItemData(data)
    self.guid = data.guid
    self.itemID = data.itemid
    self.staticData = Table_Artifact[self.itemID]
    self.itemStaticData = Table_Item[self.itemID]
    if nil == self.staticData then
        errorLog("ArtifactItemData ----> cannot find staticData,error ID: " .. self.itemID)
    end
    self.type = self.staticData and self.staticData.Type or 1
    self.itemType = self.itemStaticData and self.itemStaticData.Type
    self.distributeCount = data.distributecount
    self.retrieveTime = data.retrievetime
    self.ownerID = data.ownerid
    self:SetPhase()
end

function ArtifactItemData:SetPhase()
    local unUsing = self.ownerID == 0
    if unUsing then
        self.Phase = ArtifactProxy.OptionType.Distribute
    else
        self.Phase = ArtifactProxy.OptionType.Retrieve
    end
end

function ArtifactItemData:CanDistribute()
    local csvCount = self.staticData and self.staticData.DistributeCount
    if not csvCount then
        return false
    end
    return self.distributeCount < csvCount
end

function ArtifactItemData:CanEquip(pro)
    local equipCsv = Table_Equip[self.itemID]
    if not equipCsv then
        return false
    end
    do
        local array = equipCsv.CanEquip
        if not array then
            return false
        end
        for i = 1, #array do
            if 0 == array[i] or array[i] == pro then
                return true
            end
        end
    end
    return false
end

function ArtifactItemData:SetGuildID(guildid)
    self.guildid = guildid
end

function ArtifactItemData:IsBelongToMyselfGuild()
    if not self.guildid or self.guildid == 0 then
        return true
    end
    local myGuildId = GuildProxy.Instance:GetOwnGuildID()
    return self.guildid == myGuildId
end

ArtifactTypeData = class("ArtifactTypeData")

function ArtifactTypeData:ctor(data)
    self:SetData(data)
end

function ArtifactTypeData:SetData(data)
    self.type = data.type
    self.produceCount = data.producecount
    self.maxLv = data.maxlevel
end
