-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Team/TeamRecruitData.txt

TeamRecruitData = class("TeamRecruitData")

function TeamRecruitData:ctor(recruitData)
    self:SetData(recruitData)
end

function TeamRecruitData:SetData(recruitData)
    if recruitData then
        self.name = recruitData.launch_name
        self.raidname = recruitData.activity_name
        self.zoneid = recruitData.zoneid
        self.realzoneid = recruitData.realzoneid
        self.serverid = recruitData.serverid
        self.memberNum = recruitData.owner_count
        self.fullMemberNum = recruitData.max_count
        redlog("TeamRecruitData:SetData name=" .. tostring(self.name),
            "raidname=" .. tostring(self.raidname))
        return
    else
        return
    end
end

function TeamRecruitData:GetMemberNum()
    return self.memberNum
end

function TeamRecruitData:GetFullMemberNum()
    return self.fullMemberNum
end
