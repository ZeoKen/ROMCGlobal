-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/SnowGemCell.txt

SnowGemCell = class("SnowGemCell", BaseCell)

function SnowGemCell:Init()
    SnowGemCell.super.Init(self)
    self:AddGameObjectComp()
    self:FindObjs()
    self:AddCellClickEvent()
end

function SnowGemCell:FindObjs()
    self.nameLabel = self:FindComponent("Name", UILabel)
    self.chooseSymbol = self:FindGO("ChooseSymbol")
    if self.chooseSymbol then
        self.chooseSymbol:SetActive(false)
    end
    self.bg = self:FindGO("Bg")
    self.lock = self:FindGO("Lock")
    self.recommend = self:FindGO("Recommend")
    self.itemContainer = self:FindGO("ItemContainer")
    self:CreateItemCell()
end

function SnowGemCell:CreateItemCell()
    if not self.itemContainer then
        return
    end
    local itemCellGO = self:CreateObj(ResourcePathHelper.UICell("ItemCell"), self.itemContainer)
    if not itemCellGO then
        return
    end
    self.itemCell = ItemCell.new(itemCellGO)
    do
        local itemCellCollider = itemCellGO:GetComponent(BoxCollider)
        if itemCellCollider then
            itemCellCollider.enabled = false
        end
    end
end

function SnowGemCell:SetData(data)
    SnowGemCell.super.SetData(self, data)
    self:ClearStarUnlockTick()
    self.data = data
    if data then
        local gemId = data.id
        local isUnlocked = data.isUnlocked
        local isSelected = data.isSelected
        self:SetName(gemId)
        self:SetLockState(not isUnlocked)
        self:SetSelected(isSelected)
        self:SetRecommend(data.isRecommend)
        self:SetItemCellData(data)
        return
    else
        return
    end
end

function SnowGemCell:SetItemCellData(data)
    if not self.itemCell or not data or not data.id then
        return
    end
    local itemData = ItemData.new(data.id, data.id)
    local value = itemData
    local SetSnowGemData = value.SetSnowGemData
    local tbl = { id = data.id }
    tbl.level = data.level or 0
    tbl.advlv = data.advlv or data.starLevel or 0
    tbl.advexp = data.advexp or 0
    SetSnowGemData(value, tbl)
    if data.count and 0 < data.count then
        itemData.num = data.count
    end
    self.itemCell:SetData(itemData)
end

function SnowGemCell:SetName(gemId)
    if not self.nameLabel or not gemId then
        return
    end
    local stoneConfig = Table_SnowStone and Table_SnowStone[gemId]
    if not stoneConfig or not stoneConfig.Name then
        local itemConfig = Table_Item and Table_Item[gemId]
        if not itemConfig or not itemConfig.NameZh then
            self.nameLabel.text = ""
        else
            self.nameLabel.text = itemConfig.NameZh
        end
    else
        self.nameLabel.text = stoneConfig.Name
    end
end

function SnowGemCell:SetLockState(isLocked)
    if not self.lock then
        return
    end
    self.lock:SetActive(isLocked == true)
end

function SnowGemCell:SetSelected(isSelected)
    self.isSelected = isSelected
    if not self.chooseSymbol then
        return
    end
    self.chooseSymbol:SetActive(isSelected == true)
end

function SnowGemCell:IsSelected()
    return self.isSelected
end

function SnowGemCell:GetData()
    return self.data
end

function SnowGemCell:GetGemId()
    return self.data and self.data.id
end

function SnowGemCell:IsUnlocked()
    return self.data and self.data.isUnlocked
end

function SnowGemCell:SetRecommend(isRecommend)
    if not self.recommend then
        return
    end
    self.recommend:SetActive(isRecommend == true)
end

function SnowGemCell:PlayStarUpEffect(oldAdvLv, newAdvLv, onComplete)
    if not self.itemCell or not self.itemCell.snowGemAdvStarSprites then
        if onComplete then
            onComplete()
        end
        return
    end
    if not oldAdvLv then
        oldAdvLv = 0
    end
    if not newAdvLv then
        newAdvLv = 0
    end
    if newAdvLv <= oldAdvLv then
        self.itemCell:SetSnowGemStarsAlpha(newAdvLv)
        if onComplete then
            onComplete()
        end
        return
    end
    self.itemCell:SetSnowGemStarsAlpha(oldAdvLv)
    local starsToUnlock = {}
    for i = oldAdvLv + 1, newAdvLv do
        if i <= 5 then
            table.insert(starsToUnlock, i)
        end
    end
    self:PlayStarUnlockSequence(starsToUnlock, 1, onComplete)
end

function SnowGemCell:PlayStarUnlockSequence(starsToUnlock, index, onComplete)
    if self.isDestroyed or self:ObjIsNil(self.gameObject) then
        self:ClearStarUnlockTick()
        return
    end
    if #starsToUnlock < index then
        self:ClearStarUnlockTick()
        if onComplete then
            onComplete()
        end
        return
    end
    local starIndex = starsToUnlock[index]
    local starGO = self.itemCell
        and self.itemCell.snowGemAdvStars
        and self.itemCell.snowGemAdvStars[starIndex]
    local starSprite = self.itemCell
    if starSprite then
        starSprite = self.itemCell.snowGemAdvStarSprites
        if starSprite then
            starSprite = self.itemCell.snowGemAdvStarSprites[starIndex]
        end
    end
    if not starGO or not starSprite or self:ObjIsNil(starGO) or self:ObjIsNil(starSprite) then
        self:PlayStarUnlockSequence(starsToUnlock, index + 1, onComplete)
    else
        starSprite.alpha = 0
        LeanTween.value(starGO,
            function(v)
                if self.isDestroyed or self:ObjIsNil(starSprite) then
                    return
                end
                starSprite.alpha = v
            end,
            0, 1, 0.15)
        self:PlayUIEffect(EffectMap.UI.SnowGem_StarLevelUp, starGO, true)
        self:ClearStarUnlockTick()
        self.starUnlockTickId = self:GetStarUnlockTickId()
        TimeTickManager.Me():CreateOnceDelayTick(200,
            function()
                if self.isDestroyed or self:ObjIsNil(self.gameObject) then
                    self:ClearStarUnlockTick()
                    return
                end
                self:PlayStarUnlockSequence(starsToUnlock, index + 1, onComplete)
            end,
            self, self.starUnlockTickId)
    end
end

function SnowGemCell:GetStarUnlockTickId()
    return "SnowGemCell_StarUnlock_" .. tostring(math.random(100000, 999999))
end

function SnowGemCell:ClearStarUnlockTick()
    if self.starUnlockTickId then
        TimeTickManager.Me():ClearTick(self.starUnlockTickId)
        self.starUnlockTickId = nil
    end
end

function SnowGemCell:OnDestroy()
    self.isDestroyed = true
    self:ClearStarUnlockTick()
    SnowGemCell.super.OnDestroy(self)
end
