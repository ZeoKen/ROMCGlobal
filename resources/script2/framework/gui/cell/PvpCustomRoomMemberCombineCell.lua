-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PvpCustomRoomMemberCombineCell.txt

autoImport("BaseCombineCell")
autoImport("PvpCustomRoomMemberCell")
PvpCustomRoomMemberCombineCell = class("PvpCustomRoomMemberCombineCell", BaseCombineCell)

function PvpCustomRoomMemberCombineCell:Init()
    self:InitCells(2, "PvpCustomRoomMemberCell", PvpCustomRoomMemberCell)
end
