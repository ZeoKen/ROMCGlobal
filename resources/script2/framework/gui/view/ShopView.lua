-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ShopView.txt

local ShopView = class("ShopView", ContainerView)
autoImport("ShopViewExchangePage")
ShopView.ViewType = UIViewType.NormalLayer

function ShopView:Init()
    self:AddSubView("ShopViewExchangePage", ShopViewExchangePage)
end

function ShopView:CloseTip()

end

function ShopView:OnExit()
    self:CloseTip()
    self.super.OnExit(self)
end

return ShopView
