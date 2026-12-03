-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/UIEmojiView.txt

autoImport("UIEmojiCombineCell")
UIEmojiView = class("UIEmojiView", ContainerView)
UIEmojiView.ViewType = UIViewType.ChatLayer
UIEmojiView.TabNames = {
    [1] = ZhString.UIEmojiView_FavoriteTabName,
    [2] = ZhString.UIEmojiView_EmojiTabName,
    [3] = ZhString.UIEmojiView_ActionTabName
}
local num = 18
local doubleActionWaitTimeOut = 3000
local num2 = 1000
local emojiClickCdTimeInEditMode = 200
local chatRoomProxy, isSendExpressionAvailable = nil
local ExpressionType = ChatRoomProxy.ExpressionType

function UIEmojiView:Init()
    self.BlockEmojiClick = false
    self.BlockEmojiClickTwId = nil
    if not chatRoomProxy then
        chatRoomProxy = ChatRoomProxy.Instance
    end
    isSendExpressionAvailable = not GameConfig.SystemForbid.ChatText
    self.favoriteData = chatRoomProxy.favoriteExpressions
    self.tempFavoriteData = {}
    self:InitView()
    self:MapViewInterest()
end

function UIEmojiView:InitView()
    self.bord = self:FindGO("Bord")
    self:InitEmojiCtl()
    self:InitTabs()
    self:InitEditModeCtrls()
end

function UIEmojiView:InitEmojiCtl()
    local wrapConfig = {
        wrapObj = self:FindGO("EmojiContainer"),
        pfbNum = 13,
        control = UIEmojiCombineCell,
        cellName = "UIEmojiCombineCell",
        dir = 2,
        disableDragIfFit = true
    }
    self.emojiCtl = WrapCellHelper.new(wrapConfig)
    self.emojiCtl:AddEventListener(MouseEvent.MouseClick, self.HandleClick, self)
    self.emojiCtl:AddEventListener(EmojiEvent.SwapEmoji, self.SwapEmoji, self)
    self.emojiCtl:AddEventListener(EmojiEvent.DeleteEmoji, self.DeleteEmoji, self)
    self:_ForEachEmojiCell(function(cell)
        cell:SetTogglePredicate(function()
            return TableUtility.TableFindByPredicate(self.tempFavoriteData,
                function(pos, data)
                    return cell.id == data.id and cell.type == data.type
                end)
        end)
    end)
    self.emojiWrapTrans = self.emojiCtl.wrap.transform
end

function UIEmojiView:InitTabs()
    self.tabGrid = self:FindComponent("Tabs", UIGrid)
    self.favoriteTabToggle = self:FindTabToggle("FavoriteTab")
    self.emojiTabToggle = self:FindTabToggle("EmojiTab")
    self.actionTabToggle = self:FindTabToggle("ActionTab")
    self.actTab = self:FindGO("ActionTab")
    self.actWidget = self:FindComponent("Background", UISprite, self.actTab)
    self:RegisterRedTipCheck(SceneTip_pb.EREDSYS_ACTION, self.actWidget, 7, { -5, -5 })
    self.roleExpressionToggle = self:FindTabToggle("RoleExpressionTab")
    self.tabToggles = {
        self.favoriteTabToggle, self.emojiTabToggle, self.actionTabToggle, self.roleExpressionToggle
    }
    self.tabIconSps = {}
    local tabGO, longPress, iconSp = nil
    for i = 1, #self.tabToggles do
        tabGO = self.tabToggles[i].transform.parent.gameObject
        self:AddClickEvent(tabGO,
            function()
                self:SelectTab(i)
            end)
        longPress = tabGO:GetComponent(UILongPress)

        function longPress.pressEvent(obj, state)
            self:PassEvent(TipLongPressEvent.UIEmojiView, { state, i })
        end

        iconSp = self:FindComponent("Icon", GradientUISprite, tabGO)
        if iconSp then
            self.tabIconSps[i] = iconSp
        end
    end
end

function UIEmojiView:InitEditModeCtrls()
    self.editModeBtn = self:FindGO("EditModeBtn")
    self:AddClickEvent(self.editModeBtn,
        function()
            self:SetEditMode(not self.isEditMode)
        end)
    self.editModeCtrl = self:FindGO("EditModeCtrl")
    local confirm = self:FindGO("ConfirmBtn")
    self:AddClickEvent(confirm,
        function()
            self:TryUpdateFavoriteExpression()
        end)
    self.favoriteCountLabel = self:FindComponent("FavoriteCount", UILabel)
end

function UIEmojiView:HandleClick(cellctl)
    local interval = cellctl and cellctl.actCfg and cellctl.actCfg.IntervalTime
    if not interval then
        self:ClickCell(cellctl)
        return
    end
    if MyselfProxy.Instance:IsActionInCD(cellctl.id) then
        return
    end
    do
        local hour, min, sec = ClientTimeUtil.GetHourMinSec(interval)
        local msgMin = hour * 60 + min + sec / 60
        local hour_format = string.format(ZhString.FashionStar_CDMsg, msgMin)
        MsgManager.ConfirmMsgByID(43718,
            function()
                self:ClickCell(cellctl)
            end,
            nil, nil, hour_format)
    end
end

function UIEmojiView:ClickCell(cellctl)
    if not cellctl.content.activeSelf then
        return
    end
    if self.BlockEmojiClick then
        MsgManager.ShowMsgByID(49)
        return
    end
    if cellctl.forbiddenByScene then
        return
    end
    local downID = Game.Myself.data:GetDownID()
    if downID and downID ~= 0 then
        MsgManager.ShowMsgByID(43538)
        return
    end
    self:StartBlockEmojiClick()
    if self.isEditMode then
        if cellctl.editMode == UIEmojiEditMode.Toggle then
            if cellctl.toggle.value then
                TableUtility.ArrayRemoveByPredicate(self.tempFavoriteData,
                    function(data)
                        return cellctl.type == data.type and cellctl.id == data.id
                    end)
            else
                if not (#self.tempFavoriteData < num) then
                    MsgManager.ShowMsgByID(38258)
                    return
                end
                if cellctl.type ~= ExpressionType.RoleExpression then
                    ChatRoomProxy._InsertNewExpressionData(self.tempFavoriteData, cellctl.type,
                        cellctl.id)
                end
            end
            self:UpdateTab()
        end
    else
        local myself = Game.Myself
        if cellctl.type ~= UIEmojiType.Action or cellctl.forbidState == 1 then
            if cellctl.type ~= UIEmojiType.Emoji or cellctl.forbidState == 2 then
                if cellctl.type == UIEmojiType.RoleExpression then
                    if myself.assetRole:CurBodySupportExpression() then
                        myself.assetRole:SetExpression(cellctl.id, true)
                    else
                        MsgManager.ShowMsgByID(41141)
                    end
                end
            else
                local roleid = Game.Myself.data.id
                self:sendNotification(EmojiEvent.PlayEmoji, { roleid = roleid, emoji = cellctl.id })
                ServiceNUserProxy.Instance:CallUserActionNtf(roleid, cellctl.id,
                    SceneUser2_pb.EUSERACTIONTYPE_EXPRESSION)
                if self:CheckSendExpressionAvailable() then
                    FunctionSecurity.Me():TryDoRealNameCentify(function()
                        local expression = ReusableTable.CreateTable()
                        expression.type = cellctl.type
                        expression.id = cellctl.id
                        local target = Game.Myself:GetLockTarget()
                        local targetData = target and target.data
                        local msgId = chatRoomProxy:GetRandomExpressionTextId(cellctl.type,
                            cellctl.id, targetData)
                        ServiceChatCmdProxy.Instance:CallChatCmd(ChatChannelEnum.Current,
                            msgId and Table_ExpressionText[msgId].Msg or "",
                            targetData and targetData.id, nil, nil, nil, nil, nil, expression)
                        ReusableTable.DestroyAndClearTable(expression)
                    end)
                end
            end
        else
            if myself.data:IsTransformed() then
                MsgManager.ShowMsgByIDTable(830)
                return
            end
            local sdata = UIEmojiCell.TryReplaceMyProfessionAction(cellctl.id)
            if string.find(sdata.Name, "ride_") and not myself.assetRole:HasActionRaw(sdata.Name) then
                local _BagProxy = BagProxy.Instance
                local mount = _BagProxy.roleEquip:GetMount()
                if mount then
                    local sites = mount.equipInfo:GetEquipSite()
                    ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_OFF, sites[1],
                        mount.id, false)
                end
                local fmount = _BagProxy.fashionEquipBag:GetMount()
                if fmount then
                    local sites = fmount.equipInfo:GetEquipSite()
                    ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_OFFFASHION, sites[1],
                        fmount.staticData.id, false)
                end
            end
            if sdata.Condition == 1 and not myself:IsOnSceneSeat() then
                MsgManager.ShowMsgByIDTable(925)
                return
            end
            if sdata.DoubleAction then
                self.doubleActionWaitDeadline = ServerTime.CurClientTime() + doubleActionWaitTimeOut
                ServiceUserEventProxy.Instance:CallDoubleAcionEvent(0, sdata.id)
                return
            end
            local once = 0
                < TableUtility.ArrayFindIndex(GameConfig.OnlyOnceAction.action_id, sdata.id)
                or false
            myself:Client_PlayMotionAction(sdata.id, once)
            if self:CheckSendExpressionAvailable() then
                FunctionSecurity.Me():TryDoRealNameCentify(function()
                    local target = Game.Myself:GetLockTarget()
                    chatRoomProxy:CallExpressionChatCmd(ChatChannelEnum.Current, cellctl.type,
                        cellctl.id, target and target.data)
                end)
            end
        end
    end
end

function UIEmojiView:SwapEmoji(param)
    local item = param[1]
    local target = param[2]
    if self.isEditMode then
        self.tempFavoriteData[item.pos], self.tempFavoriteData[target.pos] = self.tempFavoriteData[target.pos], self.tempFavoriteData[item.pos]
        self:UpdateTab()
        return
    else
        return
    end
end

function UIEmojiView:DeleteEmoji(cellctl)
    if self.isEditMode then
        TableUtility.ArrayRemoveByPredicate(self.tempFavoriteData,
            function(data)
                return cellctl.type == data.type and cellctl.id == data.id
            end)
        self:UpdateTab()
        return
    else
        return
    end
end

function UIEmojiView:StartBlockEmojiClick()
    if self.BlockEmojiClickTwId then
        TimeTickManager.Me():ClearTick(self, self.BlockEmojiClickTwId)
        self.BlockEmojiClickTwId = nil
    end
    self.BlockEmojiClick = true
    local delayTime = self.isEditMode and emojiClickCdTimeInEditMode or num2
    local ret = TimeTickManager.Me():CreateOnceDelayTick(delayTime,
        function(self)
            self.BlockEmojiClick = false
            self.BlockEmojiClickTwId = nil
        end,
        self, 2)
    self.BlockEmojiClickTwId = ret.id
end

function UIEmojiView:OnEnter()
    UIEmojiView.super.OnEnter(self)
    self:sendNotification(MainViewEvent.EmojiViewShow, true)
    self:UpdateFavorite()
    local viewdata = self.viewdata.viewdata
    local state = viewdata and viewdata.state
    local tabForbid = viewdata and viewdata.tabForbid
    if tabForbid and type(tabForbid) == "table" then
        for i = 1, #tabForbid do
            if self.tabToggles[ tabForbid[i] ] then
                self.tabToggles[ tabForbid[i] ].transform.parent.gameObject:SetActive(false)
            end
        end
        self.tabGrid:Reposition()
        for i = 1, #self.tabToggles do
            if TableUtility.ArrayFindIndex(tabForbid, i) == 0 then
                self:SelectTab(i)
                break
            end
        end
    end
    if state then
        self:Forbid(state)
    end
    if Game.Myself:IsDead() then
        self:Forbid(1)
    end
    local go = self:FindGO("RoleExpressionTab")
    go:SetActive(FunctionUnLockFunc.Me():CheckCanOpen(10015) == true)
    Asset_Role.ExpressionSwitch = true
    self.doubleActionWaitDeadline = ServerTime.CurClientTime()
end

function UIEmojiView:Forbid(state)
    if self.isEditMode then
        return
    end
    self:_ForEachEmojiCell(function(cell)
        cell:Forbid(state)
    end)
end

function UIEmojiView:MapViewInterest()
    self:AddListenEvt(EmojiEvent.ShowBord, self.RecvShowBord)
    self:AddListenEvt(EmojiEvent.HideBord, self.RecvHideBord)
    self:AddListenEvt(PhotographModeChangeEvent.ModeChangeEvent, self.RecvForbid)
    self:AddListenEvt(MyselfEvent.DeathBegin, self.HandleDeathBegin)
    self:AddListenEvt(MyselfEvent.ReliveStatus, self.HandleReliveStatus)
    self:AddListenEvt(ServiceEvent.ChatCmdUpdateFavoriteExpressionChatCmd, self.UpdateFavorite)
    self:AddListenEvt(MyselfEvent.DoubleAction_Ready, self.HandleDoubleActionReady)
end

function UIEmojiView:HandleDeathBegin(note)
    self:Forbid(1)
end

function UIEmojiView:HandleReliveStatus(note)
    self:Forbid(0)
end

function UIEmojiView:HandleDoubleActionReady(note)
    local name_ch = GameConfig.TwinsAction.name_ch
    local id = note.body
    local isTimeOut = self.doubleActionWaitDeadline < ServerTime.CurClientTime()
    if name_ch and id and not isTimeOut then
        MsgManager.ShowMsgByIDTable(42113, name_ch[ Game.Config_DoubleActionBuff[id] ])
    end
end

function UIEmojiView:RecvForbid(note)
    self:Forbid(note.body or 0)
end

function UIEmojiView:RecvShowBord(note)
    self.bord:SetActive(true)
end

function UIEmojiView:RecvHideBord(note)
    self.bord:SetActive(false)
end

function UIEmojiView:OnExit()
    self:sendNotification(MainViewEvent.EmojiViewShow, false)
    self.emojiCtl:Destroy()
    Asset_Role.ExpressionSwitch = false
    UIEmojiView.super.OnExit(self)
end

function UIEmojiView:UpdateFavorite()
    self:SetEditMode(false)
    self:SelectTab(1)
end

function UIEmojiView:FindTabToggle(tabName)
    local tab = self:FindGO(tabName)
    if tab then
        return self:FindComponent("Tog", UIToggle, tab)
    else
        return
    end
end

function UIEmojiView:SelectTab(index)
    index = math.clamp(math.floor(index), 1, #self.tabToggles)
    if index == self.currentTabIndex then
        return
    end
    self.tabToggles[index].value = true
    local scaleFactor = nil
    for i = 1, #self.tabIconSps do
        scaleFactor = i == index and 1 or 0.8
        self.tabIconSps[i].transform.localScale = LuaGeometry.GetTempVector3(scaleFactor,
            scaleFactor, scaleFactor)
        local tabIconSp = self.tabIconSps[i]
        tabIconSp.gradientTop = i == index
            and LuaGeometry.GetTempVector4(0.8509803921568627, 1, 0.9882352941176471, 1)
            or LuaGeometry.GetTempVector4(0.7215686274509804, 0.7411764705882353, 0.8627450980392157,
                1)
        local tabIconSp2 = self.tabIconSps[i]
        tabIconSp2.gradientBottom = i == index and LuaGeometry.GetTempColor()
            or LuaGeometry.GetTempVector4(0.7215686274509804, 0.7411764705882353, 0.8627450980392157,
                1)
    end
    self.currentTabIndex = index
    self:UpdateTab(index)
    if index == 3 then
        RedTipProxy.Instance:SeenNew(SceneTip_pb.EREDSYS_ACTION)
    end
    local wrapPosY = self.emojiWrapTrans.localPosition.y
    self.emojiCtl:ResetPosition()
    local wrapPosX, _, wrapPosZ = LuaGameObject.GetLocalPosition(self.emojiWrapTrans)
    self.emojiWrapTrans.localPosition = LuaGeometry.GetTempVector3(wrapPosX, wrapPosY, wrapPosZ)
end

function UIEmojiView:UpdateTab(index)
    if not index then
        index = self.currentTabIndex
    end
    if not index then
        return
    end
    self.editModeBtn:SetActive(not self.isEditMode)
    self.editModeCtrl:SetActive(self.isEditMode)
    local datas = nil
    if index == 1 then
        datas = self.isEditMode and self.tempFavoriteData or self.favoriteData
        local posI = 1
        for k, v in pairs(datas) do
            v.pos = posI
            posI = posI + 1
        end
    elseif index == 2 then
        datas = chatRoomProxy:GetEmojiExpressions()
    elseif index == 3 then
        local actionDatas = self.actionDatas or {}
        self.actionDatas = actionDatas
        TableUtility.ArrayClear(self.actionDatas)
        local tbl = {}
        local skillActions = {}
        for _, d in pairs(Table_ActionAnime) do
            if not d.DoubleAction
                or UIEmojiCell.CheckIsPassiveActionByName(d.Name)
                or not UIEmojiCell.CheckDoubleActionValid(d.id) then
                if d.SkillAction and SkillProxy.Instance:GetLearnedSkill(d.SkillAction) then
                    ChatRoomProxy._InsertNewExpressionData(skillActions, UIEmojiType.Action, d.id)
                end
            else
                ChatRoomProxy._InsertNewExpressionData(tbl, UIEmojiType.Action, d.id)
            end
        end
        for i = 1, #tbl do
            TableUtility.ArrayPushBack(self.actionDatas, tbl[i])
        end
        for i = 1, #skillActions do
            TableUtility.ArrayPushBack(self.actionDatas, skillActions[i])
        end
        local remoteDatas = chatRoomProxy:GetActionExpressions()
        for i = 1, #remoteDatas do
            TableUtility.ArrayPushBack(self.actionDatas, remoteDatas[i])
        end
        local cfg = GameConfig.FashionStar and GameConfig.FashionStar.ActionLimit
        if cfg then
            for i = 1, #self.actionDatas do
                if cfg[self.actionDatas[i].id] and 1 < i then
                    local item = table.remove(self.actionDatas, i)
                    table.insert(self.actionDatas, 1, item)
                end
            end
        end
        datas = self.actionDatas
    elseif index == 4 then
        datas = chatRoomProxy:GetRoleExpressions()
    end
    self.emojiCtl:ResetDatas(self:ReUnitData(datas, 2))
    self.favoriteCountLabel.text = string.format("%s/%s", #self.tempFavoriteData, num)
    self:_ForEachEmojiCell(function(cell)
        local isEditMode = self.isEditMode and cell.type ~= ExpressionType.RoleExpression
        local value = cell
        local SetDragEnable = value.SetDragEnable
        local activeSelf
        if isEditMode then
            if index == 1 then
                activeSelf = cell.content.activeSelf
            else
                activeSelf = false
            end
        else
            activeSelf = isEditMode
        end
        SetDragEnable(value, activeSelf)
        local value2 = cell
        local SetEditMode = value2.SetEditMode
        local None
        if isEditMode then
            None = index == 1 and UIEmojiEditMode.Delete
                or UIEmojiEditMode.Toggle
                or UIEmojiEditMode.None
        else
            None = UIEmojiEditMode.None
        end
        SetEditMode(value2, None)
    end)
end

function UIEmojiView:SetEditMode(isEditMode)
    if isEditMode and self.currentTabIndex == 4 then
        MsgManager.ShowMsgByID(41240)
        return
    end
    self.isEditMode = isEditMode and true or false
    if isEditMode then
        TableUtility.TableClear(self.tempFavoriteData)
        TableUtility.ArrayShallowCopy(self.tempFavoriteData, self.favoriteData)
    end
    self:UpdateTab()
end

function UIEmojiView:CloseSelf()
    local function realCloseFunc()
        UIEmojiView.super.CloseSelf(self)
    end

    if self.isEditMode then
        UIUtil.PopUpConfirmYesNoView("", ZhString.UIEmojiView_ExitEditMode,
            function()
                self:TryUpdateFavoriteExpression()
                realCloseFunc()
            end,
            realCloseFunc, nil, ZhString.UniqueConfirmView_Confirm,
            ZhString.UniqueConfirmView_CanCel)
    else
        realCloseFunc()
    end
end

function UIEmojiView:TryUpdateFavoriteExpression()
    if #self.tempFavoriteData ~= #self.favoriteData then
        chatRoomProxy:CallUpdateFavoriteExpression(self.tempFavoriteData)
        return
    end
    local allSame = TableUtility.TableFindByPredicate(self.tempFavoriteData,
            function(pos, data)
                local element = self.favoriteData[pos]
                local ok
                if element == nil then
                    ok = false
                else
                    ok = element.id ~= data.id or element.type ~= data.type
                end
                return ok
            end)
        == nil
    if allSame then
        self:SetEditMode(false)
        return
    end
    chatRoomProxy:CallUpdateFavoriteExpression(self.tempFavoriteData)
end

function UIEmojiView:ReUnitData(datas, rowNum)
    self.unitData = self.unitData or {}
    TableUtility.ArrayClear(self.unitData)
    if not datas or not next(datas) then
        return self.unitData
    end
    do
        local i1, i2 = nil
        local index = 1
        for k, v in pairs(datas) do
            i1 = math.floor((index - 1) / rowNum) + 1
            i2 = math.floor((index - 1) % rowNum) + 1
            self.unitData[i1] = self.unitData[i1] or {}
            self.unitData[i1][i2] = v
            index = index + 1
        end
    end
    return self.unitData
end

function UIEmojiView:_ForEachEmojiCell(action, ...)
    if not self.emojiCtl then
        return
    end
    local combineCells = self.emojiCtl:GetCellCtls()
    local cells = nil
    for i = 1, #combineCells do
        cells = combineCells[i].childCells
        for j = 1, #cells do
            action(cells[j], ...)
        end
    end
end

function UIEmojiView:CheckSendExpressionAvailable()
    local isGuest = not not (BranchMgr.IsChina()
        and tonumber(((FunctionLogin.Me())):get_IsTmp()) == 1
        or OverseaHostHelper.isGuest == 1)
    local ok
    if isGuest then
        ok = false
    else
        ok = isSendExpressionAvailable
    end
    return ok
end

function UIEmojiView.PlayActionTypeEmoji(id)
    local myself = Game.Myself
    if myself.data:IsTransformed() then
        MsgManager.ShowMsgByIDTable(830)
        return
    end
    local sdata = UIEmojiCell.TryReplaceMyProfessionAction(id)
    if sdata.SkillAction then
        Game.Myself:Client_UseSkill(sdata.SkillAction, target, nil, nil, true)
        return
    end
    if string.find(sdata.Name, "ride_") and not myself.assetRole:HasActionRaw(sdata.Name) then
        local _BagProxy = BagProxy.Instance
        local mount = _BagProxy.roleEquip:GetMount()
        if mount then
            local sites = mount.equipInfo:GetEquipSite()
            ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_OFF, sites[1], mount.id,
                false)
        end
        local fmount = _BagProxy.fashionEquipBag:GetMount()
        if fmount then
            local sites = fmount.equipInfo:GetEquipSite()
            ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_OFFFASHION, sites[1],
                fmount.staticData.id, false)
        end
    end
    if sdata.Condition == 1 and not myself:IsOnSceneSeat() then
        MsgManager.ShowMsgByIDTable(925)
        return
    end
    if sdata.DoubleAction then
        return
    end
    local once = 0 < TableUtility.ArrayFindIndex(GameConfig.OnlyOnceAction.action_id, sdata.id)
        or false
    myself:Client_PlayMotionAction(sdata.id, once)
    local isGuest = not not (BranchMgr.IsChina()
        and tonumber(((FunctionLogin.Me())):get_IsTmp()) == 1
        or OverseaHostHelper.isGuest == 1)
    local _CheckSendExpressionAvailable
    if isGuest then
        _CheckSendExpressionAvailable = false
    else
        _CheckSendExpressionAvailable = not GameConfig.SystemForbid.ChatText
    end
    if _CheckSendExpressionAvailable then
        FunctionSecurity.Me():TryDoRealNameCentify(function()
            local target = Game.Myself:GetLockTarget()
            ChatRoomProxy.Instance:CallExpressionChatCmd(ChatChannelEnum.Current, UIEmojiType.Action,
                id, target and target.data)
        end)
    end
end
