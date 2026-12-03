-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/ItemExtractMatCell.txt

autoImport("MaterialSelectItemNewCell")
ItemExtractMatCell = class("ItemExtractMatCell", MaterialSelectItemNewCell)

function ItemExtractMatCell:InitCell()
    ItemExtractMatCell.super.InitCell(self)
    self.addIcon:SetActive(false)
end

function ItemExtractMatCell:UpdateSelect()
    local selectedCount = 0
    if not self.selectedReference or type(self.data) ~= "table" then
        self.selectedCount = selectedCount
        self:UpdateSelectedCount()
        return
    end
    selectedCount = selectedCount
        + (BagItemCell.CheckData(self.data) and self.selectedReference[self.data.staticData.id] or 0)
    self.selectedCount = selectedCount
    self:UpdateSelectedCount()
end

function ItemExtractMatCell:UpdateSelectedCount()
    self:HideMask()
    self.selected:SetActive(false)
    local hasData = BagItemCell.CheckData(self.data)
    self:TrySetShowDeselect(hasData and 0 < self.selectedCount)
    self:SetFavoriteTipActive(false)
    if hasData then
        self:UpdateNumLabel(tostring(self.selectedCount))
    end
end
