-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/EquipCardCell.txt

autoImport("ItemCardCell")
EquipCardCell = class("EquipCardCell", ItemCardCell)
EquipCardCell.Empty = 0

function EquipCardCell:Init()
    EquipCardCell.super.Init(self)
    self.cardBg = self:FindGO("CardBg")
    self.normalCard = self:FindGO("NormalCard")
    self.chooseSymbol = self:FindGO("ChooseSymbol")
    self.cornors = self:FindGO("Cornors")
    self:AddCellClickEvent()
end

function EquipCardCell:SetData(data)
    if data == nil then
        return
    end
    self.data = data
    if data == EquipCardCell.Empty then
        self.normalCard:SetActive(false)
        self.cardBg:SetActive(true)
    else
        self.normalCard:SetActive(true)
        self.cardBg:SetActive(false)
        EquipCardCell.super.SetData(self, data)
    end
end

function EquipCardCell:SetChoose(b)
    self.chooseSymbol:SetActive(b)
    self.cornors:SetActive(not b)
end
