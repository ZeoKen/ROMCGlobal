-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/LotterySpaceTimeCell.txt

autoImport("LotteryMagicDetailCell")
LotterySpaceTimeCell = class("LotterySpaceTimeCell", LotteryMagicDetailCell)

function LotterySpaceTimeCell:GetRateShowConfig()
    return GameConfig.Lottery.SpaceTimeLotteryRateShow
end
