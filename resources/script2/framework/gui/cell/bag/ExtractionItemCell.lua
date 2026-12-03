-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/ExtractionItemCell.txt

autoImport("BagItemCell")
ExtractionItemCell = class("ExtractionItemCell", BagItemCell)

function ExtractionItemCell:Init()
    ExtractionItemCell.super.Init(self)
    self.activatedGO = self:FindGO("Activated")
end

function ExtractionItemCell:SetData(data)
    ExtractionItemCell.super.SetData(self, data)
    if not data or not data.IsExtractionActive or not data:IsExtractionActive() then
        self.activatedGO:SetActive(false)
    else
        self.activatedGO:SetActive(true)
    end
end
