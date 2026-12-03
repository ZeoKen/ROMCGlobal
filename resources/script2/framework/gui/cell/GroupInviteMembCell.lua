-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/GroupInviteMembCell.txt

local BaseCell = autoImport("BaseCell")
GroupInviteMembCell = class("GroupInviteMembCell", BaseCell)
autoImport("PlayerFaceCell")

function GroupInviteMembCell:Init()
    self:InitCell()
end

function GroupInviteMembCell:InitCell()
    local portrait = self:FindGO("Portrait")
    self.faceCell = PlayerFaceCell.new(portrait)
    self:AddClickEvent(portrait,
        function(go)
            if not self.data then
                return
            end
            local type = self.data.type
            do
                local sdata = self.data.data
                local ptdata = PlayerTipData.new()
                local funckeys = nil
                if type == TeamInviteMemberType.Friend
                    or type == TeamInviteMemberType.NearlyTeamMember then
                    ptdata:SetByFriendData(sdata)
                elseif type == TeamInviteMemberType.GuildMember then
                    ptdata:SetByGuildMemberData(sdata)
                elseif type == TeamInviteMemberType.MemberCat then
                    funckeys = { "ShowDetail", "FireHireman" }
                    ptdata:SetByTeamMemberData(sdata)
                end
                local tipData = { playerData = ptdata, funckeys = funckeys }
                local sp = portrait:GetComponent(UIWidget)
                local playerTip = FunctionPlayerTip.Me():GetPlayerTip(sp, NGUIUtil.AnchorSide.Right)
                playerTip:SetData(tipData)

                function playerTip.clickcallback(funcData)
                    if funcData.key == "SendMessage" then
                        self.eventType = "CloseUI"
                        self:PassEvent(MouseEvent.MouseClick, self)
                    end
                end
            end
        end)
    self.name = self:FindComponent("Name", UILabel)
    self.lv = self:FindComponent("Lv", UILabel)
    self.pro = self:FindComponent("Pro", UILabel)
    self.restTip = self:FindGO("RestTip")
    self.restTime = self:FindComponent("RestTime", UILabel)
    self.inviteButton = self:FindGO("InviteButton")
    self:AddClickEvent(self.inviteButton,
        function(go)
            if self.buttonActive then
                self:PassEvent(MouseEvent.MouseClick, self)
            end
        end)
    self.inviteLabel = self:FindComponent("Label", UILabel, self.inviteButton)
    self.zoneid = self:FindComponent("Zone", UILabel)
    self.labTeamInfo = self:FindComponent("labTeamInfo", UILabel)
    self.diffServerObj = self:FindGO("DiffServer")
    self.diffServerIcon = self:FindGO("Icon", self.diffServerObj)
    self.diffServerId = self:FindComponent("Id", UILabel, self.diffServerObj)
end

function GroupInviteMembCell:SetData(data)
    self.data = data
    if data then
        self:Show(self.gameObject)
        local sdata = data.data
        if data.type == TeamInviteMemberType.Friend
            or data.type == TeamInviteMemberType.NearlyTeamMember then
            if sdata:IsSameServer() then
                self.diffServerObj:SetActive(false)
                local mzone = ChangeZoneProxy.Instance:ZoneNumToString(sdata.zoneid)
                self.zoneid.text = mzone
                local gameObject = self.zoneid.gameObject
                gameObject:SetActive(mzone ~= ""
                    and sdata.zoneid ~= MyselfProxy.Instance:GetZoneId())
            else
                self.diffServerObj:SetActive(true)
                self.zoneid.gameObject:SetActive(false)
                self.diffServerId.text = tostring(sdata.serverid)
            end
            self.name.text = sdata.name
            local proData = sdata.profession and Table_Class[sdata.profession]
            if proData then
                self.lv.text = "Lv." .. sdata.level
                self.pro.text = ProfessionProxy.GetProfessionNameFromSocialData(sdata)
            end
            local headImageData = HeadImageData.new()
            headImageData:TransByFriendData(sdata)
            self.faceCell:SetData(headImageData)
        elseif data.type == TeamInviteMemberType.GuildMember then
            local mzone = ChangeZoneProxy.Instance:ZoneNumToString(sdata.zoneid)
            self.zoneid.text = mzone
            local gameObject = self.zoneid.gameObject
            gameObject:SetActive(mzone ~= "" and sdata.zoneid ~= MyselfProxy.Instance:GetZoneId())
            self.name.text = sdata.name
            self.lv.text = "Lv." .. sdata.baselevel
            local proData = sdata.profession and Table_Class[sdata.profession]
            if proData then
                self.pro.text = ProfessionProxy.GetProfessionNameFromSocialData(sdata)
            end
            local headImageData = HeadImageData.new()
            headImageData:TransByGuildMemberData(sdata)
            self.faceCell:SetData(headImageData)
        elseif data.type == TeamInviteMemberType.MemberCat then
            self.name.text = sdata.name
            self.lv.text = "Lv." .. tostring(sdata.baselv)
            if sdata:IsHireMember() then
                self.pro.text = string.format(ZhString.TeamInviteMembCell_MasterTip,
                    sdata.mastername)
            else
                local proData = sdata.profession and Table_Class[sdata.profession]
                if proData then
                    self.pro.text = ProfessionProxy.GetProfessionNameFromSocialData(sdata)
                end
            end
            UIUtil.WrapLabel(self.pro)
            local headImageData = HeadImageData.new()
            headImageData:TransByTeamMemberData(sdata)
            self.faceCell:SetData(headImageData)
        end
        local isInTeam = TeamProxy.Instance:IsInMyGroup(data.id)
        self:ActiveInviteButton(not isInTeam)
        self.labTeamInfo.text = data.teamname and data.teamname ~= "" and data.teamname
            or ZhString.GroupInviteMembCell_Single
    else
        self:Hide(self.gameObject)
    end
    self:UpdateRestTip()
end

function GroupInviteMembCell:ActiveInviteButton(b, nosetlab)
    if self.data and self.data.catType == "ChangeCat" then
        self.buttonActive = true
        self.inviteLabel.text = ZhString.TeamInviteMembCell_ChangeCat
        self:SetTextureColor(self.inviteButton, Color(1, 1, 1))
        return
    end
    self.buttonActive = b
    if nosetlab ~= true then
        self.inviteLabel.text = b and ZhString.TeamInviteMembCell_Invite
            or ZhString.TeamInviteMembCell_Invited
    end
    if b then
        self:SetTextureColor(self.inviteButton, Color(1, 1, 1))
    else
        self:SetTextureGrey(self.inviteButton)
    end
end

function GroupInviteMembCell:UpdateRestTip()
    if self.data == nil or TeamInviteMemberType.MemberCat ~= self.data.type then
        self:RemoveRestTimeTick()
        self.eventType = "Invite"
        self.restTip:SetActive(false)
        return
    end
    local sdata = self.data.data
    local expiretime = sdata.expiretime or 0
    local curtime = ServerTime.CurServerTime() / 1000
    if expiretime == 0 or not (expiretime <= curtime) then
        self.eventType = "Invite"
        local resttime = sdata and sdata.resttime or 0
        local restSec = resttime - curtime
        if 0 < restSec then
            self.restTip:SetActive(true)
            if not self.restTimeTick then
                self.restTimeTick = TimeTickManager.Me():CreateTick(0, 1000, self.UpdateRestTime,
                    self)
            end
            self.faceCell:SetIconActive(false)
        else
            self.restTip:SetActive(false)
            self:RemoveRestTimeTick()
        end
    else
        self.eventType = "Hire"
        self.faceCell:SetIconActive(false)
        self.restTip:SetActive(true)
        self.restTime.text = ZhString.TeamInviteMembCell_ExpireTime
        self.inviteLabel.text = ZhString.TeamInviteMembCell_ReHire
        if sdata and sdata.masterid ~= Game.Myself.data.id then
            self:ActiveInviteButton(false, true)
        end
    end
end

function GroupInviteMembCell:UpdateRestTime()
    local sdata = self.data.data
    local resttime = sdata and sdata.resttime or 0
    local restSec = resttime - ServerTime.CurServerTime() / 1000
    if 0 < restSec then
        local min, sec = ClientTimeUtil.GetFormatSecTimeStr(restSec)
        self.restTime.text = string.format(ZhString.TeamInviteMembCell_RestTime, min, sec)
    else
        self:RemoveRestTimeTick()
    end
end

function GroupInviteMembCell:RemoveRestTimeTick()
    if self.restTimeTick then
        TimeTickManager.Me():ClearTick(self, 1)
        self.restTimeTick = nil
        self.faceCell:SetIconActive(true)
        self.restTime.text = ""
    end
end

function GroupInviteMembCell:OnRemove()
    self:RemoveRestTimeTick()
end
