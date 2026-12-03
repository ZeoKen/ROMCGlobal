-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/GuildAssetCombineItemCell.txt

autoImport("BaseCombineCell")
GuildAssetCombineItemCell = class("GuildAssetCombineItemCell", BaseCombineCell)
autoImport("GuildAssetItemCell")

function GuildAssetCombineItemCell:Init()
    self:InitCells(10, "GuildAssetItemCell", GuildAssetItemCell)
end
