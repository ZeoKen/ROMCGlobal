-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/AbyssQuestHelpCell.txt

AbyssQuestHelpCell = class("AbyssQuestHelpCell", BaseCell)

function AbyssQuestHelpCell:Init()
    self.icon = self.gameObject:GetComponent(UIMultiSprite)
end

function AbyssQuestHelpCell:SetData(data)
    if data then
        self.icon.CurrentState = data
    end
end
