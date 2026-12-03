-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Pvp/MyWarbandTeamData.txt

autoImport("WarbandTeamData")
MyWarbandTeamData = class("MyWarbandTeamData", WarbandTeamData)
MyWarbandTeamData.EMPTY = "EMPTY"
local MAX_MEMBER_NUM = 12

function MyWarbandTeamData:ctor(data, proxy)
    self.proxy = proxy
    self.membersMap = {}
    self.memberArray = {}
    self.viewMembers = {}
    MAX_MEMBER_NUM = proxy and proxy:GetMinSignupMemberCount() or 12
    self:Update(data)
end

function MyWarbandTeamData:Update(data)
    self.id = data.guid
    self.name = data.warbandname
    self.signup = data.signup
    self.score = data.score
    self:UpdateMembers(data.memberinfo)
    self:RemoveMembers(data.delmembers)
end

function MyWarbandTeamData:IsSignUp()
    return self.signup
end

function MyWarbandTeamData:UpdateMembers(datas)
    if not datas then
        return
    end
    for i = 1, #datas do
        datas[i].proxy = self.proxy
        self:UpdateMember(datas[i])
    end
end

function MyWarbandTeamData:UpdateMember(data)
    data.proxy = self.proxy
    local member = self:GetMemberByGuid(data.charid)
    if member then
        member:SetData(data)
    else
        self:AddMember(data)
    end
end

local mem = nil

function MyWarbandTeamData:CheckMatchValid(enterLv)
    mem = self:GetMembers()
    for i = 1, #mem do
        if mem[i].level < enterLv then
            MsgManager.ShowMsgByID(7305, enterLv)
            return
        end
    end
    return true
end

function MyWarbandTeamData:CheckAllPrepared()
    mem = self:GetMembers()
    for i = 1, #mem do
        if not mem[i].prepare then
            return false
        end
    end
    return true
end

function MyWarbandTeamData:CheckAllReady()
    return self:CheckAllPrepared() and true or false
end

function MyWarbandTeamData:IsFull()
    local memberNum = self.memberNum
    if not memberNum then
        return memberNum
    end
    return MAX_MEMBER_NUM <= self.memberNum
end

function MyWarbandTeamData:GetViewMembers()
    local data = self:GetMembers()
    TableUtility.ArrayClear(self.viewMembers)
    for i = 1, #data do
        self.viewMembers[#self.viewMembers + 1] = data[i]
    end
    local emptyCount = MAX_MEMBER_NUM - #data
    if not (0 < emptyCount) then
        return self.viewMembers
    end
    for i = 1, emptyCount do
        self.viewMembers[#self.viewMembers + 1] = MyWarbandTeamData.EMPTY
    end
    return self.viewMembers
end

function MyWarbandTeamData:GetTeamName()
    return self.name
end

function MyWarbandTeamData:GetLeaderName()
    local leader = self:GetLeader()
    return leader and leader.name or ""
end

function MyWarbandTeamData:CanSignUp()

end
