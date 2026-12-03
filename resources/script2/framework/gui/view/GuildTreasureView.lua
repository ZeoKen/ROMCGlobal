-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/GuildTreasureView.txt

autoImport("GuildTreasureItemCell")
GuildTreasureView = class("GuildTreasureView", ContainerView)
GuildTreasureView.ViewType = UIViewType.NormalLayer
local Zero = LuaVector3.Zero()
local endVector3 = LuaVector3.Zero()
local tweenDuration = 0.3
local tempMark = "\n"
local tempData = {}
local tempTipLabWidth = 600
local UI_FLITER = GameConfig.GuildTreasure.SceneFilter or { 11, 12, 20, 24 }
local BtnPhase = {
    lottery = { BtnSpriteName = "com_btn_1", costId = 151 },
    guildAsset = { BtnSpriteName = "com_btn_2", costId = 460 }
}
local GuildTreasureLimit = {
    LotteryWeekLimit = { [1] = 100, [2] = 200, [3] = 300, [4] = 400 },
    GuildAssetWeekLimit = { [1] = 100, [2] = 200, [3] = 300 }
}

function GuildTreasureView:OnEnter()
    FunctionSceneFilter.Me():StartFilter(UI_FLITER)
    GuildTreasureView.super.OnEnter(self)
end

function GuildTreasureView:OnExit()
    FunctionSceneFilter.Me():EndFilter(UI_FLITER)
    if self.viewType ~= GuildTreasureProxy.ViewType.TreasurePreview then
        ServiceGuildCmdProxy.Instance:CallTreasureActionGuildCmd(nil, nil, nil, nil,
            GuildTreasureProxy.ActionType.FRAME_OFF)
    end
    GuildTreasureProxy.Instance:ExitUI()
    GuildTreasureView.super.OnExit(self)
    self:CameraReset()
end

function GuildTreasureView:PlayCameraEff(flag)
    local npcModel = GuildTreasureProxy.Instance:GetNpcModel()
    local npcTrans = npcModel and npcModel.completeTransform
    if not npcTrans then
        return
    end
    local viewPort = flag and CameraConfig.GuildTreasure_ViewPort
        or CameraConfig.GuildTreasureDetail_ViewPort
    local rotation = flag and CameraConfig.GuildTreasure_Rotation
        or CameraConfig.GuildTreasureDetail_Rotation
    self:CameraFocusAndRotateTo(npcTrans, viewPort, rotation)
end

function GuildTreasureView:Init()
    self:FindObjs()
    self:AddEvts()
    self:AddViewEvts()
    self:InitShow()
end

function GuildTreasureView:FindObjs()
    self.openBtn = self:FindComponent("OpenBtn", UISprite)
    self.tenOpenBtn = self:FindComponent("TenOpenBtn", UISprite)
    self.limitLab = self:FindComponent("LimitLab", UILabel)
    self.curBoxName = self:FindComponent("NameLab", UILabel)
    self.detailBtn = self:FindGO("DetailBtn")
    self.previewPos = self:FindGO("PreviewPos")
    self.mainViewTweenPos = self:FindComponent("MainViewRoot", TweenPosition)
    self.itemTweenPos = self:FindComponent("ItemRoot", TweenPosition)
    self.itemDesc = self:FindComponent("ItemDesc", UILabel)
    self.itemScrollView = self:FindComponent("ItemScrollView", UIScrollView)
    self.leftBtn = self:FindGO("LeftBtn")
    self.rightBtn = self:FindGO("RightBtn")
    self.grid = self:FindGO("Grid"):GetComponent(UIGrid)
    self.returnBtn = self:FindGO("CloseItemBtn")
    self.costIcon = self:FindComponent("CostIcon", UISprite)
    self.CostNum = self:FindComponent("CostNum", UILabel)
    self.tenCostNum = self:FindComponent("CostNum", UILabel, self.tenOpenBtn.gameObject)
    local table = self:FindComponent("previewDescTable", UITable)
    self.descPreviewCtl = UIGridListCtrl.new(table, TipLabelCell, "TipLabelCell")
    self.openLab = self:FindGO("OpenLab")
    self.tenOpenLab = self:FindComponent("OpenLab", UILabel, self.tenOpenBtn.gameObject)
    self.tenCostIcon = self:FindComponent("CostIcon", UISprite, self.tenOpenBtn.gameObject)
    self.scrollView = self:FindComponent("ItemScrollView", UIScrollView)
    self.pos = self:FindGO("pos")
    self.scoreLimit = self:FindComponent("ScoreLimit", UILabel)
    self.scoreLimitTen = self:FindComponent("ScoreLimit_Ten", UILabel)
end

function GuildTreasureView:AddEvts()
    self:AddClickEvent(self.openBtn.gameObject,
        function(go)
            self:OnClickOpenBtn()
        end)
    self:AddClickEvent(self.tenOpenBtn.gameObject,
        function(go)
            self:OnClickOpenBtn(self.tenOpenCount)
        end)
    self:AddClickEvent(self.detailBtn,
        function(go)
            self:OnClickDetail()
        end)
    self:AddClickEvent(self.returnBtn,
        function(go)
            self:OnClickCloseItem()
        end)
    self:AddClickEvent(self.leftBtn,
        function(go)
            self:OnClickLeft()
        end)
    self:AddClickEvent(self.rightBtn,
        function(go)
            self:OnClickRight()
        end)
end

function GuildTreasureView:OnClickLeft()
    if self.viewType == GuildTreasureProxy.ViewType.TreasurePreview then
        self:_updateUIByDirection(true)
    else
        ServiceGuildCmdProxy.Instance:CallTreasureActionGuildCmd(nil, nil, nil, nil,
            GuildTreasureProxy.ActionType.LEFT)
    end
end

function GuildTreasureView:_updateUIByDirection(turnLeft)
    self.curPreviewIndex = turnLeft and self.curPreviewIndex - 1 or self.curPreviewIndex + 1
    self:UpdateUI()
end

function GuildTreasureView:OnClickRight()
    if self.viewType == GuildTreasureProxy.ViewType.TreasurePreview then
        self:_updateUIByDirection(false)
    else
        ServiceGuildCmdProxy.Instance:CallTreasureActionGuildCmd(nil, nil, nil, nil,
            GuildTreasureProxy.ActionType.RIGHT)
    end
end

function GuildTreasureView:OnClickDetail()
    self:PlayTweenPos(true)
    self:CameraReset()
    self:PlayCameraEff(false)
end

function GuildTreasureView:OnClickCloseItem()
    self:PlayTweenPos(false)
    self:CameraReset()
    self:PlayCameraEff(true)
end

function GuildTreasureView:InitShow()
    self:Hide(self.tenOpenBtn.gameObject)
    self:Hide(self.scoreLimitTen.gameObject)
    self.tenOpenLab.text = string.format(ZhString.GuildTreasure_OpenTen, 10)
    self.limitCsv = GameConfig.GuildTreasure or GuildTreasureLimit
    self.tipData = {}
    self.tipData.funcConfig = {}
    self.itemDesc.text = ZhString.GuildTreasure_Tip
    self.itemCtl = UIGridListCtrl.new(self.grid, GuildTreasureItemCell, "GuildTreasureItemCell")
    self.itemCtl:AddEventListener(MouseEvent.MouseClick, self.onClickItem, self)
    self.contextDatas = {}
    if GuildTreasureProxy.Instance:GetViewType() == GuildTreasureProxy.ViewType.TreasurePreview then
        self:UpdateUI()
    end
end

function GuildTreasureView:onClickItem(cellctl)
    if cellctl and cellctl.data then
        self.tipData.itemdata = cellctl.data
        self:ShowItemTip(self.tipData, cellctl.icon, NGUIUtil.AnchorSide.Left, { -220, -30 })
    end
end

function GuildTreasureView:OnClickOpenBtn(openCount)
    if self.curTreasureID == 0 then
        MsgManager.ShowMsgByID(4042)
        return
    end
    if openCount and openCount <= 0 then
        return
    end
    local action, totalLimit, curLimit = nil
    local myGuildData = GuildProxy.Instance.myGuildData
    if self.viewType == GuildTreasureProxy.ViewType.HoldTreasure then
        action = GuildTreasureProxy.ActionType.OPEN_GVG
    elseif self.viewType == GuildTreasureProxy.ViewType.GuildTreasure then
        action = GuildTreasureProxy.ActionType.OPEN_GUILD
        if openCount and not self.data:isLotteryType() then
            return
        end
        if self.data:isLotteryType() then
            if not self.limitCsv.NoNeedCredit or self.limitCsv.NoNeedCredit ~= 1 then
                local needQuota = openCount and self.tenQuotaLimit or self.quotaLimit
                if MyselfProxy.Instance:GetQuota() < needQuota then
                    MsgManager.ShowMsgByID(25010)
                    return
                end
            end
            curLimit = self.data.bcoin_treasure_count
            totalLimit = #self.limitCsv.LotteryWeekLimit
            if totalLimit <= curLimit then
                if not self.limitCsv.MoneyID or self.limitCsv.MoneyID ~= 100 then
                    MsgManager.ShowMsgByID(4030)
                else
                    MsgManager.ShowMsgByID(4031)
                end
                return
            end
            local money = nil
            if not self.limitCsv.MoneyID or self.limitCsv.MoneyID ~= 100 then
                money = MyselfProxy.Instance:GetLottery()
            else
                money = MyselfProxy.Instance:GetROB()
            end
            local needCost = openCount and self.tenCurCount or self.curCount
            if money < needCost then
                if not self.limitCsv.MoneyID or self.limitCsv.MoneyID ~= 100 then
                    MsgManager.ConfirmMsgByID(3551,
                        function()
                            self:CloseSelf()
                            FunctionNewRecharge.Instance():OpenUI(PanelConfig.NewRecharge_TDeposit,
                                FunctionNewRecharge.InnerTab.Deposit_Zeny)
                        end)
                    return
                end
                MsgManager.ShowMsgByID(1)
                return
            end
        else
            curLimit = self.data.guild_treasure_count
            totalLimit = #self.limitCsv.GuildAssetWeekLimit
            if not GuildProxy.Instance:CanIDoAuthority(GuildAuthorityMap.Treasure) then
                MsgManager.ShowMsgByID(4034)
                return
            end
            if totalLimit <= curLimit then
                MsgManager.ShowMsgByID(4031)
                return
            end
            if myGuildData.asset < self.curCount then
                MsgManager.ShowMsgByID(4032)
                return
            end
        end
    end
    TableUtility.TableClear(tempData)
    tempData.id = self.curTreasureID
    local treasureName = OverSea.LangManager.Instance():GetLangByKey(self.data:GetName())
    if not openCount or not (1 < openCount) or not string.format("%s x %d", treasureName, openCount) then
        local confirmName = treasureName
    end
    MsgManager.ConfirmMsgByID(4040,
        function()
            GuildTreasureProxy.Instance:ClearLt()

            local function send(couponGuid)
                ServiceGuildCmdProxy.Instance:CallTreasureActionGuildCmd(openCount, nil, nil, nil,
                    action, nil, tempData, couponGuid)
            end

            local moneyId = tonumber(self.limitCsv.MoneyID)
            if moneyId == nil or moneyId ~= GameConfig.MoneyId.Lottery then
                send(nil)
            else
                CouponProxy.Instance:ChooseOrSkip(openCount and self.tenCurCount or self.curCount,
                    send)
            end
        end,
        nil, nil, self.data:GetName())
end

function GuildTreasureView:AddViewEvts()
    self:AddListenEvt(ServiceEvent.GuildCmdTreasureActionGuildCmd, self.UpdateUI)
end

function GuildTreasureView:UpdateUI(note)
    self.viewType = GuildTreasureProxy.Instance:GetViewType()
    local gameObject = self.scoreLimit.gameObject
    gameObject:SetActive(self.viewType == GuildTreasureProxy.ViewType.GuildTreasure)
    self.scoreLimitTen.gameObject:SetActive(false)
    if self.viewType == GuildTreasureProxy.ViewType.TreasurePreview then
        self.data = GuildTreasureProxy.Instance.treasurePreviewData
        if self.data then
            if not self.curPreviewIndex then
                self.curPreviewIndex = 1
            end
            self.data = self.data[self.curPreviewIndex]
        end
    else
        self.data = GuildTreasureProxy.Instance:GetTreasureData()
    end
    if not self.data then
        return
    end
    if self.data.treasureID == 0 then
        self.curTreasureID = 0
        self:Hide(self.tenOpenBtn.gameObject)
        self:Hide(self.scoreLimitTen.gameObject)
        self.limitLab.text = string.format(ZhString.GuildTreasure_holdTreasureCount, 0)
        return
    end
    if not self.data.staticData then
        return
    end
    self.npcId = self.data.staticData.NPC
    if not note or not note.body then
        self:Refresh()
    else
        local serviceData = note.body
        if serviceData.action == GuildTreasureProxy.ActionType.OPEN_GVG
            or serviceData.action == GuildTreasureProxy.ActionType.OPEN_GUILD then
            self:Hide(self.pos)
            self:clearLt()
            self.lt = TimeTickManager.Me():CreateOnceDelayTick(2500,
                function(owner, deltaTime)
                    self:Refresh()
                end,
                self)
        else
            self:Refresh()
        end
    end
end

function GuildTreasureView:clearLt()
    if self.lt then
        self.lt:Destroy()
        self.lt = nil
    end
end

local tempVector3 = LuaVector3.Zero()

function GuildTreasureView:Refresh()
    if not self.pos.activeSelf then
        self:Show(self.pos)
    end
    local data = self.data
    local showTenOpen
    if self.viewType == GuildTreasureProxy.ViewType.GuildTreasure then
        showTenOpen = data:isLotteryType()
    else
        showTenOpen = false
    end
    if showTenOpen then
        self:Show(self.tenOpenBtn.gameObject)
        self:Show(self.scoreLimitTen.gameObject)
    else
        self:Hide(self.tenOpenBtn.gameObject)
        self:Hide(self.scoreLimitTen.gameObject)
    end
    local openBtnPos = self.openBtn.transform.localPosition
    local transform = self.openBtn.transform
    transform.localPosition = LuaGeometry.GetTempVector3(showTenOpen and -170 or 0, openBtnPos.y,
        openBtnPos.z)
    local scoreLimitPos = self.scoreLimit.transform.localPosition
    local transform2 = self.scoreLimit.transform
    transform2.localPosition = LuaGeometry.GetTempVector3(showTenOpen and -170 or 0, scoreLimitPos.y,
        scoreLimitPos.z)
    self.curTreasureID = data.staticData.id
    self.curBoxName.text = data:GetName()
    if self.viewType == GuildTreasureProxy.ViewType.HoldTreasure then
        self:Hide(self.previewPos)
        self:Hide(self.leftBtn)
        self:Hide(self.rightBtn)
        self:Show(self.openBtn)
        self:Show(self.limitLab)
        LuaVector3.Better_Set(tempVector3, 0, 4, 0)
        self:Hide(self.costIcon)
        self:Hide(self.tenCostIcon.gameObject)
        self.openLab.transform.localPosition = tempVector3
        self.tenOpenLab.transform.localPosition = tempVector3
        self.limitLab.text = string.format(ZhString.GuildTreasure_holdTreasureCount, data.gvgCount)
    elseif self.viewType == GuildTreasureProxy.ViewType.GuildTreasure then
        self:Hide(self.previewPos)
        self:Show(self.openBtn)
        self:Show(self.limitLab)
        self:refreshGuildTreasure(data)
        self:_updataArrowByService()
        LuaVector3.Better_Set(tempVector3, -50, 4, 0)
        self.openLab.transform.localPosition = tempVector3
        self.tenOpenLab.transform.localPosition = tempVector3
        self:Show(self.costIcon)
        self:Show(self.tenCostIcon.gameObject)
    elseif self.viewType == GuildTreasureProxy.ViewType.TreasurePreview then
        self:Show(self.previewPos)
        self:_updataArrow(data)
        self:Hide(self.openBtn)
        self:Hide(self.limitLab)
        self:showPreview(data.staticData.Desc)
        GuildTreasureProxy.Instance:SetNpcId(self.data.staticData.NPC)
        GuildTreasureProxy.Instance:LoadNpc()
    end
    if data.rewardItems then
        self.itemCtl:ResetDatas(data.rewardItems)
    end
    self.scrollView:ResetPosition()
    if not self.initLoad then
        self:PlayCameraEff(true)
        self.initLoad = true
    end
end

local defaultLabelConfig = { labwidth = tempTipLabWidth }

function GuildTreasureView:showPreview(desc)
    TableUtility.TableClear(self.contextDatas)
    if StringUtil.IsEmpty(desc) then
        self.descPreviewCtl:ResetDatas(self.contextDatas)
        return
    end
    do
        local FuncDescTip = {
            label = {},
            hideline = true,
            color = ColorUtil.NGUIWhite,
            labelConfig = defaultLabelConfig
        }
        if string.match(desc, tempMark) then
            local funcDescStrs = string.split(desc, tempMark)
            for i = 1, #funcDescStrs do
                local cell = "{uiicon=tips_icon_01} " .. funcDescStrs[i]
                table.insert(FuncDescTip.label, cell)
            end
        else
            local cell = "{uiicon=tips_icon_01} " .. desc
            table.insert(FuncDescTip.label, cell)
        end
        self.contextDatas[#self.contextDatas + 1] = FuncDescTip
        self.descPreviewCtl:ResetDatas(self.contextDatas)
    end
end

function GuildTreasureView:refreshGuildTreasure(data)
    local treasureNum = data.guild_treasure_count or 1
    local treasureLotteryNum = data.bcoin_treasure_count or 0
    local costIconName = nil
    local bLottery = data:isLotteryType()
    local leftCount = nil
    if bLottery then
        if self.limitCsv.MoneyID then
            costIconName = Table_Item[self.limitCsv.MoneyID].Icon
        else
            costIconName = Table_Item[BtnPhase.lottery.costId].Icon
        end
        leftCount = #self.limitCsv.LotteryWeekLimit - treasureLotteryNum
        self.limitLab.text = string.format(ZhString.GuildTreasure_GuildLimit, leftCount)
        self.curCount = self.limitCsv.LotteryWeekLimit[treasureLotteryNum + 1]
            or self.limitCsv.LotteryWeekLimit[treasureLotteryNum]
        self.tenOpenCount = math.min(10, math.max(0, leftCount))
        self.tenCurCount = 0
        for i = 1, self.tenOpenCount do
            local costIndex = treasureLotteryNum + i
            self.tenCurCount = self.tenCurCount
                + (self.limitCsv.LotteryWeekLimit[costIndex]
                    or self.limitCsv.LotteryWeekLimit[#self.limitCsv.LotteryWeekLimit]
                    or 0)
        end
        self.tenOpenLab.text = string.format(ZhString.GuildTreasure_OpenTen, self.tenOpenCount)
    else
        leftCount = #self.limitCsv.GuildAssetWeekLimit - treasureNum
        costIconName = Table_Item[BtnPhase.guildAsset.costId].Icon
        self.limitLab.text = string.format(ZhString.GuildTreasure_GuildLimit, leftCount)
        self.curCount = self.limitCsv.GuildAssetWeekLimit[treasureNum + 1]
            or self.limitCsv.GuildAssetWeekLimit[treasureNum]
        self.tenOpenCount = 0
        self.tenCurCount = 0
    end
    local showTenOpen = bLottery and 0 < self.tenOpenCount
    if showTenOpen then
        self:Show(self.tenOpenBtn.gameObject)
        self:Show(self.scoreLimitTen.gameObject)
    else
        self:Hide(self.tenOpenBtn.gameObject)
        self:Hide(self.scoreLimitTen.gameObject)
    end
    local openBtnPos = self.openBtn.transform.localPosition
    local transform = self.openBtn.transform
    transform.localPosition = LuaGeometry.GetTempVector3(showTenOpen and -170 or 0, openBtnPos.y,
        openBtnPos.z)
    local scoreLimitPos = self.scoreLimit.transform.localPosition
    local transform2 = self.scoreLimit.transform
    transform2.localPosition = LuaGeometry.GetTempVector3(showTenOpen and -170 or 0, scoreLimitPos.y,
        scoreLimitPos.z)
    self.scoreLimit.gameObject:SetActive(bLottery)
    self.scoreLimitTen.gameObject:SetActive(showTenOpen)
    if self.limitCsv.NoNeedCredit and self.limitCsv.NoNeedCredit == 1 then
        self.scoreLimit.gameObject:SetActive(false)
        self.scoreLimitTen.gameObject:SetActive(false)
    end
    IconManager:SetItemIcon(costIconName, self.costIcon)
    IconManager:SetItemIcon(costIconName, self.tenCostIcon)
    self.CostNum.text = self.curCount
    self.tenCostNum.text = self.tenCurCount
    local rate = GameConfig.GuildTreasure.QuotaRate or 10
    self.quotaLimit = self.limitCsv.MoneyID == 100 and self.curCount // rate
        or self.curCount * 10000
    self.tenQuotaLimit = self.limitCsv.MoneyID == 100 and self.tenCurCount // rate
        or self.tenCurCount * 10000
    self.scoreLimit.text = string.format(ZhString.GuildTreasure_GuildTreaSure,
        MyselfProxy.Instance:GetQuota(), self.quotaLimit)
    self.scoreLimitTen.text = string.format(ZhString.GuildTreasure_GuildTreaSure,
        MyselfProxy.Instance:GetQuota(), self.tenQuotaLimit)
end

function GuildTreasureView:_updataArrowByService()
    local d = GuildTreasureProxy.Instance.arrowPos
    local pb = GuildCmd_pb
    if d == pb.ETREASUREPOINT_LEFT then
        self:Show(self.leftBtn)
        self:Hide(self.rightBtn)
    elseif d == pb.ETREASUREPOINT_RIGHT then
        self:Hide(self.leftBtn)
        self:Show(self.rightBtn)
    elseif d == pb.ETREASUREPOINT_NONE then
        self:Hide(self.leftBtn)
        self:Hide(self.rightBtn)
    elseif d == pb.ETREASUREPOINT_ALL then
        self:Show(self.leftBtn)
        self:Show(self.rightBtn)
    end
end

function GuildTreasureView:_updataArrow(data)
    local index = GuildTreasureProxy.Instance:GetPreviewIndex(data)
    if index == 0 then
        self:Hide(self.leftBtn)
        self:Hide(self.rightBtn)
    elseif index == 1 then
        self:Hide(self.rightBtn)
        self:Show(self.leftBtn)
    elseif index == 2 then
        self:Hide(self.leftBtn)
        self:Show(self.rightBtn)
    elseif index == 3 then
        self:Show(self.leftBtn)
        self:Show(self.rightBtn)
    end
end

function GuildTreasureView:PlayTweenPos(onCheckDetail)
    if self.onCheckDetail == onCheckDetail then
        return
    end
    self.onCheckDetail = onCheckDetail
    Zero[1] = 0
    endVector3[1] = -226
    self.mainViewTweenPos.enabled = true
    self.mainViewTweenPos.from = onCheckDetail and Zero or endVector3
    self.mainViewTweenPos.to = onCheckDetail and endVector3 or Zero
    self.mainViewTweenPos.duration = tweenDuration
    self.mainViewTweenPos:ResetToBeginning()
    self.mainViewTweenPos:PlayForward()
    self.mainViewTweenPos:SetOnFinished(function()
        self.mainViewTweenPos.enabled = false
    end)
    Zero[1] = 800
    endVector3[1] = -198
    self.itemTweenPos.enabled = true
    self.itemTweenPos.from = onCheckDetail and Zero or endVector3
    self.itemTweenPos.to = onCheckDetail and endVector3 or Zero
    self.itemTweenPos.duration = tweenDuration
    self.itemTweenPos:ResetToBeginning()
    self.itemTweenPos:PlayForward()
    self.itemTweenPos:SetOnFinished(function()
        self.itemTweenPos.enabled = false
    end)
end
