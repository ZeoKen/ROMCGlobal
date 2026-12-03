-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ShopSaleItemPage.txt

autoImport("WrapCellHelper")
autoImport("ShopSaleItemCell")
ShopSaleItemPage = class("ShopSaleItemPage", SubView)
local temp = {}
temp.stDatas = {}

function ShopSaleItemPage:OnEnter()
    ShopSaleItemPage.super.OnEnter(self)
    self:InitShow()
end

function ShopSaleItemPage:OnExit()
    local datas = self:ShopSaleData()
    for i = #datas, 1, -1 do
        local data = datas[i]
        if data then
            ShopSaleProxy.Instance:RemoveOutWaitSaleItems(data.guid, data.nums)
        end
    end
    ShopSaleItemPage.super.OnExit(self)
end

function ShopSaleItemPage:Init()
    self:FindObjs()
    self:AddEvts()
end

function ShopSaleItemPage:FindObjs()
    self.LeftBord = self:FindGO("LeftBord")
    self.ItemScrollView = self:FindGO("ItemScrollView", self.LeftBord):GetComponent(UIScrollView)
    self.totalCostIcon = self:FindGO("totalCostIcon", self.LeftBord):GetComponent(UISprite)
    self.totalCostNums = self:FindGO("totalCostNums", self.LeftBord):GetComponent(UILabel)
    self.SaleButton = self:FindGO("SaleButton", self.LeftBord)
    self.nonetip = self:FindGO("NoneTip", self.LeftBord)
    self.leftBg = self:FindComponent("leftBg", UISprite)
    self.salePrice = self:FindGO("SalePrice", self.LeftBord)
    self.salePriceTip = self:FindGO("Tip", self.salePrice):GetComponent(UILabel)
    IconManager:SetItemIcon(Table_Item[100].Icon, self.totalCostIcon)
end

function ShopSaleItemPage:ShopSaleData()
    return ShopSaleProxy.Instance.waitSaleItems
end

function ShopSaleItemPage:UpdateShopSaleInfo(datas)
    if datas == nil then
        datas = self:ShopSaleData()
    end
    self.itemCtl:ResetDatas(datas)
    self.nonetip:SetActive(#datas == 0)
    local discount = 0.2
    local totalCost, _, discountPureTotalCost = ShopSaleProxy.Instance:GetTotalPrice()
    local discount2, discountCount = ShopSaleProxy.Instance:GetTotalSellDiscount(discountPureTotalCost)
    self.totalCostNums.text = StringUtil.NumThousandFormat(totalCost + discountCount)
    self:UpdateSale(discount2, discountCount)
    local canMove = 3 < #datas
    if not canMove then
        self.ItemScrollView:ResetPosition()
    end
end

function ShopSaleItemPage:ResetPosition()
    self.ItemScrollView:ResetPosition()
end

function ShopSaleItemPage:UpdateSale(discount, totalCost)
    local isDiscount = discount ~= 0
    self.salePrice:SetActive(isDiscount)
    if isDiscount then
        self.salePriceTip.text = string.format(ZhString.ShopSale_SellExpensive, discount * 100,
            StringUtil.NumThousandFormat(totalCost))
    end
end

function ShopSaleItemPage:HandleClickCanelSale(cellctl)
    if cellctl and cellctl.data then
        ShopSaleProxy.Instance:RemoveOutWaitSaleItems(cellctl.data.guid, cellctl.data.nums)
        self:UpdateShopSaleInfo()
        self.container.ShopSaleBagPage.itemlist:UpdateList(true)
        self.container.ShopSaleBagPage.walletPage.itemlist:UpdateList(true)
    end
end

function ShopSaleItemPage:HandleClickIconSprite(cellctl)
    if cellctl.bagData then
        local tipData = { itemdata = cellctl.bagData, funcConfig = {} }
        self:ShowItemTip(tipData, self.leftBg, NGUIUtil.AnchorSide.Right, { -200, 0 })
    else
        errorLog("ShopSaleItemPage:HandleClickIconSprite cellctl.bagData = nil")
    end
end

function ShopSaleItemPage:AddEvts()
    self:AddClickEvent(self.SaleButton,
        function(g)
            self:ClickSaleButton(g)
        end)
    local saleGrid = self:FindGO("saleGrid", self.LeftBord):GetComponent(UIGrid)
    self.itemCtl = UIGridListCtrl.new(saleGrid, ShopSaleItemCell, "ShopSaleItemCell")
    self.itemCtl:AddEventListener(ShopSaleEvent.canelSale, self.HandleClickCanelSale, self)
    self.itemCtl:AddEventListener(ShopSaleEvent.SelectIconSprite, self.HandleClickIconSprite, self)
end

function ShopSaleItemPage:InitShow()
    local viewdata = self.viewdata and self.viewdata.viewdata
    self.npc = viewdata and viewdata.npcdata
    self.npcId = self.npc and self.npc.data and self.npc.data.id or 0
    self:UpdateShopSaleInfo()
    self:ResetPosition()
end

function ShopSaleItemPage:ClickSaleButton(go)
    if 0 < #ShopSaleProxy.Instance.waitSaleItems then
        local _ShopSaleProxy = ShopSaleProxy.Instance
        TableUtility.ArrayClear(temp.stDatas)
        local npcId = self.npcId or 0
        temp.npcId = npcId
        for i = 1, #_ShopSaleProxy.waitSaleItems do
            local data = _ShopSaleProxy:GetItemByGuid(_ShopSaleProxy.waitSaleItems[i].guid)
            if data and data.staticData then
                TableUtility.ArrayPushBack(temp.stDatas, data.staticData)
            end
        end
        FunctionSecurity.Me():SellItem_Shop(function(arg)
                local isSaleConfirmMsg = ShopSaleProxy.Instance:IsSaleConfirmMsg()
                if isSaleConfirmMsg then
                    MsgManager.ConfirmMsgByID(1405,
                        function()
                            ServiceItemProxy.Instance:CallSellItem(arg and arg.npcId or 0)
                        end,
                        nil)
                else
                    ServiceItemProxy.Instance:CallSellItem(arg and arg.npcId or 0)
                end
            end,
            temp)
    else
        MsgManager.FloatMsgTableParam(nil, ZhString.ShopSale_notItems)
    end
end

function ShopSaleItemPage:HandleItemUpdate()
    ShopSaleProxy.Instance.waitSaleItems = {}
    ShopSaleProxy.Instance.waitSaleItemsDic = {}
    self:UpdateShopSaleInfo()
end
