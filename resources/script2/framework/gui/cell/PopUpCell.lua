-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PopUpCell.txt

local BaseCell = autoImport("BaseCell")
PopUpCell = class("PopUpCell", BaseCell)

function PopUpCell:Init()
    self.label = self:FindComponent("Label", UIRichLabel)
    self.labelSL = SpriteLabel.new(self.label, nil, 36, 36, false)
    self.Img = self:FindComponent("Img", UISprite)
    self.boxCollider = self.gameObject:GetComponent(BoxCollider)
    self:AddCellClickEvent()
end

function PopUpCell:SetData(data)
    self.data = data
    self.labelSL:SetText(data.Name, true)
    self.labelSL:SetLabelColor(PopupCombineCell.ChooseColorConfig.ChooseColor)
end

function PopUpCell:SetBoxCllider(var)
    if self.boxCollider then
        self.boxCollider.enabled = var
        return
    else
        return
    end
end
