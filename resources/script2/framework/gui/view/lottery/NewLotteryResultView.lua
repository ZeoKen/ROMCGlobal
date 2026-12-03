-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Lottery/NewLotteryResultView.txt

autoImport("LotteryResultView")
NewLotteryResultView = class("NewLotteryResultView", LotteryResultView)
NewLotteryResultView.ViewType = UIViewType.PopUpLayer

function NewLotteryResultView:Init()
    self:FindObjs()
    self:InitShow()
    self:AddCloseButtonEvent()
end

function NewLotteryResultView:FindObjs()
    NewLotteryResultView.super.FindObjs(self)
end

function NewLotteryResultView:InitShow()
    NewLotteryResultView.super.InitShow(self)
end
