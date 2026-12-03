-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PackageWalletCombineItemCell.txt

autoImport("BaseCombineCell")
PackageWalletCombineItemCell = class("PackageWalletCombineItemCell", BaseCombineCell)
autoImport("PackageWalletCell")

function PackageWalletCombineItemCell:Init()
    self:InitCells(1, "PackageWalletCell", PackageWalletCell)
end
