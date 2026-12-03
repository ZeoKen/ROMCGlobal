-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/Tips/PlayerTip.txt

autoImport("BaseTip")
autoImport("UIEmojiCell")
autoImport("PlayerTipHomeCell")
autoImport("PetBagItemCell")
PlayerTip = class("PlayerTip", BaseTip)
local FindCreature = SceneCreatureProxy.FindCreature
local tempVector3 = LuaVector3.Zero()

function PlayerTip:Init()
    self:InitTip()
    self:AddListener()
end

function PlayerTip:InitTip()
    local cellObj = self:FindGO("HeadFace")
    self.faceCell = PlayerFaceCell.new(cellObj)
    self.faceCell:HideHpMp()
    self.idObj = self:FindGO("Id")
    self.bg = self:FindComponent("Bg", UISprite)
    self.lv = self:FindComponent("Lv", UILabel)
    self.name = self:FindComponent("Name", UILabel)
    self.guildName = self:FindComponent("GuildName", UILabel)
    self.guildIcon = self:FindComponent("GuildIcon", UISprite)
    self.birthdayTip = self:FindGO("BirthDayTip")
    self.constellationIcon = self:FindGO("ConstellationIcon"):GetComponent(UISprite)
    self.constellationIcon.gameObject:SetActive(false)
    self.id = self.idObj:GetComponent(UILabel)
    self.idlabel = self:FindComponent("Label", UILabel, self.idObj)
    self.labExpireTime = self:FindComponent("labExpireTime", UILabel)
    self.closecomp = self.gameObject:GetComponent(CloseWhenClickOtherPlace)

    function self.closecomp.callBack(go)
        self:CloseSelf()
    end

    self.m_funcBtnRoot = self:FindGO("FuncBtnPart")
    self.m_scrollView = self:FindGO("funcBtn/uiScrollView"):GetComponent(UIScrollView)
    self.grid = self:FindComponent("funcBtn/uiScrollView/FuncGrid", UIGrid)
    self.funcCtl = UIGridListCtrl.new(self.grid, RClickFuncCell, "PlayerTipFuncCell")
    self.funcCtl:AddEventListener(MouseEvent.MouseClick, self.ClickCell, self)
    self.socialPart = self:FindGO("SocialPart")
    self.sgrid = self:FindComponent("SocialGrid", UIGrid)
    self.socialCtl = UIGridListCtrl.new(self.sgrid, SocialIconCell, "SocialIconCell")
    self.socialCtl:AddEventListener(MouseEvent.MouseClick, self.ClickCell, self)
    self:InitChildBord()
    self:InitHomeBord()
    self.favoriteTip = self:FindGO("FavoriteTip")
    if self.favoriteTip then
        self.favoriteSp = self.favoriteTip:GetComponent(UISprite)
        self:AddClickEvent(self.favoriteTip,
            function()
                self:OnFavoriteClick()
            end)
    end
    self.server = self:FindGO("Server")
    self.serverLabel = self:FindGO("ServerLabel", self.server):GetComponent(UILabel)
    self.m_scrollView:ResetPosition()
    self.infoTable = self:FindGO("InfoTable"):GetComponent(UITable)
    self.profilePart = self:FindGO("ProfilePart")
    self.petQuickFightPart = self:FindGO("PetQuickFightPart")
    self.quickGrid = self:FindComponent("PetGrid", UIGrid, self.petQuickFightPart)
    self.quickPetTipLab = self:FindComponent("Tip", UILabel, self.petQuickFightPart)
    self.quickPetTipLab.text = ZhString.FightPet_Tip
    self.quickItemCtrl = UIGridListCtrl.new(self.quickGrid, PetBagItemCell, "BagItemCell")
    self.quickItemCtrl:SetNoScrollView(true)
    self.quickItemCtrl:AddEventListener(MouseEvent.MouseClick, self.ClickQuickItemCell, self)
    self.tagsPart = self:FindGO("Tags")
    self.tags = {}
    for i = 1, 3 do
        self.tags[i] = {}
        self.tags[i].go = self:FindGO("Tag" .. i)
        self.tags[i].label = self.tags[i].go:GetComponent(UILabel)
        self.tags[i].go:SetActive(false)
    end
    self.tagsPart:SetActive(false)
    self.signLabel = self:FindGO("SignLabel", self.profilePart):GetComponent(UILabel)
    self.fatePart = self:FindGO("FatePart")
    self.fateIcon = self:FindGO("FateIcon", self.fatePart):GetComponent(UISprite)
    self.fateLabel = self:FindGO("FateLabel", self.fatePart):GetComponent(UILabel)
    self.friendApplyPart = self:FindGO("FriendApplyPart", self.profilePart)
    self.talkBtn = self:FindGO("TalkBtn", self.profilePart)
    self.friendApplyTip = self:FindGO("FriendApplyTip"):GetComponent(UILabel)
    self:AddClickEvent(self.talkBtn,
        function()
            local tempArray = ReusableTable.CreateArray()
            tempArray[1] = self.playerTipData.id
            ServiceSessionSocialityProxy.Instance:CallAddRelation(tempArray,
                SocialManager.PbRelation.Chat)
            ReusableTable.DestroyArray(tempArray)
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                { view = PanelConfig.ChatRoomPage, viewdata = { key = "PrivateChat" } })
            GameFacade.Instance:sendNotification(ChatRoomEvent.UpdateSelectChat, self.playerTipData)
            if not self.profileData or not self.profileData.needpartner then
                return
            end
            do
                local dialogID = GameConfig.FriendApplyMessage
                    and GameConfig.FriendApplyMessage[self.profileData.needpartner].DialogID
                if dialogID and 0 < #dialogID then
                    local targetDialogID = dialogID[math.random(1, #dialogID)]
                    local dialogData = DialogUtil.GetDialogData(targetDialogID)
                    GameFacade.Instance:sendNotification(ChatRoomEvent.AutoSendMessageEvent,
                        dialogData.Text)
                end
            end
        end)
    self.GMEPart = self:FindGO("voice")
    self.GMEState1 = self:FindGO("voice/state1")
    self.GMEState2 = self:FindGO("voice/state2")
    self.GMEState3 = self:FindGO("voice/state3")
    self.m_gmeSpeaker = self:FindGO("voice/state1/Sprite"):GetComponent(UISprite)
end

function PlayerTip:AddListener()
    EventManager.Me():AddEventListener(ServiceEvent.UserEventQueryProfileUserEvent,
        self.HandleQueryUserInfo, self)
    EventManager.Me():AddEventListener(ServiceEvent.UserEventSyncFateRelationEvent,
        self.HandleFateRelation, self)
    EventManager.Me():AddEventListener(ItemEvent.PetUpdate, self.UpdateQuickPet, self)
end

function PlayerTip:AcitiveIdObj(b)
    self.idObj:SetActive(b)
end

function PlayerTip:ActiveCatExpireTimeObj(b)
    self.labExpireTime.gameObject:SetActive(b)
end

function PlayerTip:ClickCell(cellCtl)
    local funcData = cellCtl.data
    if funcData == nil then
        self:CloseSelf()
        return
    end
    local key = funcData.key
    local func = FunctionPlayerTip.Me():GetFuncByKey(key)
    if func then
        func(self.playerTipData)
    end
    if self.clickcallback then
        self.clickcallback(funcData)
    end
    local cfg = PlayerTipFuncConfig[key]
    if not cfg or not cfg.noCloseTip then
        self:CloseSelf()
    end
end

function PlayerTip:CloseSelf()
    ((FunctionPlayerTip.Me())):CloseTip()
end

function PlayerTip:OnEnter()

end

function PlayerTip:SetData(data)
    self.closecomp:ClearTarget()
    self:RemoveExpireTimeCheck()
    self.profileId = nil
    self:HideSocialityPart()
    self.isPetTip = data and data.ispet and true or false
    if not data then
        return
    end
    do
        local playerTipData = data.playerData
        if not playerTipData then
            self.closecallback = data.closecallback
            return
        end
        local headData = playerTipData.headData
        self.faceCell:SetData(headData)
        local level = playerTipData.level or 0
        local levelStr = ""
        if 0 < level then
            levelStr = string.format("Lv.%s ", level)
        end
        self.name.text = levelStr .. OverSea.LangManager.Instance():GetLangByKey(playerTipData.name)
        self.guildName.gameObject.transform.localPosition = LuaGeometry.GetTempVector3(-57, 20.6, 0)
        if data.isskada then
            self.name.text = OverSea.LangManager.Instance():GetLangByKey(playerTipData.name)
            self.guildName.text = string.format("Lv.%s", level)
            self.guildIcon.gameObject:SetActive(false)
        elseif not playerTipData.cat or playerTipData.cat == 0 then
            if playerTipData.robot == nil or playerTipData.robot == 0 then
                local showId = playerTipData.id
                if type(showId) ~= "number" then
                    showId = tonumber(showId)
                end
                if type(showId) == "number" then
                    self:AcitiveIdObj(true)
                    local limitNum = math.floor(math.pow(10, 12))
                    self.idlabel.text = string.format("%s", math.floor(showId % limitNum))
                else
                    self:AcitiveIdObj(false)
                end
                if not data.ispet and not data.isServant and not data.isBoki and not data.isBeing then
                    self.guildIcon.gameObject:SetActive(false)
                    self.tagsPart:SetActive(true)
                    if showId and showId ~= 0 then
                        self.profileId = showId
                        ServiceUserEventProxy.Instance:CallQueryFateRelationEvent(showId)
                        ServiceUserEventProxy.Instance:CallQueryProfileUserEvent(showId)
                        if playerTipData.id and playerTipData.id ~= 0 then
                            if not data.funckeys then
                                data.funckeys = {}
                            end
                            if TableUtility.ArrayFindIndex(data.funckeys, "ShowGUID") == 0 then
                                local showDetailIndex = TableUtility.ArrayFindIndex(data.funckeys,
                                    "ShowDetail")
                                table.insert(data.funckeys, showDetailIndex + 1, "ShowGUID")
                            end
                        end
                    end
                end
                if data.ispet then
                    self:UpdateQuickPet()
                else
                    self:Hide(self.petQuickFightPart)
                end
                if not playerTipData.guildname or playerTipData.guildname == "" then
                    self.guildName.text = ZhString.PlayerTip_NoGuildTip
                    self.guildIcon.color = LuaGeometry.GetTempVector4(0.4666666666666667,
                        0.4666666666666667, 0.4666666666666667, 1)
                else
                    self.guildName.text = string.format(ZhString.PlayerTip_GuildTip,
                        playerTipData.guildname)
                    self.guildIcon.color = LuaGeometry.GetTempVector4(0.6588235294117647,
                        0.6588235294117647, 0.6588235294117647, 1)
                end
                self.guildIcon.gameObject:SetActive(true)
            else
                self.guildIcon.gameObject:SetActive(true)
                self.guildIcon.color = LuaGeometry.GetTempVector4(0.6588235294117647,
                    0.6588235294117647, 0.6588235294117647, 1)
                if not playerTipData.guildname or playerTipData.guildname == "" then
                    self.guildName.text = ZhString.PlayerTip_NoGuildTip
                    self.guildIcon.color = LuaGeometry.GetTempVector4(0.4666666666666667,
                        0.4666666666666667, 0.4666666666666667, 1)
                else
                    self.guildName.text = string.format(ZhString.PlayerTip_GuildTip,
                        playerTipData.guildname)
                    self.guildIcon.color = LuaGeometry.GetTempVector4(0.6588235294117647,
                        0.6588235294117647, 0.6588235294117647, 1)
                end
            end
        else
            self:AcitiveIdObj(false)
            self.expiretime = playerTipData.expiretime or 0
            self:AddExpireTimeCheck()
            self.guildName.text = string.format(ZhString.PlayerTip_MasterTip,
                playerTipData.mastername)
            self.guildIcon.gameObject:SetActive(false)
            self.guildName.gameObject.transform.localPosition = LuaGeometry.GetTempVector3(-82, 20.6,
                0)
        end
        if data.isPippi then
            self.guildIcon.gameObject:SetActive(false)
        end
        if not playerTipData.serverid
            or playerTipData.serverid == 0
            or playerTipData.serverid == MyselfProxy.Instance:GetServerId() then
            self.server:SetActive(false)
        else
            self.server:SetActive(true)
            self.serverLabel.text = playerTipData.serverid
        end
        self:UpdateTipFunc(data.funckeys, playerTipData)
        self.playerTipData = playerTipData
        self:UpdateFavoriteTip(playerTipData.id)
        self:UpdateGMEStatus(playerTipData.id)
        self:ResizeBg()
        self.closecallback = data.closecallback
    end
end

function PlayerTip:UpdateQuickPet()
    if not self.isPetTip then
        self:Hide(self.petQuickFightPart)
        return
    end
    local petBagData = BagProxy.Instance.petBagData
    local quickPetCtn = petBagData:GetPetEggQuickPackUsedCount()
    local wasActive = self.petQuickFightPart.activeSelf
    if 0 < quickPetCtn then
        self:Show(self.petQuickFightPart)
        local quickItems = petBagData:GetQuickItems()
        self.quickItemCtrl:ResetDatas(quickItems)
    else
        self:Hide(self.petQuickFightPart)
    end
    if wasActive == self.petQuickFightPart.activeSelf then
        return
    end
    self:ResizeBg()
    do
        local tipsView = TipsView.me
        if tipsView and tipsView.currentTip == self then
            tipsView:ConstrainCurrentTip()
        end
    end
end

function PlayerTip:ClickQuickItemCell(cellCtl)
    local data = cellCtl.data
    if not data then
        return
    end
    local eggInfo = data.petEggInfo
    if not eggInfo then
        return
    end
    if eggInfo:IsFighting() then
        return
    end
    ServiceScenePetProxy.Instance:CallEggHatchPetCmd(nil, data.id, eggInfo.petid)
end

function PlayerTip:UpdateTipFunc(funckeys, playerTipData)
    if not funckeys then
        funckeys = FunctionPlayerTip.Me():GetPlayerFunckey(playerTipData.id)
    end
    local tempFunclist = {}
    local pushbackList = {}
    for i = 1, #funckeys do
        if not PlayerTipFuncConfig[ funckeys[i] ]
            or not PlayerTipFuncConfig[ funckeys[i] ].pushBackInArray then
            table.insert(tempFunclist, funckeys[i])
        else
            table.insert(pushbackList, funckeys[i])
        end
    end
    if pushbackList and 0 < #pushbackList then
        for i = 1, #pushbackList do
            table.insert(tempFunclist, pushbackList[i])
        end
    end
    funckeys = tempFunclist
    if not funckeys then
        self:ResizeChildBord();
        ((TipsView.Me())):ConstrainCurrentTip()
        return
    end
    do
        local funcDatas = {}
        local socialDatas = {}
        FunctionPlayerTip.Me():SetWhereIClickThisIcon(self:GetWhereIClickThisIcon())
        for i = 1, #funckeys do
            local state, otherName, isCancel = FunctionPlayerTip.Me():CheckTipFuncStateByKey(funckeys[i],
                playerTipData)
            local socialState = FunctionPlayerTip.Me():CheckTipSocialStateByKey(funckeys[i],
                playerTipData)
            if state == PlayerTipFuncState.InActive or socialState ~= 0 then
                if state ~= PlayerTipFuncState.InActive and socialState ~= 0 then
                    local singleData = {}
                    singleData.key = funckeys[i]
                    singleData.socialState = socialState
                    singleData.playerTipData = playerTipData
                    singleData.otherName = otherName
                    table.insert(socialDatas, singleData)
                    table.sort(socialDatas,
                        function(l, r)
                            local lstate = math.modf(l.socialState / 10)
                            local rstate = math.modf(r.socialState / 10)
                            return lstate < rstate
                        end)
                end
            else
                local tempData = {}
                tempData.key = funckeys[i]
                tempData.state = state
                tempData.playerTipData = playerTipData
                tempData.otherName = otherName
                tempData.isCancel = isCancel
                table.insert(funcDatas, tempData)
            end
        end
        self.socialCtl:ResetDatas(socialDatas)
        self.funcCtl:ResetDatas(funcDatas)
        self.grid:Reposition()
        self.sgrid:Reposition()
        local count = #funcDatas
        local height = nil
        local scrollPanel = self:FindGO("uiScrollView"):GetComponent(UIPanel)
        height = 4 < count and 136 or 60 * math.floor((count + 1) / 2)
        scrollPanel:SetRect(scrollPanel.baseClipRegion.x, scrollPanel.baseClipRegion.y,
            scrollPanel.baseClipRegion.z, height)
        self.m_scrollView:ResetPosition()
        self:ResizeChildBord();
        ((TipsView.Me())):ConstrainCurrentTip()
    end
end

function PlayerTip:UpdateFuncState(funcKey, state, newName)
    local keyCell = self:GetFuncCell(funcKey)
    if not keyCell then
        return
    end
    keyCell:SetState(state)
    if newName then
        keyCell:SetName(newName)
    end
end

function PlayerTip:HandleQueryUserTeamCmd()
    local _TeamProxy = TeamProxy.Instance
    if not _TeamProxy:IHaveTeam() then
        return
    end
    if _TeamProxy:IHaveGroup()
        or GameConfig.SystemForbid.Group
        or not _TeamProxy:CheckIHaveLeaderAuthority()
        or not self:IsTeam() then
        self:UpdateSocialState("InviteMember")
    else
        self:ChangeSocialFunc("InviteMember", "InviteGroup")
    end
end

function PlayerTip:UpdateSocialState(funcKey)
    local keyCell = self:GetSocialCell(funcKey)
    if keyCell then
        local socialState = FunctionPlayerTip.Me():CheckTipSocialStateByKey(funcKey,
            self.playerTipData)
        keyCell:SetSocialState(socialState)
    end
end

function PlayerTip:ChangeFunc(changeKey, toKey)
    if changeKey == toKey then
        return
    end
    local keyCell = self:GetFuncCell(changeKey)
    if not keyCell then
        return
    end
    do
        local playerTipData = self.playerTipData
        if not playerTipData then
            return
        end
        local state = FunctionPlayerTip.Me():CheckTipFuncStateByKey(toKey, playerTipData)
        if state ~= PlayerTipFuncState.InActive then
            local tempData = {}
            tempData.key = toKey
            tempData.state = state
            tempData.playerTipData = playerTipData
            keyCell:SetData(tempData)
        end
    end
end

function PlayerTip:ChangeSocialFunc(changeKey, toKey)
    if changeKey == toKey then
        return
    end
    local keyCell = self:GetSocialCell(changeKey)
    if not keyCell then
        return
    end
    do
        local playerTipData = self.playerTipData
        if not playerTipData then
            return
        end
        local state = FunctionPlayerTip.Me():CheckTipFuncStateByKey(toKey, playerTipData)
        local socialState = FunctionPlayerTip.Me():CheckTipSocialStateByKey(toKey, playerTipData)
        if state ~= PlayerTipFuncState.InActive then
            local tempData = {}
            tempData.key = toKey
            tempData.socialState = socialState
            tempData.playerTipData = playerTipData
            keyCell:SetData(tempData)
        end
    end
end

function PlayerTip:GetFuncCell(key)
    local keyCell = nil
    local cells = self.funcCtl:GetCells()
    for i = 1, #cells do
        local cell = cells[i]
        local data = cell and cell.data
        if data and data.key == key then
            keyCell = cell
            break
        end
    end
    return keyCell
end

function PlayerTip:GetSocialCell(key)
    local keyCell = nil
    local cells = self.socialCtl:GetCells()
    for i = 1, #cells do
        local cell = cells[i]
        local data = cell and cell.data
        if data and data.key == key then
            keyCell = cell
            break
        end
    end
    return keyCell
end

function PlayerTip:UpdateAddFriendBtn(playerTipData)
    local funcKey = "AddFriend"
    local state, otherName = FunctionPlayerTip.Me():CheckTipFuncStateByKey(funcKey, playerTipData)
    local tempData = {}
    local playerid = playerTipData.id
    if FriendProxy.Instance:IsFriend(playerid) then
        tempData.socialState = 11
    else
        tempData.socialState = 10
    end
    tempData.key = funcKey
    tempData.state = state
    tempData.playerTipData = playerTipData
    tempData.otherName = otherName
    self.addFriendBtn:SetData(tempData)
end

function PlayerTip:OnExit()
    self:RemoveExpireTimeCheck()
    EventManager.Me():RemoveEventListener(ServiceEvent.UserEventQueryProfileUserEvent,
        self.HandleQueryUserInfo, self)
    EventManager.Me():RemoveEventListener(ServiceEvent.UserEventSyncFateRelationEvent,
        self.HandleFateRelation, self)
    EventManager.Me():RemoveEventListener(ItemEvent.PetUpdate, self.UpdateQuickPet, self)
    if self.closecallback then
        self.closecallback()
    end
    return true
end

function PlayerTip:DestroySelf()
    GameObject.Destroy(self.gameObject)
end

function PlayerTip:AddIgnoreBound(obj)
    if self.gameObject and self.closecomp then
        self.closecomp:AddTarget(obj.transform)
    end
end

function PlayerTip:SetDesc(s1, s2, s3)
    self.name.text = s1
    self.guildName.text = s2
    self.guildName.color = LuaGeometry.GetTempVector4(0.6588235294117647, 0.6588235294117647,
        0.6588235294117647, 1)
    self.guildName.gameObject.transform.localPosition = LuaGeometry.GetTempVector3(-82, 20.6, 0)
    self.guildIcon.gameObject:SetActive(false)
    self.id.overflowMethod = 2
    self.id.text = s3
    self.idlabel.text = ""
end

function PlayerTip:InitChildBord()
    self.childBord = self:FindGO("ChildBord")
    self.child_Bg = self:FindComponent("CBg", UISprite, self.childBord)
    self.child_actionGrid = self:FindComponent("ActionGrid", UIGrid, self.childBord)
    self.childCtl = UIGridListCtrl.new(self.child_actionGrid, UIEmojiCell, "UIEmojiCell")
    self.childCtl:AddEventListener(MouseEvent.MouseClick, self.ClickActionCell, self)
end

function PlayerTip:ClickActionCell(cell)
    local data = Table_ActionAnime[cell.id]
    local d_action = data and data.DoubleAction
    if not d_action then
        return
    end
    local player = FindCreature(self.playerTipData.id)
    if player == nil then
        MsgManager.ShowMsgByIDTable(27101)
        return
    end
    if player:IsInBooth() then
        MsgManager.ShowMsgByIDTable(407)
        return
    end
    local cfg = GameConfig.TwinsAction
    if cfg.race
        and 0 < TableUtility.ArrayFindIndex(cfg.race, cell.id)
        and not PlayerData.CheckRace(player.data:GetProfesstion(), MyselfProxy.Instance:GetMyRace()) then
        MsgManager.ShowMsgByID(42114)
        return
    end
    if cfg.body
        and 0 < TableUtility.ArrayFindIndex(cfg.body, cell.id)
        and Asset_Role.CheckBodyGender(Game.Myself.assetRole, player.assetRole) then
        MsgManager.ShowMsgByIDTable(27104)
        return
    end
    local followId = Game.Myself:Client_GetFollowLeaderID()
    local isHandFollow = Game.Myself:Client_IsFollowHandInHand()
    local handFollowerId = Game.Myself:Client_GetHandInHandFollower()
    local handTargetId = isHandFollow and followId or handFollowerId
    if not handTargetId or handTargetId == 0 then
        ServiceNUserProxy.Instance:CallTwinsActionUserCmd(self.playerTipData.id, cell.id,
            SceneUser2_pb.ETWINS_OPERATION_REQUEST)
        self:HideChildBord()
        return
    end
    MsgManager.ShowMsgByIDTable(832)
end

function PlayerTip:IsTeam()
    if self.playerTipData then
        return self.playerTipData:IsTeam()
    else
        return false
    end
end

function PlayerTip:ResizeChildBord()
    self.child_Bg.height = self.bg.height
end

function PlayerTip:UpdateChildBordData()
    local actionDatas, actionCellData = ReusableTable.CreateArray()
    for _, actionData in pairs(Table_ActionAnime) do
        if actionData.DoubleAction
            and not UIEmojiCell.CheckIsPassiveActionByName(actionData.Name)
            and UIEmojiCell.CheckDoubleActionValid(actionData.id) then
            actionCellData = {}
            actionCellData.type = UIEmojiType.Action
            actionCellData.id = actionData.id
            actionCellData.name = actionData.Name
            table.insert(actionDatas, actionCellData)
        end
    end
    self.childCtl:ResetDatas(actionDatas)
    ReusableTable.DestroyAndClearArray(actionDatas)
end

function PlayerTip:ShowChildBord()
    self.childBord:SetActive(true)
    self:UpdateChildBordData()
    self.closecomp:ReCalculateBound()
end

function PlayerTip:HideChildBord()
    self.childBord:SetActive(false)
end

function PlayerTip:InitHomeBord()
    self.homeBord = self:FindGO("HomeBord")
    self.home_Bg = self:FindComponent("HBg", UISprite, self.homeBord)
    self.home_actionGrid = self:FindComponent("HomeGrid", UIGrid, self.homeBord)
    self.homeCtl = UIGridListCtrl.new(self.home_actionGrid, PlayerTipHomeCell, "PlayerTipHomeCell")
    self.homeCtl:AddEventListener(MouseEvent.MouseClick, self.ClickHomeCell, self)
end

function PlayerTip:ClickHomeCell(cell)
    local data = cell.data
    if not data then
        return
    end
    local ptdata = self.playerTipData
    local mode = data.mode or 0
    if mode == 0 then
        if not ptdata or not ptdata.homeid then
            MsgManager.ShowMsgByIDTable(43666)
            return
        end
        if ptdata.homeid == 0 then
            MsgManager.ShowMsgByIDTable(43666)
            return
        end
        ServiceHomeCmdProxy.Instance:CallEnterHomeCmd(ptdata.accid, ptdata.id,
            HomeCmd_pb.EHOUSETYPE_PRIVATE)
        self:CloseSelf()
    else
        if not ptdata or not ptdata.snow_room_id then
            MsgManager.ShowMsgByIDTable(43667)
            return
        end
        if ptdata.snow_room_id == 0 then
            MsgManager.ShowMsgByIDTable(43667)
            return
        end
        ServiceHomeCmdProxy.Instance:CallEnterHomeCmd(ptdata.accid, ptdata.id,
            HomeCmd_pb.EHOUSETYPE_SNOW)
        self:CloseSelf()
    end
    self:HideHomeBord()
end

local HomeCellHeight = 62

function PlayerTip:ResizeHomeBord()
    local cells = self.homeCtl:GetCells()
    local cellCount = cells and #cells or 0
    self.home_Bg.width = cellCount * HomeCellHeight
end

function PlayerTip:UpdateHomeBordData()
    local homeDatas, homeCellData = ReusableTable.CreateArray()
    local tbl = {}
    tbl.name = GameConfig.ExtraHomeFunctions
        and GameConfig.ExtraHomeFunctions[0]
        and GameConfig.ExtraHomeFunctions[0].name
        or ZhString.PlayerTip_DefaultHome
    tbl.mode = 0
    homeDatas[1] = tbl
    if not GameConfig.ExtraHomeFunctions then
        self.homeCtl:ResetDatas(homeDatas)
        ReusableTable.DestroyAndClearArray(homeDatas)
        return
    end
    for index, homeData in pairs(GameConfig.ExtraHomeFunctions) do
        if index ~= 0 then
            homeCellData = {}
            homeCellData.name = homeData.name
            homeCellData.mode = homeData.mode
            table.insert(homeDatas, homeCellData)
        end
    end
    self.homeCtl:ResetDatas(homeDatas)
    ReusableTable.DestroyAndClearArray(homeDatas)
end

function PlayerTip:ShowHomeBord()
    self.homeBord:SetActive(true)
    self:UpdateHomeBordData()
    self:ResizeHomeBord()
    self.closecomp:ReCalculateBound()
end

function PlayerTip:HideHomeBord()
    self.homeBord:SetActive(false)
end

function PlayerTip:HideGuildInfo()
    self.guildName.gameObject:SetActive(false)
end

function PlayerTip:AddExpireTimeCheck()
    local leftTime = nil
    if self.masterid == nil or self.masterid == Game.Myself.data.id then
        leftTime = self.expiretime - ServerTime.CurServerTime() / 1000
    else
        leftTime = 0
    end
    if 0 < leftTime then
        self:ActiveCatExpireTimeObj(true)
        self.timeTick = TimeTickManager.Me():CreateTick(0, 1000, self._Tick, self)
    else
        self:ActiveCatExpireTimeObj(false)
    end
end

function PlayerTip:_Tick(deltatime)
    local leftTime = self.expiretime - ServerTime.CurServerTime() / 1000
    if 0 < leftTime then
        self:UpdateLeftTime(leftTime)
    else
        self:RemoveExpireTimeCheck()
    end
end

function PlayerTip:UpdateLeftTime(leftTime)
    local timeText = ""
    local day, hour, min, sec = ClientTimeUtil.FormatTimeBySec(leftTime)
    if 0 < day then
        timeText = string.format(ZhString.PlayerTip_ExpireTime, day + 1)
        self.labExpireTime.text = timeText .. ZhString.PlayerTip_Day
    else
        timeText = string.format("%02d:%02d:%02d", hour, min, sec)
        self.labExpireTime.text = string.format(ZhString.PlayerTip_ExpireTime, timeText)
    end
end

function PlayerTip:RemoveExpireTimeCheck()
    self.expiretime = 0
    self:ActiveCatExpireTimeObj(false)
    if self.timeTick then
        self.timeTick:Destroy()
        self.timeTick = nil
    end
end

PlayerTipSource = { FromTeam = 1, FromGuild = 2 }

function PlayerTip:SetWhereIClickThisIcon(where)
    self.whereClick = where
end

function PlayerTip:GetWhereIClickThisIcon()
    return self.whereClick or PlayerTipSource.FromTeam
end

function PlayerTip:UpdateFavoriteTip(guid)
    if not self.favoriteTip then
        return
    end
    if FriendProxy.Instance:IsFriend(guid) then
        self.favoriteTip:SetActive(true)
    else
        self.favoriteTip:SetActive(false)
    end
    if FriendProxy.Instance:CheckIsFavorite(guid) then
        self.favoriteSp.color = ColorUtil.NGUIWhite
    else
        self.favoriteSp.color = ColorUtil.NGUIGray
    end
end

function PlayerTip:OnFavoriteClick()
    local guid = self.playerTipData.id
    if FriendProxy.Instance:CheckIsFavorite(guid) then
        ServiceUserEventProxy.Instance:CallActionFavoriteFriendUserEvent(nil, { guid })
        self.favoriteSp.color = ColorUtil.NGUIGray
    else
        ServiceUserEventProxy.Instance:CallActionFavoriteFriendUserEvent({ guid })
        self.favoriteSp.color = ColorUtil.NGUIWhite
    end
end

function PlayerTip:UpdateGMEStatus(id)
    if not GmeVoiceProxy.Instance:IsInRoom() then
        self.GMEPart:SetActive(false)
        return
    end
    if not TeamProxy.Instance:IsInMyTeam(id) then
        self.GMEPart:SetActive(false)
        return
    end
    self.GMEPart:SetActive(true)
    self.GMEState1:SetActive(false)
    self.GMEState2:SetActive(false)
    self.GMEState3:SetActive(false)
    local teamMemberGMEInfo = GmeVoiceProxy.Instance:GetMemberById(id)
    if teamMemberGMEInfo == nil or not teamMemberGMEInfo.IsSpeaking then
        self.GMEState3:SetActive(true)
    else
        self.GMEState1:SetActive(true)
    end
end

function PlayerTip:LockCall()
    if self.call_lock then
        return
    end
    self.call_lock = true
    if not self.lock_lt then
        self.lock_lt = TimeTickManager.Me():CreateOnceDelayTick(500,
            function(owner, deltaTime)
                self.lock_lt = nil
                self.call_lock = false
            end,
            self)
    end
end

function PlayerTip:CancelLockCall()
    if not self.call_lock then
        return
    end
    self.call_lock = false
    if self.lock_lt then
        self.lock_lt:Destroy()
        self.lock_lt = nil
    end
end

function PlayerTip:HandleUpdateFavoriteTip()
    self:CancelLockCall()
end

function PlayerTip:switchPage()
    self.showFuncs = not self.showFuncs
    self.profilePart:SetActive(not self.showFuncs)
    self.m_funcBtnRoot:SetActive(self.showFuncs)
    self.grid:Reposition()
end

function PlayerTip:HandleQueryUserInfo(note)
    local data = note.data
    if not data then
        return
    end
    if not self.profileId or self.profileId ~= data.charid then
        return
    end
    if not self.profileData then
        self.profileData = {}
    end
    do
        local profileData = data.profile
        TableUtility.TableShallowCopy(self.profileData, profileData)
        if not profileData then
            redlog("no profileData")
            return
        end
        self.profilePart:SetActive(true)
        local showTags = profileData.label
        for i = 1, 3 do
            if not showTags or not showTags[i] then
                self.tags[i].go:SetActive(false)
            else
                local tagName = Table_PlayerTag[ showTags[i] ]
                    and Table_PlayerTag[ showTags[i] ].Name
                    or "-"
                self.tags[i].go:SetActive(true)
                self.tags[i].label.text = tagName
            end
        end
        local constellationIndex = DateUtil.GetConstellation(profileData.birthmonth,
            profileData.birthday)
        local config = GameConfig.Constellation[constellationIndex]
        self.id.text = config and config.name
        self.id.overflowMethod = 0
        self.id.width = 62
        self.constellationIcon.spriteName = config and config.icon
        self.constellationIcon.gameObject:SetActive(true)
        self.idlabel.text = ""
        local timeInfo = os.date("*t", ServerTime.CurServerTime() / 1000)
        if timeInfo.month ~= profileData.birthmonth or timeInfo.day ~= profileData.birthday then
            self.birthdayTip:SetActive(false)
        else
            self.birthdayTip:SetActive(true)
            self.constellationIcon.gameObject:SetActive(false)
        end
        local showSign = profileData.signtext
        if not showSign or showSign ~= "" then
            self.signLabel.text = showSign
        else
            local initMessage = GameConfig.PlayerTagGroup.init_Message
                and GameConfig.PlayerTagGroup.init_Message[1]
                or 168119
            if initMessage then
                local dialogData = DialogUtil.GetDialogData(initMessage)
                self.signLabel.text = dialogData.Text
            end
        end
        local friendApplyType = profileData.needpartner or 1
        if not friendApplyType or friendApplyType == 0 or friendApplyType == 1 then
            self.friendApplyTip.text = ""
            self.friendApplyTip.gameObject:SetActive(false)
            self.friendApplyPart:SetActive(false)
        else
            self.friendApplyTip.gameObject:SetActive(true)
            self.friendApplyPart:SetActive(true)
            local config2 = GameConfig.FriendApplyMessage
                and GameConfig.FriendApplyMessage[friendApplyType]
            self.friendApplyTip.text = config2 and config2.TipText
        end
        self:ResizeBg()
    end
end

function PlayerTip:ResizeBg()
    self.infoTable:Reposition()
    local size = NGUIMath.CalculateRelativeWidgetBounds(self.infoTable.gameObject.transform)
    local height = size.size.y
    self.bg.height = height + 150
end

function PlayerTip:HandleFateRelation(note)
    if not self.profileId then
        return
    end
    local data = note.data
    if not data then
        return
    end
    do
        local fateid = data.fateid
        local eventConfig = Table_FateValue and Table_FateValue[fateid]
        self.fateLabel.text = eventConfig and eventConfig.text
        self.fatePart:SetActive(true)
        self:ResizeBg()
    end
end

function PlayerTip:HideSocialityPart()
    self.tagsPart:SetActive(false)
    self.profilePart:SetActive(false)
    self.constellationIcon.gameObject:SetActive(false)
    self.birthdayTip:SetActive(false)
    self.friendApplyTip.gameObject:SetActive(false)
    self.friendApplyPart:SetActive(false)
    self.fatePart:SetActive(false)
end

function PlayerTip:HandleFollowSelectMember()
    local cells = self.socialCtl:GetCells()
    if not cells then
        return
    end
    for i = 1, #cells do
        local cell = cells[i]
        if cell.data then
            if cell.data.key == "FollowMember" or cell.data.key == "CancelFollowMember" then
                self:ClickCell(cell)
                break
            end
        end
    end
end
