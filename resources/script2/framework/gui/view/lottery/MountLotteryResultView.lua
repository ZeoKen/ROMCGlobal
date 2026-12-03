-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Lottery/MountLotteryResultView.txt

autoImport("LotteryResultView")
MountLotteryResultView = class("MountLotteryResultView", LotteryResultView)
MountLotteryResultView.ViewType = UIViewType.PopUpLayer

function MountLotteryResultView:Init()
    self:FindObjs()
    self:InitShow()
    self:AddCloseButtonEvent()
end
