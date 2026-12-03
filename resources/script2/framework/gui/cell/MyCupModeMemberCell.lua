-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/MyCupModeMemberCell.txt

autoImport("MyWarbandMemberCell")
MyCupModeMemberCell = class("MyCupModeMemberCell", MyWarbandMemberCell)

function MyCupModeMemberCell:Init()
    MyCupModeMemberCell.super.Init(self)
    self.proxy = CupMode6v6Proxy.Instance
end
