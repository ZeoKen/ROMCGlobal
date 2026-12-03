-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/FunctionTeamInvite.txt

local NewInviteTeammemberType = { Invite = 1, Apply = 2 }
FunctionTeamInvite = class("FunctionTeamInvite")

function FunctionTeamInvite.Me()
    if nil == FunctionTeamInvite.me then
        FunctionTeamInvite.me = FunctionTeamInvite.new()
    end
    return FunctionTeamInvite.me
end

function FunctionTeamInvite:ctor()
    self:Init()
end

function FunctionTeamInvite:Init()
    FunctionTeamInvite.Options = {}
    FunctionTeamInvite.Options[NewInviteTeammemberType.Invite] = FunctionTeamInvite.newInvite
    FunctionTeamInvite.Options[NewInviteTeammemberType.Apply] = FunctionTeamInvite.newApply
end

function FunctionTeamInvite.tryExecuteNewInvite(invitee, cb)
    if not invitee then
        return
    end
    local _TeamProxy = TeamProxy.Instance
    if not _TeamProxy:IHaveTeam()
        or not _TeamProxy:CheckIHaveLeaderAuthority()
        or _TeamProxy:IHaveGroup()
        or not invitee
        or not invitee:IsTeam() then
        return false
    end
    local type = nil
    if _TeamProxy:IsMyTeamFull() or not invitee:IsSingle() then
        if TeamProxy.Instance:GetMyTeamMemberCount() == 1 and not invitee:IsTeamFull() then
            type = NewInviteTeammemberType.Apply
        end
    else
        type = NewInviteTeammemberType.Invite
    end
    if not type then
        return false
    end
    local call = FunctionTeamInvite.Options[type]
    if nil == call then
        return false
    end
    call(invitee, cb)
    return true
end

function FunctionTeamInvite.newInvite(invitee, cb)
    if invitee then
        MsgManager.ConfirmMsgByID(494,
            function()
                FunctionTeamInvite.do_InviteMember(invitee, cb)
            end,
            function()
                FunctionTeamInvite.do_InviteGroup(invitee, cb)
            end,
            nil, nil)
        return
    else
        return
    end
end

function FunctionTeamInvite.newApply(invitee, cb)
    if invitee then
        MsgManager.ConfirmMsgByID(493,
            function()
                local function cb2()
                    FunctionTeamInvite.do_InviteMember(invitee, cb)
                end

                ServiceSessionTeamProxy.Instance:CallExitTeam(TeamProxy.Instance.myTeam.id, cb2)
            end,
            function()
                FunctionTeamInvite.do_InviteGroup(invitee, cb)
            end,
            nil, nil)
        return
    else
        return
    end
end

function FunctionTeamInvite.do_InviteMember(invitee, cb)
    if not invitee then
        return
    end
    if Game.MapManager:IsPVPMode_TeamPws() then
        MsgManager.ShowMsgByIDTable(25930)
        return
    end
    if Game.MapManager:IsPVPMode_TransferFight() or Game.MapManager:IsPVPMode_PoringFight() then
        MsgManager.ShowMsgByIDTable(3606)
        return
    end
    local isInGroup = TeamProxy.Instance:IsInMyGroup(invitee.id)
    if isInGroup then
        MsgManager.ShowMsgByIDTable(333)
        return
    end
    if invitee.isGroupInvite == nil
        and TeamProxy.Instance:CheckIHaveGroupLeaderAuthority()
        and TeamProxy.Instance:IsMyTeamFull() then
        invitee.isGroupInvite = true
    end
    local user_guid = invitee:IsCat() and Game.Myself.data.id or invitee.id
    ServiceSessionTeamProxy.Instance:CallInviteMember(user_guid, invitee.cat, nil, nil,
        invitee.isGroupInvite)
    if cb then
        cb()
    end
end

function FunctionTeamInvite.do_InviteGroup(invitee, cb)
    if not invitee then
        return
    end
    if PvpProxy.Instance:Is12PvpInMatch() then
        MsgManager.ShowMsgByID(25984)
        return
    end
    if Game.MapManager:IsPVPMode_TeamPws() then
        MsgManager.ShowMsgByIDTable(25930)
        return
    end
    if Game.MapManager:IsPveMode_Thanatos() or Game.MapManager:IsPvPMode_TeamTwelve() then
        MsgManager.ShowMsgByID(25960)
        return
    end
    local isInGroup = TeamProxy.Instance:IsInMyGroup(invitee.id)
    if isInGroup then
        MsgManager.ShowMsgByIDTable(333)
        return
    end

    local function call()
        ServiceSessionTeamProxy.Instance:CallInviteGroupTeamCmd(invitee.id)
    end

    if invitee:IsMultiMember() then
        MsgManager.ConfirmMsgByID(496,
            function()
                call()
            end)
    else
        call()
    end
    if cb then
        cb()
    end
end

function FunctionTeamInvite:HandleQueryUserTeamInfo(data)
    if data then
        FunctionPlayerTip.Me():HandleQueryUserTeamInfo(data)
        return
    else
        return
    end
end

function FunctionTeamInvite:InviteMember(invitee, invite_callback)
    local matchStatus, etype = PvpProxy.Instance:GetCurMatchStatus()
    if matchStatus and etype == PvpProxy.Type.TeamPws then
        if matchStatus.isprepare or matchStatus.ismatch then
            MsgManager.ShowMsgByID(25984)
            return
        end
    end
    if PvpProxy.Instance:Is12PvpInMatch() then
        MsgManager.ShowMsgByID(25984)
        return
    end
    if not invitee then
        return
    end
    if FunctionTeamInvite.tryExecuteNewInvite(invitee, invite_callback) then
        return
    end
    if not invitee:IsMultiMember()
        or not TeamProxy.Instance:IHaveTeam()
        or TeamProxy.Instance:IHaveGroup()
        or not (1 < TeamProxy.Instance:GetMyTeamMemberCount()) then
        FunctionTeamInvite.do_InviteMember(invitee, invite_callback)
    else
        FunctionTeamInvite.do_InviteGroup(invitee, invite_callback)
    end
end

function FunctionTeamInvite:InviteGroup(invitee, invite_callback)
    if FunctionTeamInvite.tryExecuteNewInvite(invitee, invite_callback) then
        return
    end
    FunctionTeamInvite.do_InviteGroup(invitee, invite_callback)
end
