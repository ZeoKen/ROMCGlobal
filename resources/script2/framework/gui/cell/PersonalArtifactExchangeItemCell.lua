-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PersonalArtifactExchangeItemCell.txt

autoImport("BagItemCell")
PersonalArtifactExchangeItemCell = class("PersonalArtifactExchangeItemCell", BagItemCell)

function PersonalArtifactExchangeItemCell:SetData(data)
    PersonalArtifactExchangeItemCell.super.SetData(self, data)
    if not data or data.num ~= 0 then
        self:HideMask()
    else
        self:ShowMask()
    end
    if data and data.num == 1 then
        self:UpdateNumLabel("")
        self.numLab.text = 1
    end
end
