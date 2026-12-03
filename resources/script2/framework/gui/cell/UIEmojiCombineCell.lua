-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/UIEmojiCombineCell.txt

autoImport("BaseCombineCell")
autoImport("UIEmojiCell")
UIEmojiCombineCell = class("UIEmojiCombineCell", BaseCombineCell)

function UIEmojiCombineCell:Init()
    self:InitCells(2, "UIEmojiCell", UIEmojiCell)
end
