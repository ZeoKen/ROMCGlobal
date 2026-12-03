-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/GemEmbedPreview.txt

autoImport("GemEmbedPreviewPage")
GemEmbedPreview = class("GemEmbedPreview", ContainerView)
GemEmbedPreview.ViewType = UIViewType.PopUpLayer

function GemEmbedPreview:Init()
    self.pageContainer = self:FindGO("PageContainer")
    if self.pageContainer then
        self:FindAndDeactivate("UpgradeTab")
        self:FindAndDeactivate("AppraiseTab")
        self:FindAndDeactivate("FunctionTab")
        self:FindAndDeactivate("SecretLandTab")
        self:FindAndDeactivate("TabLineBg")
        self.embedTab = self:FindComponent("EmbedTab", UIToggle)
        self:AddSubView("Preview", GemEmbedPreviewPage)
        return
    end
    LogUtility.Error("Cannot find PageContainer!")
end

function GemEmbedPreview:OnEnter()
    GemEmbedPreview.super.OnEnter(self)
    self.embedTab.value = true
end

function GemEmbedPreview:FindAndDeactivate(name)
    local go = self:FindGO(name)
    if go then
        go:SetActive(false)
        return
    else
        return
    end
end
