-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Make/HollgrehennMakeView.txt

autoImport("MakeBaseView")
HollgrehennMakeView = class("HollgrehennMakeView", MakeBaseView)
HollgrehennMakeView.ViewType = MakeBaseView.ViewType

function HollgrehennMakeView:Init()
    self.type = BusinessmanMakeProxy.Skill.Hollgrehenn
    HollgrehennMakeView.super.Init(self)
end
