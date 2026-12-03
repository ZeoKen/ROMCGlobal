-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/SceneName/SceneNameView.txt

local SceneNameView = class("SceneNameView", ContainerView)
autoImport("LowBloodBlinkView")
autoImport("PlayerSingView")
SceneNameView.ViewType = UIViewType.SceneNameLayer
autoImport("PlayerBottomView")
autoImport("SceneQuestSymbolView")
autoImport("ScenePlayerRevive")
autoImport("FullScreenEffectView")

function SceneNameView:Init()
    self:AddSubView("PlayerSingView", PlayerSingView)
    self:AddSubView("PlayerBottomView", PlayerBottomView)
    self:AddSubView("SceneQuestSymbolView", SceneQuestSymbolView)
    self:AddSubView("ScenePlayerRevive", ScenePlayerRevive)
end

return SceneNameView
