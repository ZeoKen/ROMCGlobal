-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/UISubViewControllerZenyList.txt

autoImport("UIListItemViewControllerZenyShopItem")
UISubViewControllerZenyList = class("UISubViewControllerZenyList", SubView)
local reusableArray = {}

function UISubViewControllerZenyList:Init()

end

function UISubViewControllerZenyList:OnExit()
    self:CancelListenServerResponse()
    if self.itemsController == nil then
        return
    end
    for i = 1, #self.itemsController do
        self.itemsController[i]:OnExit()
    end
end

function UISubViewControllerZenyList:MyInit()
    self.gameObject = self:LoadPreferb("view/UISubViewZenyList", nil, true)
    self.gameObject.transform.localPosition = LuaGeometry.GetTempVector3(-400, -74, 0)
    self:GetGameObjects()
    self:LoadView()
    self:RequestQueryChargeVirgin()
    self.isInit = true
end

function UISubViewControllerZenyList:GetGameObjects()
    self.goItemsList = self:FindGO("ShopItemsList", self.gameObject)
    self.goItemsRoot = self:FindGO("ItemsRoot", self.goItemsList)
end

function UISubViewControllerZenyList:LoadView()
    self.uiGridOfItems = self.goItemsRoot:GetComponent(UIGrid)
    if self.listControllerOfItems == nil then
        self.listControllerOfItems = UIGridListCtrl.new(self.uiGridOfItems,
            UIListItemViewControllerZenyShopItem, "UIListItemZenyShopItem")
    end
    TableUtility.ArrayClear(reusableArray)
    for k, v in pairs(Table_Deposit) do
        if v.Type == 1 and v.Switch == 1 and v.ActivityDiscount ~= 1 then
            table.insert(reusableArray, k)
        end
    end
    table.sort(reusableArray,
        function(x, y)
            if x == nil or y == nil then
                return false
            end
            return x < y
        end)
    self.listControllerOfItems:ResetDatas(reusableArray)
    self.itemsController = self.listControllerOfItems:GetCells()
end

function UISubViewControllerZenyList:ListenServerResponse()
    EventManager.Me():AddEventListener(ServiceEvent.UserEventChargeNtfUserEvent,
        self.OnReceivePurchaseSuccess, self)
end

function UISubViewControllerZenyList:CancelListenServerResponse()
    EventManager.Me():RemoveEventListener(ServiceEvent.UserEventChargeNtfUserEvent,
        self.OnReceivePurchaseSuccess, self)
end

function UISubViewControllerZenyList:RequestQueryChargeVirgin()
    ServiceSessionSocialityProxy.Instance:CallQueryChargeVirginCmd()
end

function UISubViewControllerZenyList:OnReceivePurchaseSuccess(message)
    local messageContent = message
    local confID = messageContent.dataid
    if not confID or not (0 < confID) or conf.Type ~= 1 or not self.itemsController then
        return
    end
    for _, v in pairs(self.itemsController) do
        local itemController = v
        if itemController.productID == confID or itemController.activityProductID == confID then
            if itemController.isActivity then
                itemController:OpenPurchaseSwitch()
                itemController.timerForPurchaseSwitch:StopTick()
            end
            self:CachePurchasedItem(confID)
            break
        end
    end
end

function UISubViewControllerZenyList:CachePurchasedItem(shopItem)
    if self.purchasedItems == nil then
        self.purchasedItems = {}
    end
    table.insert(self.purchasedItems, shopItem)
end

function UISubViewControllerZenyList:GetCachedPurchaseItem()
    return self.purchasedItems
end
