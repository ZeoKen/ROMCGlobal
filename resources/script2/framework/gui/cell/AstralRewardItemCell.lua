-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/AstralRewardItemCell.txt

autoImport("ItemCell")
AstralRewardItemCell = class("AstralRewardItemCell", ItemCell)

function AstralRewardItemCell:InitItemCell()
    AstralRewardItemCell.super.InitItemCell(self)
    self:AddCellClickEvent()
    self:SetDefaultBgSprite(nil, "com_icon_bottom2")
end

function AstralRewardItemCell:UpdateNumLabel(scount, x, y, z)
    AstralRewardItemCell.super.UpdateNumLabel(self, scount, x, y, z)
    if self.numLabTrans then
        local localPosition, localPosition2, localPosition3 = LuaGameObject.GetLocalPosition(self.numLabTrans)
        z = localPosition3
        x = localPosition
        self.numLabTrans.localPosition = LuaGeometry.GetTempVector3(x, -42, z)
    end
end
