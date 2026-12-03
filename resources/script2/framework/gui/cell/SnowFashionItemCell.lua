-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/SnowFashionItemCell.txt

autoImport("BagFashionItemCell")
SnowFashionItemCell = class("SnowFashionItemCell", BagFashionItemCell)

function SnowFashionItemCell:Init()
    SnowFashionItemCell.super.Init(self)
    self:FindSnowFashionObjs()
end

function SnowFashionItemCell:FindSnowFashionObjs()
    self.unlock = self:FindGO("Lock")
    if self.unlock then
        self:Hide(self.unlock)
    end
end

function SnowFashionItemCell:SetData(data)
    local itemData, fashionData = nil
    if type(data) ~= "table" then
        self.fashionData = fashionData
        SnowFashionItemCell.super.SetData(self, itemData)
        self:UpdateLockState()
        self:UpdateEquippedState()
        self:RegisterGuide(data)
        return
    end
    if data.fashionData then
        fashionData = data.fashionData
        itemData = data.itemData
    elseif data.staticData then
        itemData = data
    end
    self.fashionData = fashionData
    SnowFashionItemCell.super.SetData(self, itemData)
    self:UpdateLockState()
    self:UpdateEquippedState()
    self:RegisterGuide(data)
end

function SnowFashionItemCell:RegisterGuide(data)
    local guideTarget = self:FindGO("Common_BagItemCell") or self.gameObject
    self:AddOrRemoveGuideId(guideTarget)
    if data and data.fashionData and data.fashionData.id == 10 then
        self:AddOrRemoveGuideId(guideTarget, 565)
    end
end

function SnowFashionItemCell:UpdateLockState()
    if not self.unlock then
        return
    end
    if not self.fashionData or self.fashionData.isUnlocked then
        self.unlock:SetActive(false)
    else
        self.unlock:SetActive(true)
    end
end

function SnowFashionItemCell:RefreshStatus()
    SnowFashionItemCell.super.RefreshStatus(self)
    self:UpdateEquippedState()
end

function SnowFashionItemCell:UpdateEquippedState()
    if not self.objInUse then
        return
    end
    if not self.fashionData or not self.fashionData.isEquipped then
        self.objInUse:SetActive(false)
    else
        self.objInUse:SetActive(true)
    end
end
