-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/CountDown/UIViewAnnouncement.txt

UIViewAnnouncement = class("UIViewAnnouncement", MaintenanceMsg)

function UIViewAnnouncement:ctor(go)
    self.gameObject = go
    self:Init()
end
