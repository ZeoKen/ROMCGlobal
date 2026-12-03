-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/CupModeRankCell.txt

autoImport("WarbandSeasonRankCell")
CupModeRankCell = class("CupModeRankCell", WarbandSeasonRankCell)

function CupModeRankCell:Init()
    self.proxy = CupMode6v6Proxy.Instance
    CupModeRankCell.super.Init(self)
end
