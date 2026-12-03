-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/GuildAssetItemCell.txt

autoImport("BaseCell")
GuildAssetItemCell = class("GuildAssetItemCell", ItemCell)

function GuildAssetItemCell:Init()
    self.itemObj = self:LoadPreferb("cell/ItemCell", self.gameObject)
    self.itemObj.name = "Common_ItemCell"
    self.itemObj.transform.localPosition = LuaGeometry.GetTempVector3()
    GuildAssetItemCell.super.Init(self)
    self:AddCellClickEvent()
end

function GuildAssetItemCell:SetData(data)
    GuildAssetItemCell.super.SetData(self, data)
end
