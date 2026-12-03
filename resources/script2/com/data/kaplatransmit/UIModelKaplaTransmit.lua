-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/KaplaTransmit/UIModelKaplaTransmit.txt

UIModelKaplaTransmit = class("UIModelKaplaTransmit")
local gReusableTable = {}
local gReusableArray = {}
local teammatesDetail = {}
UIModelKaplaTransmit.ins = nil

function UIModelKaplaTransmit:Ins()
    if UIModelKaplaTransmit.ins == nil then
        UIModelKaplaTransmit.ins = UIModelKaplaTransmit.new()
    end
    return UIModelKaplaTransmit.ins
end

function UIModelKaplaTransmit:GetTeammates()
    local myselfTeamData = TeamProxy.Instance.myTeam
    if not TeamProxy.Instance:IHaveTeam() or myselfTeamData == nil then
        return nil
    end
    local teammates = myselfTeamData:GetPlayerMemberList(false, true)
    if teammates == nil then
        return nil
    end
    local myselfID = Game.Myself.data.id
    local interactNpcManager = Game.InteractNpcManager
    local teammatesID = {}
    for _, v in pairs(teammates) do
        local teamMemberData = v
        local isOnline = not teamMemberData:IsOffline()
        if isOnline then
            local teammateID = teamMemberData.id
            table.insert(teammatesID, teammateID)
            local teammateDetail = {}
            teammateDetail.isFollowing = interactNpcManager:GetMultiMountMasterID(teammateID)
                == myselfID
            teammateDetail.name = teamMemberData.name
            teammatesDetail[teammateID] = teammateDetail
        end
    end
    local followers = Game.Myself:Client_GetAllFollowers()
    if followers == nil then
        return teammatesID
    end
    for k, _ in pairs(followers) do
        local followerID = k
        if table.ContainsKey(teammatesDetail, followerID) then
            teammatesDetail[followerID].isFollowing = true
        end
    end
    return teammatesID
end

function UIModelKaplaTransmit:GetFollowingTeammates()
    local teammatesID = self:GetTeammates()
    if teammatesID == nil then
        return nil
    end
    local followingTeammatesID = {}
    for _, v in pairs(teammatesID) do
        local teammateID = v
        local teammateDetail = UIModelKaplaTransmit.Ins():GetTeammateDetail(teammateID)
        if teammateDetail.isFollowing then
            table.insert(followingTeammatesID, teammateID)
        end
    end
    return followingTeammatesID
end

function UIModelKaplaTransmit:GetTeammateDetail(teammate_id)
    self:GetTeammates()
    if teammatesDetail == nil then
        return nil
    else
        return teammatesDetail[teammate_id]
    end
end

function UIModelKaplaTransmit:AmITeamLeader()
    local leaderTeamMemberData = TeamProxy.Instance.myTeam:GetNowLeader()
    if leaderTeamMemberData == nil then
        return false
    end
    local myselfID = Game.Myself.data.id
    return leaderTeamMemberData.id == myselfID
end

function UIModelKaplaTransmit:GetHandInHandPlayerID()
    local followId = Game.Myself:Client_GetFollowLeaderID()
    local isHandFollow = Game.Myself:Client_IsFollowHandInHand()
    local handFollowerId = Game.Myself:Client_GetHandInHandFollower()
    local handTargetId = isHandFollow and followId or handFollowerId
    return handTargetId
end

function UIModelKaplaTransmit:GetHandInHandPlayerID_Teammate_NotCat()
    local handInHandPlayerID = ((UIModelKaplaTransmit.Ins())):GetHandInHandPlayerID()
    local isTeammate, isCat
    if handInHandPlayerID == nil or not (0 < handInHandPlayerID) or not isTeammate or isCat then
        return nil
    else
        return handInHandPlayerID
    end
end

function UIModelKaplaTransmit:PlayerIsCat(player_id)
    return TeamProxy.Instance:CheckIsCatByPlayerId(player_id)
end

function UIModelKaplaTransmit:IsTeammate(player_id)
    return TeamProxy.Instance:IsInMyTeam(player_id)
end
