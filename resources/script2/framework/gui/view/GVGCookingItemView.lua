-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/GVGCookingItemView.txt

local BaseCell = autoImport("BaseCell")
GVGCookingItemView = class("GVGCookingItemView", BaseCell)

function GVGCookingItemView:Init()
    self.m_uiTxtDesc = self:FindGO("uiImgDesc"):GetComponent(UILabel)
end

function GVGCookingItemView:OnExit()

end

function GVGCookingItemView:SetData(value)
    self.m_uiTxtDesc.text = value
end
