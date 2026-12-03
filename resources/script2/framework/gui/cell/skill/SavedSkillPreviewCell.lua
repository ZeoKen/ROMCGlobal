-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Skill/SavedSkillPreviewCell.txt

autoImport("ShotCutSkillTip")
autoImport("SkillSaveData")
autoImport("BaseCell")
SavedSkillPreviewCell = class("SavedSkillPreviewCell", BaseCell)

function SavedSkillPreviewCell:Init()
    self.icon = Game.GameObjectUtil:DeepFindChild(self.gameObject, "Icon"):GetComponent(UISprite)
    self.bg = self:FindGO("Bg")
    self.clickObj = self:FindGO("Click")
    self.clickObjBtn = self:FindGO("Click"):GetComponent(UIButton)
    self.bgSp = self.bg:GetComponent(UISprite)

    local function click(obj)
        redlog("click")
        self:DispatchEvent(MouseEvent.MouseClick, self)
    end

    local function press(obj, state)
        redlog("start to press")
        if not state or self.data == nil or self.data.staticData == nil then
            TipsView.Me():HideTip(ShotCutSkillTip)
        elseif ShortCutProxy.Instance:GetUnLockSkillMaxIndex() - self.indexInList < 4 then
            TipsView.Me():ShowStickTip(ShotCutSkillTip, self.data, NGUIUtil.AnchorSide.TopRight,
                self.bgSp, { -203, -20 })
        else
            TipsView.Me():ShowStickTip(ShotCutSkillTip, self.data, NGUIUtil.AnchorSide.TopLeft,
                self.bgSp, { 205, -20 })
        end
    end

    self.longPress = self.clickObj:GetComponent(UILongPress)
    self.longPress.pressEvent = press
    self:SetEvent(self.clickObj, click)
end

function SavedSkillPreviewCell:SetData(skillsavedata)
    self.data = skillsavedata
    if self.data == nil then
        self.icon.spriteName = nil
    elseif self.data.staticData == nil then
        self.icon.spriteName = nil
    else
        local professionType = Table_Class[self.data.profession].Type
        IconManager:SetSkillIconByProfess(self.data.staticData.Icon, self.icon, professionType, true)
    end
end
