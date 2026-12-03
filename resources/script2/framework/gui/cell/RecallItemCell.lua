-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/RecallItemCell.txt

RecallItemCell = class("RecallItemCell", ItemCell)

function RecallItemCell:Init()
    local obj = self:LoadPreferb("cell/ItemCell", self.gameObject)
    obj.transform.localPosition = LuaGeometry.GetTempVector3()
    RecallItemCell.super.Init(self)
    self:AddClickEvent(self.gameObject,
        function()
            self:PassEvent(MouseEvent.MouseClick, self)
        end)
end

function RecallItemCell:SetData(data)
    self.data = data
    if data ~= nil then
        local itemData = ItemData.new("RecallItemCell", data.id)
        itemData.num = data.num
        RecallItemCell.super.SetData(self, itemData)
    end
end
