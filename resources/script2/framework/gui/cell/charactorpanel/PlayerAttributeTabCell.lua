-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/CharactorPanel/PlayerAttributeTabCell.txt

autoImport("BaseCell")
autoImport("BaseAttributeReCell")
autoImport("AttributeTabCell")
autoImport("PlayerAttriButeCell")
PlayerAttributeTabCell = class("PlayerAttributeTabCell", AttributeTabCell)

function PlayerAttributeTabCell:setPreferenceShow()

end

function PlayerAttributeTabCell:initData()
    if self.baseGridList then
        return
    end
    if 2 < self.data.id then
        self.baseGridList = UIGridListCtrl.new(self.grid, PlayerAttriButeCell, "BaseAttributeCell")
        self.grid.columns = 1
    else
        self.grid.columns = 2
        self.baseGridList = UIGridListCtrl.new(self.grid, PlayerAttriButeCell, "BaseAttrCell")
    end
end
