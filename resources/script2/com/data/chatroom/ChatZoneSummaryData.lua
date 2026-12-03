-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ChatRoom/ChatZoneSummaryData.txt

ChatZoneSummaryData = reusableClass("ChatZoneSummaryData")
ChatZoneSummaryData.PoolSize = 10

function ChatZoneSummaryData:ctor()
    self.members = {}
end

function ChatZoneSummaryData:Update(data)
    if not data then
        return
    end
    self.ownerid = data.ownerid
    self.roomid = data.roomid
    self.name = data.name
    self.roomtype = data.roomtype
    self.maxnum = data.maxnum
    self.curnum = data.curnum
    self.pswd = data.pswd
    if not data.members then
        return
    end
    self:ClearMembers()
    for i = 1, #data.members do
        local chatdata = ChatZoneMemberData.CreateAsTable(data.members[i])
        chatdata:SetOwner(data.ownerid)
        table.insert(self.members, chatdata)
    end
end

function ChatZoneSummaryData:ClearMembers()
    for i = #self.members, 1, -1 do
        self.members[i]:Destroy()
        self.members[i] = nil
    end
end

function ChatZoneSummaryData:DoConstruct(asArray, serverData)
    self.ownerid = serverData.ownerid
    self.roomid = serverData.roomid
    self.name = serverData.name
    self.roomtype = serverData.roomtype
    self.maxnum = serverData.maxnum
    self.curnum = serverData.curnum
    self.pswd = serverData.pswd
    if #self.members ~= 0 then
        self:ClearMembers()
    end
    if not serverData.members then
        return
    end
    self:ClearMembers()
    for i = 1, #serverData.members do
        local chatdata = ChatZoneMemberData.CreateAsTable(serverData.members[i])
        chatdata:SetOwner(serverData.ownerid)
        table.insert(self.members, chatdata)
    end
end

function ChatZoneSummaryData:DoDeconstruct(asArray)
    self:ClearMembers()
end
