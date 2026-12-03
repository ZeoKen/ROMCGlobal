-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ActivityBattlePassItemCell.txt

ActivityBattlePassItemCell = class("ActivityBattlePassItemCell", BagItemCell)

function ActivityBattlePassItemCell:Init()
    local goName = self.gameObject and self.gameObject.name
    if goName and string.find(goName, "ActivityBattlePassItemCell", 1, true) then
        BagItemCell.super.Init(self)
        self:AddCellDoubleClickEvt()
        return
    end
    do
        local obj = self:LoadPreferb("cell/ActivityBattlePassItemCell", self.gameObject)
        if obj then
            self.gameObject = obj
            self.trans = obj.transform
        end
        BagItemCell.super.Init(self)
        self:AddCellDoubleClickEvt()
    end
end

function ActivityBattlePassItemCell:SetPic(itemType, staticData, hasQuench)

end

function ActivityBattlePassItemCell:SetIcon(data)
    ActivityBattlePassItemCell.super.SetIcon(self, data)
    self.icon.width = 70
    self.icon.height = 70
end
