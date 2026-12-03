-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/CardUpgradeMaterialCell.txt

CardUpgradeMaterialCell = class("CardUpgradeMaterialCell", ItemCell)
local TextColorRed = "[c][FF3B35]"

function CardUpgradeMaterialCell:Init()
    local obj = self:LoadPreferb("cell/ItemCell", self.gameObject)
    obj.transform.localPosition = LuaGeometry.GetTempVector3()
    CardUpgradeMaterialCell.super.Init(self)
    self:FindObjs()
    self:AddEvts()
end

function CardUpgradeMaterialCell:FindObjs()
    self.oriPriceLabel = self:FindComponent("OriPrice", UILabel)
end

function CardUpgradeMaterialCell:AddEvts()
    self:AddCellClickEvent()
end

function CardUpgradeMaterialCell:SetData(data)
    if not data then
        self.cellData = data
        return
    end
    CardUpgradeMaterialCell.super.SetData(self, data.itemData)
    do
        local num = data.itemData.num
        local bagNum = 0
        if data.id == GameConfig.MoneyId.Zeny then
            bagNum = MyselfProxy.Instance:GetROB()
        else
            local packageCheck = GameConfig.PackageMaterialCheck.cardupgrade
            bagNum = CardMakeProxy.Instance:GetItemNumAsMaterial(data.id, packageCheck)
        end
        if 1 < num then
            local colorStr = num <= bagNum and "" or TextColorRed
            local str = data.id == GameConfig.MoneyId.Zeny and colorStr .. num .. "[-][/c]"
                or colorStr .. bagNum .. "[-][/c]/" .. num
            self.numLab.text = str
        end
        self:SetIconGrey(bagNum < num)
        local gameObject = self.oriPriceLabel.gameObject
        gameObject:SetActive(num < data.oriNum)
        self.oriPriceLabel.text = string.format(ZhString.CardUpgrade_OriPrice, data.oriNum)
        self.cellData = data
    end
end
