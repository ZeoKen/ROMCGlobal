-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/RichUniqueConfirmView.txt

autoImport("SpriteLabel")
local UniqueConfirmView = autoImport("UniqueConfirmView")
RichUniqueConfirmView = class("RichUniqueConfirmView", UniqueConfirmView)
RichUniqueConfirmView.ViewType = UIViewType.ConfirmLayer

function RichUniqueConfirmView:FindObjs()
    RichUniqueConfirmView.super.FindObjs(self)
    self.contentLabel = Game.GameObjectUtil:DeepFindChild(self.gameObject, "ContentLabel"):GetComponent(UIRichLabel)
    self.contentSpriteLabel = SpriteLabel.CreateAsTable()
    self.contentSpriteLabel:Init(self.contentLabel, nil, 30, 30, true)
end

function RichUniqueConfirmView:FillContent(text)
    if not text then
        text = self.viewdata.content
    end
    local patTai = OverSea.LangManager.Instance():GetLangByKey(ZhString.LangSwitchPanel_Thai)
    if text == nil then
        return
    end
    if string.match(text, patTai) then
        self.contentLabel.trueTypeFont = nil
        self.contentLabel.bitmapFont = self.thaiFont
    else
        self.contentLabel.trueTypeFont = nil
        self.contentLabel.bitmapFont = self.confirmLabel.bitmapFont
    end
    if self.viewdata.lockreason then
        self.contentSpriteLabel:SetText(text .. "\n" .. self.viewdata.lockreason, true)
    else
        self.contentSpriteLabel:SetText(text, true)
    end
    self:ResizeView()
end
