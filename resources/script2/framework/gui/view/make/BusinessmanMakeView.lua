-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Make/BusinessmanMakeView.txt

autoImport("MakeBaseView")
BusinessmanMakeView = class("BusinessmanMakeView", MakeBaseView)
BusinessmanMakeView.ViewType = MakeBaseView.ViewType

function BusinessmanMakeView:Init()
    self.type = BusinessmanMakeProxy.Skill.Businessman
    BusinessmanMakeView.super.Init(self)
end
