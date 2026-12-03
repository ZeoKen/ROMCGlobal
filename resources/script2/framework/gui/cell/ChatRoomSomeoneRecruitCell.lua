-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ChatRoomSomeoneRecruitCell.txt

autoImport("ChatRoomRecruitCell")
ChatRoomSomeoneRecruitCell = reusableClass("ChatRoomSomeoneRecruitCell", ChatRoomRecruitCell)
ChatRoomSomeoneRecruitCell.rid = ResourcePathHelper.UICell("ChatRoomSomeoneRecruitCell")

function ChatRoomSomeoneRecruitCell:CreateSelf(parent)
    if parent then
        self.gameObject = self:CreateObj(ChatRoomSomeoneRecruitCell.rid, parent)
    end
end
