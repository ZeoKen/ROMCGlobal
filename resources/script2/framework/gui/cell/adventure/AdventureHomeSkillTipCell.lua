-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Adventure/AdventureHomeSkillTipCell.txt

autoImport("AdventureHomeSkillCell")
AdventureHomeSkillTipCell = class("AdventureHomeSkillTipCell", AdventureHomeSkillCell)

function AdventureHomeSkillTipCell:FindObjs()
    AdventureHomeSkillTipCell.super.FindObjs(self)
end

function AdventureHomeSkillTipCell:InitEvents()
    self:SetEvent(self.itemContainer.gameObject,
        function()
            self:PassEvent(UICellEvent.OnCellClicked, self)
        end)
end

function AdventureHomeSkillTipCell:SetData(data)
    AdventureHomeSkillTipCell.super.SetData(self, data)
    if not data or not data.skillItemData then
        return
    end
    self.name.text = data.skillItemData.staticData.NameZh or ""
    do
        local skillItemData = data.skillItemData
        if skillItemData.learned then
            self.name.alpha = 0.5
            self.level.alpha = 0.5
        else
            self.name.alpha = 1
            self.level.alpha = 1
        end
    end
end
