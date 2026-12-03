-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/SnowGemActiveCell.txt

SnowGemActiveCell = class("SnowGemActiveCell", BaseCell)

function SnowGemActiveCell:Init()
    SnowGemActiveCell.super.Init(self)
    self.effectVisible = true
    self:FindObjs()
end

function SnowGemActiveCell:FindObjs()
    self.effectContainer = self:FindGO("EffectContainer")
    self.icon = self:FindComponent("Icon", UISprite)
    self.levelBG = self:FindGO("LevelBG")
    if self.levelBG then
        self.levelLabel = self:FindComponent("Level", UILabel, self.levelBG)
    end
    self.starGridGO = self:FindGO("StarGrid")
    self.starGrid = self.starGridGO:GetComponent(UIGrid)
    if not self.starGrid then
        return
    end
    self.stars = {}
    for i = 1, 5 do
        local star = self:FindGO("Star" .. i, self.starGridGO)
        if star then
            self.stars[i] = star
        end
    end
end

function SnowGemActiveCell:SetData(data)
    self.data = data
    if not data or not data.id or data.id <= 0 then
        self:HideCell()
        return
    end
    self:ShowCell()
    self:SetIcon(data.id)
    self:SetLevel(data.level or 1)
    self:SetStarLevel(data.starLevel or 0)
end

function SnowGemActiveCell:HideCell()
    if self.gameObject then
        self.gameObject:SetActive(false)
    end
end

function SnowGemActiveCell:ShowCell()
    if self.gameObject then
        self.gameObject:SetActive(true)
    end
end

function SnowGemActiveCell:SetIcon(itemId)
    if not self.icon or not itemId then
        return
    end
    local itemConfig = Table_Item[itemId]
    if not itemConfig or not itemConfig.Icon then
        IconManager:SetItemIconById(itemId, self.icon)
        self.icon:MakePixelPerfect()
    else
        IconManager:SetItemIcon(itemConfig.Icon, self.icon)
        self.icon:MakePixelPerfect()
    end
end

function SnowGemActiveCell:SetLevel(level)
    if not self.levelLabel then
        return
    end
    self.levelLabel.text = tostring(level or 1)
end

function SnowGemActiveCell:SetStarLevel(starLevel)
    if not self.stars then
        return
    end
    if not starLevel then
        starLevel = 0
    end
    for i = 1, 5 do
        if self.stars[i] then
            local star = self.stars[i]
            star:SetActive(i <= starLevel)
        end
    end
    self.starGrid:Reposition()
end

function SnowGemActiveCell:GetData()
    return self.data
end

function SnowGemActiveCell:ClearData()
    self.data = nil
    self:HideCell()
    self:ClearEffect()
end

function SnowGemActiveCell:SetEquipRefineLv(refineLv, isActive)
    if not self.effectContainer then
        return
    end
    self:ClearEffect()
    if not isActive then
        return
    end
    self.slotEffect = self:PlayUIEffect(EffectMap.UI.SnowGem_SlotGrade2, self.effectContainer)
    if not self.slotEffect then
        return
    end
    self.slotEffect:SetActive(self.effectVisible ~= false)
end

function SnowGemActiveCell:SetEffectVisible(visible)
    self.effectVisible = visible == true
    if self.slotEffect and self.slotEffect:Alive() then
        self.slotEffect:SetActive(self.effectVisible)
    end
end

function SnowGemActiveCell:ClearEffect()
    if self.slotEffect and self.slotEffect:Alive() then
        self.slotEffect:Destroy()
    end
    self.slotEffect = nil
end
