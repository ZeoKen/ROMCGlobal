-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ColliderView.txt

ColliderView = class("ColliderView", BaseView)
ColliderView.ViewType = UIViewType.VideoLayer

function ColliderView:Init()
    self:AddListenEvt(UIEvent.CloseUI, self.CloseUI)
    self:InitView()
end

function ColliderView:InitView()
    self.sprite = self:FindComponent("Sprite", UISprite)
    self.color = self.viewdata.viewdata or Color(0, 0, 0, 0.00392156862745098)
    self.sprite.color = self.color
end

function ColliderView:CloseUI(note)
    local viewConfig
    if note and note.body and viewConfig == PanelConfig.ColliderView then
        self:CloseSelf()
    end
end
