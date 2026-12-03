-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ShopMallExchangeClassifyCell.txt

ShopMallExchangeClassifyCell = class("ShopMallExchangeClassifyCell", ItemCell)

function ShopMallExchangeClassifyCell:Init()
    self.cellContainer = self:FindGO("CellContainer")
    if self.cellContainer then
        local obj = self:LoadPreferb("cell/ItemCell", self.cellContainer)
        obj.transform.localPosition = LuaGeometry.GetTempVector3()
        self.cellContainer:AddComponent(UIDragScrollView)
    end
    ShopMallExchangeClassifyCell.super.Init(self)
    self:FindObjs()
    self:AddCellClickEvent()
    self:AddEvts()
end

function ShopMallExchangeClassifyCell:FindObjs()
    self.name = self:FindGO("Name"):GetComponent(UILabel)
    self.level = self:FindGO("Level"):GetComponent(UILabel)
    self.publicity = self:FindGO("Publicity")
    self.hot = self:FindGO("Hot")
end

local tipData = {}

function ShopMallExchangeClassifyCell:AddEvts()
    self:AddClickEvent(self.cellContainer,
        function()
            tipData.itemdata = self.itemData
            tipData.funcConfig = _EmptyTable
            self:PassEvent(ShopMallEvent.ExchangeClassifyClickIcon, tipData)
        end)
end

function ShopMallExchangeClassifyCell:SetData(data)
    if not data then
        self.data = data
        return
    end
    do
        local itemData = Table_Item[data.id]
        if itemData ~= nil then
            self.name.text = itemData.NameZh
            local exchangeData = Table_Exchange[data.id]
            if not exchangeData or not exchangeData.FashionType then
                if itemData.Level then
                    self.level.gameObject:SetActive(true)
                    self.level.text = "Lv." .. itemData.Level
                else
                    self.level.gameObject:SetActive(false)
                end
            else
                local fashion = GameConfig.Exchange.ExchangeFashion[exchangeData.FashionType]
                if fashion then
                    self.level.gameObject:SetActive(true)
                    self.level.text = fashion
                else
                    errorLog(string.format("ShopMallExchangeClassifyCell SetData : GameConfig.Exchange.ExchangeFashion[%s] = nil",
                        tostring(exchangeData.FashionType)))
                end
            end
        end
        self.itemData = ItemData.new(nil, data.id)
        if self.itemData then
            ShopMallExchangeClassifyCell.super.SetData(self, self.itemData)
        end
        self.publicity:SetActive(data.isPublicity)
        self.hot:SetActive(ShopMallProxy.Instance:CheckHotItem(data.id))
        self.data = data
    end
end
