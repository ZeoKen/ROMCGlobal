-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/WeddingBuyDescCell.txt

local baseCell = autoImport("BaseCell")
WeddingBuyDescCell = class("WeddingBuyDescCell", baseCell)

function WeddingBuyDescCell:Init()
    self:FindObjs()
end

function WeddingBuyDescCell:FindObjs()
    self.content = self.gameObject:GetComponent(UILabel)
end

function WeddingBuyDescCell:SetData(data)
    self.data = data
    if data then
        self.content.text = data
    end
end
