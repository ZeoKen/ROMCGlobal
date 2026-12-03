-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/NoviceShopItemCellType2.txt

autoImport("NoviceShopItemCell")
NoviceShopItemCellType2 = class("NoviceShopItemCellType2", NoviceShopItemCell)
NoviceShopItemCellType2.depositSprite = "mall_bg_07"
NoviceShopItemCellType2.shopSprite = "mall_bg_07"

function NoviceShopItemCellType2:Init()
    NoviceShopItemCellType2.super.Init(self)
    self.soldOutLabel = self:FindGO("SoldOutLabel"):GetComponent(UILabel)
end

function NoviceShopItemCellType2:SetData(data)
    NoviceShopItemCellType2.super.SetData(self, data)
    if not data then
        return
    end
    local gameObject = self.soldOutLabel.gameObject
    gameObject:SetActive(self.leftCount <= 0)
    self.pricePos:SetActive(0 < self.leftCount)
end
