-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Make/AlchemistMakeView.txt

autoImport("MakeBaseView")
AlchemistMakeView = class("AlchemistMakeView", MakeBaseView)
AlchemistMakeView.ViewType = MakeBaseView.ViewType

function AlchemistMakeView:Init()
    self.type = BusinessmanMakeProxy.Skill.Alchemist
    AlchemistMakeView.super.Init(self)
end
