-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/PersonalArtifactResultView.txt

autoImport("BaseItemResultView")
PersonalArtifactResultView = class("PersonalArtifactResultView", BaseItemResultView)
PersonalArtifactResultView.Title = ZhString.PersonalArtifact_ResultTitle
PersonalArtifactResultView.PackageCheck = { 18, 19 }
PersonalArtifactResultView.ViewType = UIViewType.PopUpLayer

function PersonalArtifactResultView:AddListenEvts()
    self:AddListenEvt(ItemEvent.PersonalArtifactUpdate, self.OnItemUpdate)
end
