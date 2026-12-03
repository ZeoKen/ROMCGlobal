-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/EquipMemoryItemCell.txt

autoImport("BagItemCell")
EquipMemoryItemCell = class("EquipMemoryItemCell", BagItemCell)

function EquipMemoryItemCell:Init()
    EquipMemoryItemCell.super.Init(self)
    self:AddCellLongPressEvent()
end

function EquipMemoryItemCell:AddCellLongPressEvent()
    local longPress = self.gameObject:GetComponent(UILongPress)
    if longPress then
        function longPress.pressEvent(obj, state)
            if state then
                self:PassEvent(MouseEvent.LongPress, self)
            end
        end

        return
    else
        return
    end
end

function EquipMemoryItemCell:SetData(data)
    EquipMemoryItemCell.super.SetData(self, data)
    self.gameObject:SetActive(self.data ~= nil)
end
