-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/CardMakeNewCell.txt

CardMakeNewCell = class("CardMakeNewCell", ItemCell)

function CardMakeNewCell:Init()
    self.itemContainer = self:FindGO("ItemContainer")
    local obj = self:LoadPreferb("cell/ItemCell", self.itemContainer)
    obj.transform.localPosition = LuaGeometry.GetTempVector3()
    CardMakeNewCell.super.Init(self)
    self:FindObjs()
    self:AddEvts()
end

function CardMakeNewCell:FindObjs()
    self.itemName = self:FindComponent("ItemName", UILabel)
    self.itemType = self:FindComponent("ItemType", UILabel)
    self.choose = self:FindGO("ChooseSymbol")
    self.makeableMark = self:FindGO("Makeable")
    self.inStore = self:FindGO("InStore")
    self.canStore = self:FindGO("CanStore")
end

function CardMakeNewCell:AddEvts()
    self:AddCellClickEvent()
    self:AddClickEvent(self.itemContainer,
        function()
            self:PassEvent(CardMakeEvent.Select, self)
        end)
end

function CardMakeNewCell:SetData(data)
    self.gameObject:SetActive(data ~= nil)
    if not data then
        self.data = data
        return
    end
    CardMakeNewCell.super.SetData(self, data.itemData)
    self.itemType.text = ItemUtil.GetItemTypeName(data.itemData.staticData)
    self.choose:SetActive(data.isChoose)
    self.makeableMark:SetActive(data:IsMakeable())
    do
        local advData = AdventureDataProxy.Instance:GetItemByStaticIDFromBag(data.itemData.staticData.id,
            SceneManual_pb.EMANUALTYPE_CARD)
        if advData then
            local isStored = advData.store == true
            self.inStore:SetActive(isStored)
            local isCanStore = not isStored
                and AdventureDataProxy.Instance:checkFashionCanStore(advData)
                and true
                or false
            self.canStore:SetActive(isCanStore)
        else
            self.inStore:SetActive(false)
            self.canStore:SetActive(false)
        end
        self.data = data
    end
end

function CardMakeNewCell:SetChoose(isChoose)
    if self.data then
        self.data:SetChoose(isChoose)
        self.choose:SetActive(isChoose)
    end
end
