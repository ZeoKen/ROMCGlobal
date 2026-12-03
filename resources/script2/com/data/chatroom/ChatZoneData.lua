-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ChatRoom/ChatZoneData.txt

ChatZoneData = class("ChatZoneData")

function ChatZoneData:ctor(data)
    self:SetData(data)
end

function ChatZoneData:SetData(data)
    if not data then
        return
    end
    self.tip = data.tip
    self.userid = data.userid
    self.name = data.name
    do
        local content = nil
        if self.tip == SceneChatRoom_pb.ECHATROOMTIP_JOIN then
            content = ZhString.Chat_join
        elseif self.tip == SceneChatRoom_pb.ECHATROOMTIP_EXIT then
            content = ZhString.Chat_exit
        elseif self.tip == SceneChatRoom_pb.ECHATROOMTIP_KICK then
            content = ZhString.Chat_kick
        elseif self.tip == SceneChatRoom_pb.ECHATROOMTIP_OWNERCHANGE then
            content = ZhString.Chat_ownerchange
        end
        self.str = self.name .. content
        self.cellType = ChatTypeEnum.SystemMessage
    end
end

function ChatZoneData:GetStr()
    return self.str
end

function ChatZoneData:GetCellType()
    return self.cellType
end

function ChatZoneData:GetChannel()
    return ChatChannelEnum.Zone
end
