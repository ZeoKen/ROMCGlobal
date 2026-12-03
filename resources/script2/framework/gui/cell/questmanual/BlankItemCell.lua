-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/QuestManual/BlankItemCell.txt

local baseCell = autoImport("BaseCell")
BlankItemCell = class("BlankItemCell", baseCell)

function BlankItemCell:Init()
    self:initView()
end

function BlankItemCell:initView()

end

function BlankItemCell:SetData(data)
    self.data = data
end
