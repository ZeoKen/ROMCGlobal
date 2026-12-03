-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/MiniMapWorldQuestButton.txt

MiniMapWorldQuestButton = class("MiniMapWorldQuestButton", BaseCell)

function MiniMapWorldQuestButton:Init()
    self.sprIcon = self.gameObject:GetComponent(UISprite)
    self:AddCellClickEvent()
end

function MiniMapWorldQuestButton:SetData(data)
    self.questId = data
end
