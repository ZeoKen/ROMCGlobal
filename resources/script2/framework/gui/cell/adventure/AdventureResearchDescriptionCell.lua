-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Adventure/AdventureResearchDescriptionCell.txt

local baseCell = autoImport("BaseCell")
AdventureResearchDescriptionCell = class("AdventureResearchDescriptionCell", baseCell)

function AdventureResearchDescriptionCell:Init()
    self:initView()
end

function AdventureResearchDescriptionCell:initView()
    self.title = self:FindComponent("title", UILabel)
    self.level = self:FindComponent("level", UILabel)
    self.descriptionText = self:FindComponent("descriptionText", UILabel)
    self.icon = self:FindComponent("icon", UISprite)
    self.mask = self:FindGO("mask")
    self.goToCt = self:FindGO("goToCt")
    self:AddClickEvent(self.goToCt,
        function()
            self:PassEvent(MouseEvent.MouseClick, self)
        end)
end

function AdventureResearchDescriptionCell:SetData(data)
    if not data then
        return
    end
    self.data = data
    self.title.text = data.Name
    do
        local menuData = Table_Menu[data.MenuID]
        if not menuData or not menuData.Condition or not menuData.Condition.level then
            self:Hide(self.level.gameObject)
        else
            self.level.text = "LV." .. menuData.Condition.level
        end
        if not data.GotoMode
            or not (0 < #data.GotoMode)
            or not FunctionUnLockFunc.Me():CheckCanOpen(data.MenuID) then
            self:Hide(self.goToCt)
        else
            self:Show(self.goToCt)
        end
        if FunctionUnLockFunc.Me():CheckCanOpen(data.MenuID) then
            self:Hide(self.mask)
        else
            self:Show(self.mask)
        end
        self.descriptionText.text = data.des
        self.icon.spriteName = data.icon
    end
end
