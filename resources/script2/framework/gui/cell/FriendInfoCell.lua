-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/FriendInfoCell.txt

autoImport("FriendBaseCell")
autoImport("TeamInvitee")
FriendInfoCell = class("FriendInfoCell", FriendBaseCell)
local BlueColor = Color(0.12156862745098039, 0.4549019607843137, 0.7490196078431373, 1)

local function CanShowName(label, text)
    local canWrap = label:Wrap(text, nil, label.height)
    return canWrap
end

local function GetEllipsisText(label, text)
    local length = StringUtil.getTextLen(text)
    for i = length - 1, 1, -1 do
        local result = StringUtil.getTextByIndex(text, 1, i) .. "..."
        if CanShowName(label, result) then
            return result
        end
    end
    return "..."
end

local function SetFriendName(label, data)
    if data.remark == nil or data.remark == "" then
        label.text = data.name
        UIUtil.WrapLabel(label)
        return
    end
    local displayName = string.format(ZhString.Friend_RemarkDisplay, data.remark, data.name)
    if CanShowName(label, displayName) then
        label.text = displayName
        return
    end
    local nameLength = StringUtil.getTextLen(data.name)
    for i = nameLength - 1, 0, -1 do
        local originalName = 0 < i and StringUtil.getTextByIndex(data.name, 1, i) .. "..." or "..."
        displayName = string.format(ZhString.Friend_RemarkDisplay, data.remark, originalName)
        if CanShowName(label, displayName) then
            label.text = displayName
            return
        end
    end
    label.text = GetEllipsisText(label, data.remark)
end

function FriendInfoCell:Init()
    self.invitee = TeamInvitee.new()
    self:FindObjs()
    self:AddButtonEvt()
    self:InitShow()
    self:AddCellClickEvent()
    self:AddEvents()
end

function FriendInfoCell:FindObjs()
    FriendInfoCell.super.FindObjs(self)
    self.cellContainer = self:FindGO("CellContainer")
    self.GuildIcon = self:FindGO("GuildIcon"):GetComponent(UISprite)
    self.guildIconGO = self.GuildIcon.gameObject
    self.GuildName = self:FindGO("GuildName"):GetComponent(UILabel)
    self.recallBtn = self:FindGO("RecallBtn"):GetComponent(UISprite)
    self.recallBtnGO = self.recallBtn.gameObject
    self.favoriteTip = self:FindGO("FavoriteTip")
    self.maskSP = self:FindGO("FavoriteMask"):GetComponent(UISprite)
    self.BtnContainer = self:FindGO("BtnContainer")
end

function FriendInfoCell:OnDestroy()
    FriendInfoCell.super.OnDestroy(self)
    self:RemoveEvents()
end

function FriendInfoCell:AddEvents()
    EventManager.Me():AddEventListener(ServiceEvent.SessionTeamQueryUserTeamInfoTeamCmd,
        self.HandleQueryUserTeamInfo, self)
end

function FriendInfoCell:RemoveEvents()
    EventManager.Me():RemoveEventListener(ServiceEvent.SessionTeamQueryUserTeamInfoTeamCmd,
        self.HandleQueryUserTeamInfo, self)
end

function FriendInfoCell:HandleQueryUserTeamInfo(evt)
    if not self.fromCellInviteBtn then
        return
    end
    local data = evt.data
    if data.charid == self.guid then
        self.fromCellInviteBtn = nil
        self.invitee:SetId(data.charid, nil)
        self.invitee:SetTeamInfo(data)
        FunctionTeamInvite.Me():InviteMember(self.invitee)
        return
    else
        return
    end
end

function FriendInfoCell:AddButtonEvt()
    self:AddClickEvent(self.recallBtnGO,
        function()
            self:Recall()
        end)
    local teamBtn = self:FindGO("teamBtn")
    self:AddClickEvent(teamBtn,
        function()
            self:CheckInviteMember()
        end)
    local chatBtn = self:FindGO("chatBtn")
    self:AddClickEvent(chatBtn,
        function()
            self:SendMessage()
        end)
end

function FriendInfoCell:SetData(data)
    if not data or not data.guid then
        self.cellContainer:SetActive(false)
    else
        self.guid = data.guid
        self.invitee:SetId(self.guid, nil)
        FriendInfoCell.super.SetData(self, data)
        SetFriendName(self.name, data)
        if self.maskSP then
            self.maskSP.enabled = false
        end
        self.cellContainer:SetActive(true)
        if data.guildname == "" then
            self.guildIconGO:SetActive(false)
            self.GuildName.text = ZhString.Friend_EmptyGuild
            ColorUtil.GrayUIWidget(self.GuildName)
        else
            self.guildIconGO:SetActive(true)
            self.GuildName.text = data.guildname
            self.GuildName.color = BlueColor
            local guildportrait = tonumber(data.guildportrait) or 1
            if Table_Guild_Icon[guildportrait] then
                local Icon = Table_Guild_Icon[guildportrait].Icon
                guildportrait = Icon or ""
            else
                guildportrait = ""
            end
            IconManager:SetGuildIcon(guildportrait, self.GuildIcon)
        end
        local canRecall = data:CheckCanRecall()
        self.recallBtnGO:SetActive(canRecall)
        if canRecall then
            self:SetRecall(data.recall)
        end
        self:UpdateFavoriteTip()
        self.BtnContainer:SetActive(data.offlinetime == 0 or AfkProxy.ParseIsAfk(data.afk))
        if self.offlineTip then
            local gameObject = self.offlineTip.gameObject
            local SetActive = gameObject.SetActive
            local ok
            if data.offlinetime == 0 then
                ok = false
            else
                ok = not AfkProxy.ParseIsAfk(data.afk)
            end
            SetActive(gameObject, ok)
        end
    end
end

function FriendInfoCell:SetRecall(bRecall)
    if bRecall then
        ColorUtil.DeepGrayUIWidget(self.recallBtn)
    else
        ColorUtil.WhiteUIWidget(self.recallBtn)
    end
end

function FriendInfoCell:Recall()
    if self.data == nil then
        return
    end
    if self.data.recall then
        MsgManager.ShowMsgByID(3620)
        return
    end
    if #FriendProxy.Instance:GetContractData() > GameConfig.Recall.max_recall_count then
        MsgManager.ConfirmMsgByID(3621,
            function()
                self:JumpShareView()
            end)
    else
        self:JumpShareView()
    end
end

function FriendInfoCell:JumpShareView()
    if ApplicationInfo.IsRunOnWindowns() then
        MsgManager.ShowMsgByID(43486)
        return
    end
    self:sendNotification(UIEvent.JumpPanel,
        { view = PanelConfig.RecallShareView, viewdata = self.data })
end

function FriendInfoCell:UpdateFavoriteTip()
    if not self.favoriteTip then
        return
    end
    if FriendProxy.Instance:CheckIsFavorite(self.guid) then
        self.favoriteTip:SetActive(true)
    else
        self.favoriteTip:SetActive(false)
    end
end

function FriendInfoCell:SetFavoriteTipActive(isActive)
    if not self.favoriteTip then
        return
    end
    isActive = isActive and true or false
    self.favoriteTip:SetActive(isActive)
end

function FriendInfoCell:GetFavoriteTipActive()
    if self.favoriteTip then
        return self.favoriteTip.activeSelf
    else
        return nil
    end
end

function FriendInfoCell:NegateFavoriteTip()
    if self.favoriteTip then
        self:SetFavoriteTipActive(not self:GetFavoriteTipActive())
        return
    else
        return
    end
end

function FriendInfoCell:ShowMask()
    if self.maskSP then
        self.maskSP.enabled = true
    end
end

function FriendInfoCell:HideMask()
    if self.maskSP then
        self.maskSP.enabled = false
    end
end

function FriendInfoCell:CheckInviteMember()
    if TeamProxy.Instance:IsInMyGroup(self.guid) then
        MsgManager.ShowMsgByIDTable(333)
        return false
    end
    self.fromCellInviteBtn = true
    ServiceSessionTeamProxy.Instance:CallQueryUserTeamInfoTeamCmd(self.guid)
    return true
end

function FriendInfoCell:SendMessage()
    local tempArray = ReusableTable.CreateArray()
    tempArray[1] = self.guid
    ServiceSessionSocialityProxy.Instance:CallAddRelation(tempArray, SocialManager.PbRelation.Chat)
    ReusableTable.DestroyArray(tempArray)
    local ptdata = PlayerTipData.new()
    ptdata:SetByFriendData(self.data)
    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
        { view = PanelConfig.ChatRoomPage, viewdata = { key = "PrivateChat" } })
    GameFacade.Instance:sendNotification(ChatRoomEvent.UpdateSelectChat, ptdata)
end
