-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/DisneySongCombineCell.txt

autoImport("DisneySongCell")
autoImport("BaseCombineCell")
DisneySongCombineCell = class("DisneySongCombineCell", BaseCombineCell)
autoImport("DisneySongCell")

function DisneySongCombineCell:Init()
    self:InitCells(3, "DisneySongCell", DisneySongCell)
end
