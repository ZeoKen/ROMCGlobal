-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Make/KnightMakeView.txt

autoImport("MakeBaseView")
KnightMakeView = class("KnightMakeView", MakeBaseView)
KnightMakeView.ViewType = MakeBaseView.ViewType

function KnightMakeView:Init()
    self.type = BusinessmanMakeProxy.Skill.Knight
    KnightMakeView.super.Init(self)
end
