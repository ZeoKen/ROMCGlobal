-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ShopMallExchangeSearchCell.txt

local baseCell = autoImport("BaseCell")
ShopMallExchangeSearchCell = class("ShopMallExchangeSearchCell", baseCell)
ShopMallExchangeSearchCell.DeleteHistoryEvent = "ShopMallExchangeSearchCell_DeleteHistoryEvent"

function ShopMallExchangeSearchCell:Init()
    self.name = self:FindGO("Name"):GetComponent(UILabel)
    self.deleteBtn = self:FindGO("DeleteBtn")
    self:AddClickEvent(self.deleteBtn,
        function()
            self:PassEvent(ShopMallExchangeSearchCell.DeleteHistoryEvent, self)
        end)
    self:AddCellClickEvent()
end

function ShopMallExchangeSearchCell:SetDeleteBtnActive(active)
    self.deleteBtn:SetActive(active)
end

function ShopMallExchangeSearchCell:SetData(data)
    self.data = data
    if not data then
        return
    end
    self.itemData = Table_Exchange[data]
    if self.itemData and self.itemData.NameZh then
        self.name.text = self.itemData.NameZh
        UIUtil.WrapLabel(self.name)
    end
end
