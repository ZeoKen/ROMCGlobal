-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/ChatSystem/ChatSystemManager.txt

ChatSystemManager = class("ChatSystemManager")
local NotifyInterval = 0.5

function ChatSystemManager:ctor()

end

function ChatSystemManager:CheckChatContent(content)
    if content == "/memo" then
        helplog("存储临时储存点")
        ServiceUserEventProxy.Instance:CallSystemStringUserEvent(UserEvent_pb.ESYSTEMSTRING_MEMO)
        return true
    else
        return false
    end
end

function ChatSystemManager:CheckCanDestroy(datas)
    for i = #datas, 1, -1 do
        if datas[i]:CanDestroy() then
            if datas[i].__cname ~= "RecruitTeamData" then
                ReusableObject.Destroy(datas[i])
            end
            table.remove(datas, i)
        end
    end
end

function ChatSystemManager:AddNotifyChat(channel)
    self.dirtyChannel = channel
end

function ChatSystemManager:Update(time, deltaTime)
    if self.dirtyChannel == nil then
        return
    end
    if self.notifyTime ~= nil and time < self.notifyTime then
        return
    end
    self.notifyTime = time + NotifyInterval
    local data = ChatRoomProxy.Instance:GetMessagesByChannel(self.dirtyChannel)
        or ChatZoomProxy.Instance:Message()
    if not data then
        self.dirtyChannel = nil
        return
    end
    do
        local length = #data
        if 0 < length then
            GameFacade.Instance:sendNotification(ServiceEvent.ChatCmdChatRetCmd, data[length])
        end
        self.dirtyChannel = nil
    end
end
