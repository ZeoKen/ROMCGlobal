-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/CardUpgradeCell.txt

CardUpgradeCell = class("CardUpgradeCell", ItemCell)
local NormalPosX = -142
local UpgradePosX = -107

function CardUpgradeCell:Init()
    self.itemContainer = self:FindGO("ItemContainer")
    local obj = self:LoadPreferb("cell/ItemCell", self.itemContainer)
    obj.transform.localPosition = LuaGeometry.GetTempVector3()
    CardUpgradeCell.super.Init(self)
    self:FindObjs()
end

function CardUpgradeCell:FindObjs()
    local bg = self:FindComponent("Bg", UISprite)
    self.height = bg.height
    self.itemName = self:FindComponent("ItemName", UILabel)
    self.choose = self:FindGO("ChooseSymbol")
    self.descLabel = self:FindComponent("Desc", UILabel)
    self.levelLabel = self:FindComponent("Level", UILabel)
    self:AddCellClickEvent()
    local longPress = self.itemContainer:GetComponent(UILongPress)
    if longPress then
        function longPress.pressEvent(obj, isPress)
            if isPress then
                self:PassEvent(MouseEvent.LongPress, self)
            end
        end
    end
end

function CardUpgradeCell:SetData(data)
    if not data then
        self.data = data
        return
    end
    do
        local itemData = data.itemData
        if not itemData then
            self.data = data
            return
        end
        CardUpgradeCell.super.SetData(self, itemData)
        self.itemName.text = itemData.staticData and itemData.staticData.NameZh or ""
        local x, y, z = LuaGameObject.GetLocalPositionGO(self.itemName.gameObject)
        local bufferIds = itemData.cardInfo.BuffEffect.buff
        if not itemData.cardLv or not (0 < itemData.cardLv) then
            self.levelLabel.text = ""
            LuaGameObject.SetLocalPositionGO(self.itemName.gameObject, NormalPosX, y, z)
        else
            self.levelLabel.text = string.format("+%s", itemData.cardLv)
            LuaGameObject.SetLocalPositionGO(self.itemName.gameObject, UpgradePosX, y, z)
            if Game.CardUpgradeMap and Game.CardUpgradeMap[itemData.cardInfo.id] then
                local cfg = Game.CardUpgradeMap[itemData.cardInfo.id][itemData.cardLv]
                if cfg and cfg.BuffEffect then
                    bufferIds = cfg.BuffEffect
                end
            end
        end
        self:SetCardGrey(itemData.num <= 0)
        if bufferIds then
            local descStr = ""
            for i = 1, #bufferIds do
                local str = ItemUtil.getBufferDescById(bufferIds[i])
                if not StringUtil.IsEmpty(str) then
                    descStr = descStr .. str
                    if i < #bufferIds then
                        descStr = descStr .. "\n"
                    end
                end
            end
            self.descLabel.text = descStr
            UIUtil.WrapLabel(self.descLabel)
        end
        if self.cardItem then
            self.cardItem:ShowCardLv(false)
        end
        self.data = data
    end
end

function CardUpgradeCell:SetChoose(isChoose)
    self.choose:SetActive(isChoose)
end
