-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/FoodMaterilaCell.txt

local BaseCell = autoImport("BaseCell")
FoodMaterilaCell = class("FoodMaterilaCell", BaseCell)
FoodMaterilEvent = { LongPress = "FoodMateril_LongPress" }

function FoodMaterilaCell:Init()
    self.icon = self.gameObject:GetComponent(UISprite)
    self.countLabel = self:FindComponent("Count", UILabel)
    self:AddCellClickEvent()
    local removeLongPress = self.gameObject:GetComponent(UILongPress)

    function removeLongPress.pressEvent(obj, state)
        self:PassEvent(FoodMaterilEvent.LongPress, { state, self })
    end
end

function FoodMaterilaCell:SetData(data)
    self.data = data
    local sData = Table_Item[data.itemId]
    if not sData then
        self.countLabel.text = data.num
        return
    end
    if not IconManager:SetItemIcon(sData.Icon, self.icon) then
        IconManager:SetItemIcon("item_45001", self.icon)
    end
    self.icon:MakePixelPerfect()
    self.countLabel.text = data.num
end
