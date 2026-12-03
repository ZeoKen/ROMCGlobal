-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Home/HomePersonalPictureWallCell.txt

autoImport("PersonalPictureWallCell")
HomePersonalPictureWallCell = class("HomePersonalPictureWallCell", PersonalPictureWallCell)

function HomePersonalPictureWallCell:CheckBoxButtonEvent()

end

function HomePersonalPictureWallCell:SetDataPassEvent()
    self:PassEvent(PersonalPicturePanel.GetPersonPicThumbnail, self)
    self:PassEvent(HomePersonalPicturePanel.CheckCurPicIsShow, self)
end
