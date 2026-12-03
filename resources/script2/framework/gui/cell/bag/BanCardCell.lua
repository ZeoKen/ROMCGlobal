-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/BanCardCell.txt

autoImport("BagCardCell")
BanCardCell = class("BanCardCell", BagCardCell)

function BanCardCell:Init()
    BanCardCell.super.Init(self)
    self.plusSymbol = self:FindGO("PlusSymbol")
    self.banSymbol = self:FindGO("BanSymbol")
end

function BanCardCell:SetData(data)
    BanCardCell.super.SetData(self, data)
    self:SetPlusSymbol()
    self:SetBanSymbol()
end

function BanCardCell:SetPlusSymbol()
    if self.data then
        self.plusSymbol:SetActive(false)
    else
        self.plusSymbol:SetActive(true)
    end
end

function BanCardCell:SetCardAlpha()
    self.widget.alpha = 1
end

function BanCardCell:SetBanSymbol()
    if self.data then
        local isBan = self.data.isBan or false
        self.banSymbol:SetActive(isBan)
    else
        self.banSymbol:SetActive(false)
    end
end
