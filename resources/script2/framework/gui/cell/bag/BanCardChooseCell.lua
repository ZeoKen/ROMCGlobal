-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/BanCardChooseCell.txt

autoImport("BagCardCell")
BanCardChooseCell = class("BanCardChooseCell", BagCardCell)

function BanCardChooseCell:Init()
    BanCardChooseCell.super.Init(self)
    self.banSymbol = self:FindGO("BanSymbol")
end

function BanCardChooseCell:SetData(data)
    if data == nil then
        self.gameObject:SetActive(false)
        return
    end
    self.gameObject:SetActive(true)
    BanCardChooseCell.super.SetData(self, data)
    self:SetBanSymbol()
end

function BanCardChooseCell:SetCardAlpha()
    if self.data then
        self.widget.alpha = 1
    else
        self.widget.alpha = 0
    end
end

function BanCardChooseCell:SetBanSymbol()
    if self.data then
        local isBan = self.data.isBan or false
        self.banSymbol:SetActive(isBan)
        self.cardSelect:SetActive(isBan)
    else
        self.banSymbol:SetActive(false)
        self.cardSelect:SetActive(false)
    end
end
