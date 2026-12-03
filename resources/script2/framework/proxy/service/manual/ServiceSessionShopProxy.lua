-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceSessionShopProxy.txt

autoImport("ServiceSessionShopAutoProxy")
ServiceSessionShopProxy = class("ServiceSessionShopProxy", ServiceSessionShopAutoProxy)
ServiceSessionShopProxy.Instance = nil
ServiceSessionShopProxy.NAME = "ServiceSessionShopProxy"

function ServiceSessionShopProxy:ctor(proxyName)
    if ServiceSessionShopProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceSessionShopProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceSessionShopProxy.Instance = self
end

function ServiceSessionShopProxy:CallQueryShopItem(type, items)
    ServiceSessionShopProxy.super.CallQueryShopItem(self, type, items)
end

function ServiceSessionShopProxy:CallBuyPackageSaleShopCmd(cost, saleid, config_md5, items,
    coupon_guid)
    OverseaHostHelper:GachaUseComfirm(cost,
        function()
            ServiceSessionShopProxy.super.CallBuyPackageSaleShopCmd(self, saleid, config_md5, items,
                coupon_guid)
        end)
end

function ServiceSessionShopProxy:CallBuyShopItem(id, count, price, price2, success,
    hideNetDelayPrompt, ingnoreSecurity, grid, coupon_guid)
    if not ingnoreSecurity then
        FunctionSecurity.Me():NormalOperation(function()
            xdlog("CallBuyShopItem", self, self.callBuyShopItem, self.receiveBuyShopItem)
            local now = UnityUnscaledTime
            if self.callBuyShopItem == nil or self.receiveBuyShopItem ~= nil then
                self.callBuyShopItem = now
                self.receiveBuyShopItem = nil
                xdlog("CallBuyShopItem", self, self.callBuyShopItem, self.receiveBuyShopItem)
                NewRechargeProxy.Instance:TryUseLastSort()
                ServiceSessionShopProxy.super.CallBuyShopItem(self, id, count, price, price2,
                    success, grid, nil, coupon_guid)
                return
            end
            local num = now - self.callBuyShopItem
            if not (num < (GameConfig.ShopNetDelay or 60)) then
                self.callBuyShopItem = now
                self.receiveBuyShopItem = nil
                xdlog("CallBuyShopItem", self, self.callBuyShopItem, self.receiveBuyShopItem)
                NewRechargeProxy.Instance:TryUseLastSort()
                ServiceSessionShopProxy.super.CallBuyShopItem(self, id, count, price, price2,
                    success, grid, nil, coupon_guid)
                return
            end
            if not hideNetDelayPrompt then
                MsgManager.ShowMsgByID(89)
            end
            redlog("没有收到服务器回复，判断为断线，不处理购买请求")
        end)
        return
    end
    xdlog("CallBuyShopItem", self, self.callBuyShopItem, self.receiveBuyShopItem)
    local now = Time.unscaledTime
    if self.callBuyShopItem == nil or self.receiveBuyShopItem ~= nil then
        self.callBuyShopItem = now
        self.receiveBuyShopItem = nil
        xdlog("CallBuyShopItem", self, self.callBuyShopItem, self.receiveBuyShopItem)
        NewRechargeProxy.Instance:TryUseLastSort()
        ServiceSessionShopProxy.super:CallBuyShopItem(id, count, price, price2, success, grid, nil,
            coupon_guid)
        return
    end
    local num = now - self.callBuyShopItem
    if not (num < (GameConfig.ShopNetDelay or 60)) then
        self.callBuyShopItem = now
        self.receiveBuyShopItem = nil
        xdlog("CallBuyShopItem", self, self.callBuyShopItem, self.receiveBuyShopItem)
        NewRechargeProxy.Instance:TryUseLastSort()
        ServiceSessionShopProxy.super:CallBuyShopItem(id, count, price, price2, success, grid, nil,
            coupon_guid)
        return
    end
    if not hideNetDelayPrompt then
        MsgManager.ShowMsgByID(89)
    end
    redlog("没有收到服务器回复，判断为断线，不处理购买请求")
end

function ServiceSessionShopProxy:RecvBuyShopItem(data)
    xdlog("RecvBuyShopItem", ServiceSessionShopProxy.super, ServiceSessionShopProxy.super.__cname)
    self.receiveBuyShopItem = UnityUnscaledTime
    QuickBuyProxy.Instance:RecvBuyShopItem(data)
    HappyShopProxy.Instance:RecvBuyShopItem(data)
    SupplyDepotProxy.Instance:RecvBuyShopItem(data)
    ShopProxy.Instance:updateWeekLimitNum(data)
    PeddlerShopProxy.Instance:OnShopItemBought(data)
    self:Notify(ServiceEvent.SessionShopBuyShopItem, data)
    EventManager.Me():PassEvent(ServiceEvent.SessionShopBuyShopItem, data)
end

function ServiceSessionShopProxy:RecvBulkBuyShopItem(data)
    SupplyDepotProxy.Instance:RecvBulkBuyShopItem(data.items, data.success)
    self:Notify(ServiceEvent.SessionShopBulkBuyShopItem, data)
    EventManager.Me():PassEvent(ServiceEvent.SessionShopBulkBuyShopItem, data)
end

function ServiceSessionShopProxy:RecvQueryShopConfigCmd(data)
    ShopProxy.Instance:RecvQueryShopConfig(data)
    HappyShopProxy.Instance:RecvQueryShopConfig(data)
    PeddlerShopProxy.Instance:UpdateShopConfig(data)
    NoviceShopProxy.Instance:RecvQueryShopConfig(data)
    AfricanPoringProxy.Instance:RecvQueryShopConfigCmd(data)
    NewRechargeProxy.Ins:RefreshCombinePackInfo(data)
    self:Notify(ServiceEvent.SessionShopQueryShopConfigCmd, data)
    EventManager.Me():PassEvent(ServiceEvent.SessionShopQueryShopConfigCmd, data)
    self:Notify(GuideEvent.SessionShopQueryShopConfigCmd)
    NewRechargeProxy.Ins:Shop_UpdateOneZenyGoodsBuyInfo(data)
end

function ServiceSessionShopProxy:RecvQueryQuickBuyConfigCmd(data)
    QuickBuyProxy.Instance:RecvQueryQuickBuyConfigCmd(data)
    self:Notify(ServiceEvent.SessionShopQueryQuickBuyConfigCmd, data)
end

function ServiceSessionShopProxy:RecvServerLimitSellCountCmd(data)
    ShopProxy.Instance:RecvServerLimitSellCountCmd(data)
    self:Notify(ServiceEvent.SessionShopServerLimitSellCountCmd, data)
end

function ServiceSessionShopProxy:RecvQueryShopSoldCountCmd(data)
    ShopProxy.Instance:Server_SetShopSoldCountCmdInfo(data.items)
    self:Notify(ServiceEvent.SessionShopQueryShopSoldCountCmd, data)
end

function ServiceSessionShopProxy:RecvShopDataUpdateCmd(data)
    ShopProxy.Instance:RecvShopDataUpdateCmd(data)
    self:Notify(ServiceEvent.SessionShopShopDataUpdateCmd, data)
end

function ServiceSessionShopProxy:RecvUpdateShopConfigCmd(data)
    ShopProxy.Instance:RecvUpdateShopConfigCmd(data)
    HappyShopProxy.Instance:RecvUpdateShopConfigCmd(data)
    self:Notify(ServiceEvent.SessionShopUpdateShopConfigCmd, data)
end

function ServiceSessionShopProxy:RecvUpdateExchangeShopData(data)
    ExchangeShopProxy.Instance:UpdateExchange(data)
    self:Notify(ServiceEvent.SessionShopUpdateExchangeShopData, data)
end

function ServiceSessionShopProxy:RecvResetExchangeShopDataShopCmd(data)
    ExchangeShopProxy.Instance:HandleResetData(data)
    self:Notify(ServiceEvent.SessionShopResetExchangeShopDataShopCmd, data)
end

function ServiceSessionShopProxy:RecvFreyExchangeShopCmd(data)
    ExchangeShopProxy.Instance:ResetChoose()
    self:Notify(ServiceEvent.SessionShopFreyExchangeShopCmd, data)
end

function ServiceSessionShopProxy:RecvExchangeShopItemCmd(data)
    ExchangeShopProxy.Instance:ResetChoose()
    self:Notify(ServiceEvent.SessionShopExchangeShopItemCmd, data)
end

function ServiceSessionShopAutoProxy:RecvHeadwearShopResetTimeCmd(data)
    helplog("recv--->RecvHeadwearShopResetTimeCmd")
    ShopProxy.Instance:SetNextRefreshTime(data)
    self:Notify(ServiceEvent.SessionShopHeadwearShopResetTimeCmd, data)
end

function ServiceSessionShopProxy:RecvOpenShopTypeShopCmd(data)
    if data.open then
        local shopType = data.shoptype
        HappyShopProxy.Instance:InitShop(nil, 1, shopType)
        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
            {
                view = PanelConfig.HappyShop,
                viewdata = {
                    onExit = function()
                        ServiceSessionShopProxy.Instance:CallOpenShopTypeShopCmd(shopType, false)
                    end
                }
            })
    end
    ServiceSessionShopProxy.super.RecvOpenShopTypeShopCmd(self, data)
end

function ServiceSessionShopProxy:RecvRewardSafetyQueryShopCmd(data)
    NewRechargeProxy.Instance:RecvRewardSafetyQueryShopCmd(data)
    self:Notify(ServiceEvent.SessionShopRewardSafetyQueryShopCmd, data)
    EventManager.Me():PassEvent(ServiceEvent.SessionShopRewardSafetyQueryShopCmd, data)
end

function ServiceSessionShopProxy:RecvExtraBonusQueryShopCmd(data)
    PeddlerShopProxy.Instance:UpdateExtraBonusData(data)
    self:Notify(ServiceEvent.SessionShopExtraBonusQueryShopCmd, data)
    EventManager.Me():PassEvent(ServiceEvent.SessionShopExtraBonusQueryShopCmd, data)
end

function ServiceSessionShopProxy:RecvExtraBonusResetShopCmd(data)
    PeddlerShopProxy.Instance:OnExtraBonusReset(data)
    self:Notify(ServiceEvent.SessionShopExtraBonusResetShopCmd, data)
    EventManager.Me():PassEvent(ServiceEvent.SessionShopExtraBonusResetShopCmd, data)
end

function ServiceSessionShopProxy:RecvExtraBonusRewardShopCmd(data)
    PeddlerShopProxy.Instance:OnExtraBonusReward(data)
    self:Notify(ServiceEvent.SessionShopExtraBonusRewardShopCmd, data)
    EventManager.Me():PassEvent(ServiceEvent.SessionShopExtraBonusRewardShopCmd, data)
end
