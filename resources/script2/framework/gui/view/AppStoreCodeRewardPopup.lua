-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/AppStoreCodeRewardPopup.txt

AppStoreCodeRewardPopup = class("AppStoreCodeRewardPopup", ContainerView)
AppStoreCodeRewardPopup.ViewType = UIViewType.SystemOpenLayer

function AppStoreCodeRewardPopup.CanShow()
    if Game.inAppStoreReview or GameConfig.ForbidAppStoreRedemptionCode then
        return false
    end
    local restorePays = ((FunctionLogin.Me())):getRestorePays()
    return not (not restorePays or not next(restorePays))
end

function AppStoreCodeRewardPopup:Init()
    self:InitData()
    self:InitView()
    self.rewardCtl:AddEventListener(MouseEvent.MouseClick, self.HandleClickItem, self)
end

function AppStoreCodeRewardPopup:InitData()
    self.waitingRewards = {}
    local restorePays = ((FunctionLogin.Me())):getRestorePays()
    for k, _ in pairs(restorePays) do
        table.insert(self.waitingRewards, k)
    end
    self.tipData = {}
    self.tipData.funcConfig = {}
end

function AppStoreCodeRewardPopup:InitView()
    self.title1 = self:FindComponent("title1", UILabel)
    self.title2 = self:FindComponent("title2", UILabel)
    self.getBtn = self:FindGO("BtnGetReward")
    self.postponeBtn = self:FindGO("BtnPostpone")
    self.getLb = self:FindComponent("Label", UILabel, self.getBtn)
    self.postponeLb = self:FindComponent("Label", UILabel, self.postponeBtn)
    self.rewardGird = self:FindComponent("rewardContainer", UIGrid)
    self.rewardCtl = UIGridListCtrl.new(self.rewardGird, BagItemCell, "BagItemCell")
    self.norewardInfoLb = self:FindComponent("norewardInfo", UILabel)
    self.rewardItemList = ReusableTable.CreateArray()
    self:AddClickEvent(self.getBtn,
        function()
            self:GetReward()
        end)
    self:AddClickEvent(self.postponeBtn,
        function()
            self:Postpone()
        end)
    self.title1.text = ZhString.AppStoreCode_title1
    self.title2.text = ZhString.AppStoreCode_title2
    self.postponeLb.text = ZhString.AppStoreCode_postponeLb
    self.getLb.text = ZhString.AppStoreCode_getLb
    self.norewardInfoLb.text = ZhString.AppStoreCode_norewardInfo
end

function AppStoreCodeRewardPopup:GetReward()
    self:DoRestorePay(self.orderId)
    self:Postpone()
end

function AppStoreCodeRewardPopup:Postpone()
    FunctionLogin.Me():delRestoredPayment(self.orderId)
    table.remove(self.waitingRewards)
    self:UpdateView()
end

function AppStoreCodeRewardPopup:UpdateView()
    if not self.waitingRewards or not (0 < #self.waitingRewards) then
        self:CloseSelf()
        return
    end
    TableUtility.TableClear(self.rewardItemList)
    self.orderId = self.waitingRewards[#self.waitingRewards]
    do
        local restorePays = ((FunctionLogin.Me())):getRestorePays()
        if not restorePays or not restorePays[self.orderId] then
            self:Postpone()
            return
        end
        local Product_Id = restorePays[self.orderId].Product_Id
        local depositItem = self:GetDepositInfoByProductId(Product_Id)
        if not depositItem then
            redlog("无法获取到兑换码单中指定的商品", "orderId", self.orderId, "Product_Id",
                Product_Id)
            self:Postpone()
            return
        end
        local itemid = depositItem.ItemId
        local num = depositItem.Count
        if itemid then
            self:Hide(self.norewardInfoLb.gameObject)
            local item = ItemData.new("Reward", itemid)
            if num and 1 < num then
                item:SetItemNum(num)
            end
            table.insert(self.rewardItemList, item)
            self.rewardCtl:ResetDatas(self.rewardItemList)
        else
            self:Show(self.norewardInfoLb.gameObject)
        end
    end
end

function AppStoreCodeRewardPopup:CloseSelf()
    local c = coroutine.create(function()
        Yield(WaitForSeconds(0.1))
        AppStoreCodeRewardPopup.super.CloseSelf(self)
    end)
    coroutine.resume(c)
end

function AppStoreCodeRewardPopup:OnEnter()
    AppStoreCodeRewardPopup.super.OnEnter(self)
    self:UpdateView()
end

function AppStoreCodeRewardPopup:OnExit()
    ReusableTable.DestroyAndClearArray(self.rewardItemList)
    AppStoreCodeRewardPopup.super.OnExit(self)
end

function AppStoreCodeRewardPopup:GetDepositInfoByProductId(Product_Id)
    for _, v in pairs(Table_Deposit) do
        if Product_Id == v.ProductID then
            return v
        end
    end
end

function AppStoreCodeRewardPopup:HandleClickItem(cellCtl)
    if cellCtl and cellCtl.data then
        self.tipData.itemdata = cellCtl.data
        self:ShowItemTip(self.tipData, self.tipStick, NGUIUtil.AnchorSide.Up)
    end
end

local gReusableTable = {}

function AppStoreCodeRewardPopup:DoRestorePay(Order_Id)
    local productConf = self:GetDepositInfoByProductId(((FunctionLogin.Me())):getRestorePays()[self.orderId].Product_Id)
    if not productConf then
        return
    end
    local productID = productConf.ProductID
    if not productID then
        return
    end
    do
        local productName = productConf.Desc
        local productPrice = productConf.Rmb
        local productCount = 1
        local roleID = Game.Myself and Game.Myself.data and Game.Myself.data.id or nil
        if not roleID then
            return
        end
        local roleInfo = ServiceUserProxy.Instance:GetRoleInfoById(roleID)
        if not roleInfo or not roleInfo.name then
            local roleName = ""
        end
        if not MyselfProxy.Instance:RoleLevel() then
            local roleGrade = 0
        end
        if not MyselfProxy.Instance:GetROB() then
            local roleBalance = 0
        end
        local server = ((FunctionLogin.Me())):getCurServerData()
        local serverID = server ~= nil and server.serverid or nil
        if not serverID then
            return
        end
        local currentServerTime = ServerTime.CurServerTime() / 1000
        local runtimePlatform = ApplicationInfo.GetRunPlatform()
        if not BranchMgr.IsChina()
            or runtimePlatform ~= RuntimePlatform.IPhonePlayer
            or FunctionSDK.Instance.CurrentType ~= FunctionSDK.E_SDKType.XD then
            MsgManager.ShowMsgByID(800)
        else
            TableUtility.TableClear(gReusableTable)
            gReusableTable.productGameID = tostring(productConf.id)
            gReusableTable.serverID = tostring(serverID)
            gReusableTable.accid = tostring(((FunctionLogin.Me())):getLoginData().accid)
            local ext = json.encode(gReusableTable)
            if BackwardCompatibilityUtil.CompatibilityMode_V81 then
                FunctionXDSDK.Ins:ResotrePay(self.orderId, productName, productID,
                    productPrice * 100, serverID, tostring(roleID), "", ext)
            else
                FunctionSDK.Instance:XDSDKResotrePay(self.orderId, productName, productID,
                    productPrice * 100, serverID, tostring(roleID), "", ext)
            end
        end
    end
end
