-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Extraction/ExtractionItemData.txt

autoImport("ItemData")
ExtractionItemData = class("ExtractionItemData", ItemData)

function ExtractionItemData:ParseFromExtractionData(extData)
    if not extData then
        return
    end
    self.extractionInfo = extData:Clone()
    if self.equipInfo then
        self.equipInfo.refinelv = extData.extractionLv or 0
    end
    local attrType = extData:GetAttrType()
    local cardConfig = self:GetExtractionCardConfig(attrType)
    self.cardSlotNum = cardConfig and cardConfig.CardSlot or 0
    self:SetEquipCards(extData.cards)
end

function ExtractionItemData:IsExtractionActive()
    if not self.extractionInfo then
        return
    end
    local extData = AttrExtractionProxy.Instance:GetExtractionDataByGrid(self.extractionInfo.gridid)
    return extData and extData.active
end

function ExtractionItemData:GetGridId()
    return self.extractionInfo and self.extractionInfo.gridid
end

function ExtractionItemData:GetMaxCardSlot()
    return self.cardSlotNum or 0
end

function ExtractionItemData:GetExtractionCardConfig(attrType)
    if not attrType then
        attrType = self.extractionInfo and self.extractionInfo:GetAttrType()
    end
    local config = GameConfig.EquipExtraction and GameConfig.EquipExtraction.ExtractionAttrCard
    return config and config[attrType]
end

function ExtractionItemData:GetExtractionCardPoses()
    local config = self:GetExtractionCardConfig()
    return config and config.CardPos
end

function ExtractionItemData:GetExtractionEquipPos()
    if not self.extractionInfo then
        return
    end
    local attrType = self.extractionInfo:GetAttrType()
    if attrType == 1 then
        return ItemUtil.EquipExtractionOffense
    end
    if attrType == 2 then
        return ItemUtil.EquipExtractionDefense
    else
        return
    end
end
