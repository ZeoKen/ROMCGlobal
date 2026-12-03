-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Purchase/FuncPurchase.txt

FuncPurchase = class("FuncPurchase")
local gReusableTable = {}

function FuncPurchase.Instance()
    if FuncPurchase.instance == nil then
        FuncPurchase.instance = FuncPurchase.new()
    end
    return FuncPurchase.instance
end

function FuncPurchase.SetPayCallbackCode(config)
    if not config then
        return
    end
    config.payCallbackCode = ISNoviceServerType and 2 or 1
end

function FuncPurchase:ctor()
    self.callbacks = {}
    self.purchaseFlags = {}
end

function FuncPurchase:OnPaySuccess(product_conf, str_result)
    ServiceUserEventProxy.Instance:CallChargeSdkReplyUserEvent(product_conf.id,
        ServerTime.CurServerTime(), true)
    if not BackwardCompatibilityUtil.CompatibilityMode(BackwardCompatibilityUtil.V6) then
        if BranchMgr.IsChina() or BranchMgr.IsKorea() or BranchMgr.IsNOKR() then
            local runtimePlatform = ApplicationInfo.GetRunPlatform()
            if runtimePlatform == RuntimePlatform.IPhonePlayer then
                if self.orderIDOfXDSDKPay ~= nil then
                    FunctionADBuiltInTyrantdb.Instance():ChargeTo3rd(self.orderIDOfXDSDKPay,
                        product_conf.Rmb)
                end
            elseif runtimePlatform == RuntimePlatform.Android then
                FunctionADBuiltInTyrantdb.Instance():ChargeTo3rd("", product_conf.Rmb)
            else
                local orderID = FunctionSDK.Instance:GetOrderID()
                FunctionADBuiltInTyrantdb.Instance():ChargeTo3rd(orderID, product_conf.Rmb)
            end
        else
            FunctionADBuiltInTyrantdb.Instance():ChargeTo3rd(OverseaHostHelper:GetRoleIde(),
                product_conf.Rmb)
        end
    end
    local overseasManager = OverSeas_TW.OverSeasManager.GetInstance()
    overseasManager:TrackEvent(AppBundleConfig.GetAdjustByName("appPurchase"))
    local callbackSuccess = self.callbacks[product_conf.id][1]
    if callbackSuccess ~= nil then
        callbackSuccess(str_result)
        self.callbacks[product_conf.id] = nil
    end
    self.purchaseFlags[product_conf.id] = nil
end

function FuncPurchase:OnPayFail(product_conf, str_result)
    ServiceUserEventProxy.Instance:CallChargeSdkReplyUserEvent(product_conf.id,
        ServerTime.CurServerTime(), false)
    local callbackFail = self.callbacks[product_conf.id][2]
    if callbackFail ~= nil then
        callbackFail(str_result)
        self.callbacks[product_conf.id] = nil
    end
    self.purchaseFlags[product_conf.id] = nil
end

function FuncPurchase:OnPayTimeout(product_conf, str_result)
    local callbackTimeout = self.callbacks[product_conf.id][3]
    if callbackTimeout ~= nil then
        callbackTimeout(str_result)
        self.callbacks[product_conf.id] = nil
    end
    self.purchaseFlags[product_conf.id] = nil
end

function FuncPurchase:OnPayCancel(product_conf, str_result)
    local callbackCancel = self.callbacks[product_conf.id][4]
    if callbackCancel ~= nil then
        callbackCancel(str_result)
        self.callbacks[product_conf.id] = nil
    end
    self.purchaseFlags[product_conf.id] = nil
end

function FuncPurchase:OnPayProductIllegal(product_conf, str_result)
    local callbackProductIllegal = self.callbacks[product_conf.id][5]
    if callbackProductIllegal ~= nil then
        callbackProductIllegal(str_result)
        self.callbacks[product_conf.id] = nil
    end
    self.purchaseFlags[product_conf.id] = nil
end

function FuncPurchase:OnPayPaying(product_conf, str_result)
    local callbackPaying = self.callbacks[product_conf.id][6]
    if callbackPaying ~= nil then
        callbackPaying(str_result)
    end
end

function FuncPurchase:InPurchaseFlow(product_conf_id)
    return self.purchaseFlags and self.purchaseFlags[product_conf_id]
end

function FuncPurchase.AntiAddiction_SubmitPayResult(amount)
    FunctionSDK.AntiAddiction_SubmitPayResult(amount)
end

function FuncPurchase:PurchaseWithConf(productConf, callbacks, buycount)
    if not ServiceConnProxy.Instance:IsConnect() then
        MsgManager.ShowMsgByID(1056)
        return
    end
    self.orderIDOfXDSDKPay = nil
    LogUtility.InfoFormat("PurchaseWithConf id:{0}, BuyCount:{1}", productConf and productConf.id,
        buycount or 1)
    if not productConf then
        return
    end
    local product_conf_id = productConf.id
    local productID = productConf.ProductID
    if not productID then
        return
    end
    ServiceUserEventProxy.Instance:CallChargeSdkRequestUserEvent(product_conf_id,
        ServerTime.CurServerTime())
    local productName = productConf.Desc
    local productPrice = productConf.Rmb
    local productCount = 1
    local roleID = Game.Myself and Game.Myself.data and Game.Myself.data.id or nil
    if not roleID then
        return
    end
    if not MyselfProxy.Instance:RoleLevel() then
        local roleGrade = 0
    end
    local server = ((FunctionLogin.Me())):getCurServerData()
    local serverID = server ~= nil and server.serverid or nil
    local sid = server ~= nil and server.sid or nil
    if not serverID then
        return
    end
    local currentServerTime = ServerTime.CurServerTime() / 1000
    self.purchaseFlags[product_conf_id] = true
    self.callbacks[product_conf_id] = callbacks
    if BranchMgr.IsChina() then
        local runtimePlatform = ApplicationInfo.GetRunPlatform()
        if runtimePlatform == RuntimePlatform.Android then
            TableUtility.TableClear(gReusableTable)
            gReusableTable.productGameID = tostring(productConf.id)
            gReusableTable.serverID = tostring(serverID)
            FuncPurchase.SetPayCallbackCode(gReusableTable)
            LogUtility.Info("Android Pay starting.")
            do
                local ext = json.encode(gReusableTable)
                if BackwardCompatibilityUtil.CompatibilityMode_V81 then
                    FunctionXDSDK.Ins:Pay(productName, productID, productPrice * 100, serverID,
                        tostring(roleID), "", ext,
                        function(x)
                            self:OnPaySuccess(productConf, x)
                        end,
                        function(x)
                            self:OnPayFail(productConf, x)
                        end,
                        function(x)
                            self:OnPayCancel(productConf, x)
                        end)
                else
                    FunctionSDK.Instance:XDSDKPay(productName, productID, productPrice * 100,
                        serverID, tostring(roleID), "", ext,
                        function(x)
                            self:OnPaySuccess(productConf, x)
                        end,
                        function(x)
                            self:OnPayFail(productConf, x)
                        end,
                        function(x)
                            self:OnPayCancel(productConf, x)
                        end)
                end
            end
            return
        end
        if FunctionSDK.Instance.CurrentType ~= FunctionSDK.E_SDKType.XD then
            return
        end
        TableUtility.TableClear(gReusableTable)
        gReusableTable.productGameID = tostring(productConf.id)
        gReusableTable.serverID = tostring(serverID)
        FuncPurchase.SetPayCallbackCode(gReusableTable)
        local ext, roleAndServerTime
        if not BranchMgr.IsChina()
            or ApplicationInfo.GetRunPlatform() ~= RuntimePlatform.IPhonePlayer then
            ext = json.encode(gReusableTable)
            roleAndServerTime = roleID .. "_" .. currentServerTime
            self.orderIDOfXDSDKPay = MyMD5.HashString(roleAndServerTime)
            LogUtility.Info("iOS Pay starting.")
            ShopProxy.Instance:XDSDKPay(productPrice * 100, tostring(serverID), productID,
                productName, tostring(roleID), ext, productCount, self.orderIDOfXDSDKPay,
                function(x)
                    self:OnPaySuccess(productConf, x)
                end,
                function(x)
                    self:OnPayFail(productConf, x)
                end,
                function(x)
                    self:OnPayTimeout(productConf, x)
                end,
                function(x)
                    self:OnPayCancel(productConf, x)
                end,
                function(x)
                    self:OnPayProductIllegal(productConf, x)
                end)
            return
        end
        do
            local accid = ((FunctionLogin.Me())):getLoginData().accid
            if accid == nil or accid == 0 or not ServiceConnProxy.Instance:IsConnect() then
                MsgManager.ShowMsgByID(1056)
                self.purchaseFlags[product_conf_id] = nil
                self.callbacks[product_conf_id] = nil
                return
            end
            gReusableTable.accid = tostring(accid)
            helplog("ios pay: accid: ", gReusableTable.accid)
            if PlayerPrefs.HasKey(PlayerPrefsMYServer) then
                gReusableTable.sid = tostring(PlayerPrefs.GetInt(PlayerPrefsMYServer))
                helplog("ios pay: sid: ", gReusableTable.sid)
            end
            ext = json.encode(gReusableTable)
            roleAndServerTime = roleID .. "_" .. currentServerTime
            self.orderIDOfXDSDKPay = MyMD5.HashString(roleAndServerTime)
            LogUtility.Info("iOS Pay starting.")
            ShopProxy.Instance:XDSDKPay(productPrice * 100, tostring(serverID), productID,
                productName, tostring(roleID), ext, productCount, self.orderIDOfXDSDKPay,
                function(x)
                    self:OnPaySuccess(productConf, x)
                end,
                function(x)
                    self:OnPayFail(productConf, x)
                end,
                function(x)
                    self:OnPayTimeout(productConf, x)
                end,
                function(x)
                    self:OnPayCancel(productConf, x)
                end,
                function(x)
                    self:OnPayProductIllegal(productConf, x)
                end)
        end
        return
    end
    if FunctionSDK.Instance.CurrentType == FunctionSDK.E_SDKType.TDSG then
        local orderID = MyMD5.HashString(roleID .. "_" .. currentServerTime)
        local ext = sid .. "|" .. orderID
        if buycount and 1 < buycount then
            ext = ext .. "|" .. buycount
        end
        Debug.Log("=============TDSGPay===============")
        FunctionSDK.Instance:TDSGPay(orderID, productID, roleID, sid, ext,
            function(x)
                self:OnPaySuccess(productConf, x)
            end,
            function(x)
                self:OnPayCancel(productConf, x)
            end)
    else
        self:OnPaySuccess(productConf, x)
    end
end

function FuncPurchase:Purchase(product_conf_id, callbacks, buycount)
    local productConf = Table_Deposit[product_conf_id]
    if ApplicationInfo.IsPcWebPay() then
        if productConf.PcEnable == 1 then
            MsgManager.ConfirmMsgByID(43467,
                function()
                    ApplicationInfo.OpenPCRechargeUrl()
                end,
                nil, nil, nil)
        else
            MsgManager.ShowMsgByID(43466)
        end
        return
    end
    if Application.platform == RuntimePlatform.IPhonePlayer then
        if BranchMgr.IsNO() or BranchMgr.IsNOTW() or BranchMgr.IsNOEN() or BranchMgr.IsNOKR() then
            local payForbid = GameConfig.System and GameConfig.System.IOSPayForbid
            if payForbid then
                if BranchMgr.IsNOKR() then
                    MsgManager.FloatMsg(nil,
                        "테스트 기간 동안에는 iOS 기기에서 결제가 지원되지 않습니다. 공식 홈페이지를 통해 구매를 진행해주시기 바랍니다.")
                else
                    MsgManager.ConfirmMsgByID(1000015)
                end
                return
            end
        end
    end
    if ApplicationInfo.IsWindows() and productConf.PcEnable ~= 1 then
        MsgManager.ShowMsgByID(43466)
        return
    end
    if not BranchMgr.IsChina() or ISNoviceServerType then
        self:PurchaseWithConf(productConf, callbacks, buycount)
        return
    end
    local bcatDiamond = MyselfProxy.Instance:GetBcatDiamond()
    local cost = productConf and productConf.Rmb
    local costStr = string.format(ZhString.Friend_RecallRewardItem, cost, Table_Item[166].NameZh)
    xdlog("bcatDiamond", bcatDiamond)
    if cost <= bcatDiamond then
        local contentStr = string.format(ZhString.BCatDiamond_PurchaseConfirm, cost,
            productConf.Desc, bcatDiamond)
        UIUtil.PopUpRichConfirmYesNoView("", contentStr,
            function()
                xdlog("请求钻石支付", product_conf_id, productConf.ProductID)
                ServiceSessionShopProxy.Instance:CallBuyDepositProductShopCmd(product_conf_id,
                    productConf.ProductID)
            end,
            function()
                self:PurchaseWithConf(productConf, callbacks, buycount)
            end,
            nil, ZhString.UniqueConfirmView_Confirm, ZhString.UniqueConfirmView_CanCel)
    else
        self:PurchaseWithConf(productConf, callbacks, buycount)
    end
end
