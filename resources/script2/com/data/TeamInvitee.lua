-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/TeamInvitee.txt

TeamInvitee = class("TeamInvitee")

function TeamInvitee:SetId(id, cat)
    self.id = id
    self.cat = cat
    self:reset()
end

function TeamInvitee:reset()
    self.team_id = nil
    self.group_team_id = nil
    self.team_member_count = nil
    self.team_cfg_id = nil
    self.isGroupInvite = nil
end

function TeamInvitee:SetTeamInfo(server_data)
    self.team_id = server_data.teamid
    self.group_team_id = server_data.groupteamid
    self.team_member_count = server_data.team_member_count
    self.team_cfg_id = server_data.teamcfgid
end

function TeamInvitee:IsGroupInvite(var)
    self.isGroupInvite = var
end

function TeamInvitee:IsTeam()
    local team_id = self.team_id
    if not team_id then
        return team_id
    end
    if self.team_id == 0 then
        team_id = false
    else
        team_id = not self:IsGroupTeam()
    end
    return team_id
end

function TeamInvitee:IsMultiMember()
    local team_member_count = self:IsTeam()
    if not team_member_count then
        return team_member_count
    end
    team_member_count = self.team_member_count
    if not team_member_count then
        return team_member_count
    end
    return 1 < self.team_member_count
end

function TeamInvitee:IsGroupTeam()
    local group_team_id = self.group_team_id
    if not group_team_id then
        return group_team_id
    end
    return self.group_team_id ~= 0
end

function TeamInvitee:IsTeamFull()
    if not self.team_cfg_id or not self.team_member_count then
        return false
    end
    local maxmember = TeamData.MaxMemberCount(self.team_cfg_id)
    return maxmember <= self.team_member_count
end

function TeamInvitee:IsSingle()
    local team_member_count = self.team_member_count
    if not team_member_count then
        return team_member_count
    end
    return self.team_member_count == 1
end

function TeamInvitee:IsCat()
    return nil ~= self.cat
end
