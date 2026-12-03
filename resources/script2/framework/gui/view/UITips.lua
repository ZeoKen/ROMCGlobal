-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/UITips.txt

local UITips = class("Charactor", BaseView)

function UITips:Init()
    self.contentLabel = Game.GameObjectUtil:DeepFindChild(self.gameObject, "contentLabel"):GetComponent(UILabel)
end

function UITips:SetString(value)
    if self.contentLabel ~= nil then
        self.contentLabel.text = tostring(value)
    end
end

return UITips
