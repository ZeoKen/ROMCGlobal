-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/Chat/FunctionChatIO.txt

local IOPathConfig = autoImport("IOPathConfig")
FunctionChatIO = class("FunctionChatIO")

function FunctionChatIO.Me()
    if nil == FunctionChatIO.me then
        FunctionChatIO.me = FunctionChatIO.new()
    end
    return FunctionChatIO.me
end

function FunctionChatIO:ctor()
    self:Init()
    self:Reset()
end

function FunctionChatIO:Init()
    self.chatListName = "PrivateChatList.bytes"
    self.limitDayNum = 7
    self.speechFormat = ".mp3"
end

function FunctionChatIO:Reset()
    self.isLoadedContent = {}
    self.saveCacheList = {}
    self.chatList = {}
    self.isLoadChatList = false
end

function FunctionChatIO:CheckLocalFiles()
    ((DiskFileHandler.Ins())):EnterPrivateChat();
    ((DiskFileHandler.Ins())):EnterChat()
    self.privateChatRootPath = IOPathConfig.Paths.USER.PrivateChat
    self.chatSpeechRootPath = IOPathConfig.Paths.USER.ChatSpeech
    if ServerTime.CurServerTime() == nil then
        return
    end
    local currentServerTime = ServerTime.CurServerTime() / 1000
    local dateDirectory = FileDirectoryHandler.GetChildrenName(self.privateChatRootPath)
    if dateDirectory == nil then
        return
    end
    for i = 1, #dateDirectory do
        local foldstr = string.split(dateDirectory[i], "-")
        if 1 < #foldstr
            and not ClientTimeUtil.TransTimeStrToTimeTick(dateDirectory[i], currentServerTime,
                self.limitDayNum) then
            FileDirectoryHandler.DeleteDirectory(self.privateChatRootPath .. "/" .. dateDirectory[i])
        end
    end
end

function FunctionChatIO:AddSaveCache(chatId, data)
    if not data then
        return
    end
    do
        local cellType = data:GetCellType()
        if cellType and cellType == ChatTypeEnum.SystemMessage then
            return
        end
        local chat = ClientPrivateChatIO_pb.ChatData()
        chat.id = data:GetId()
        chat.time = data:GetTime()
        chat.str = data:GetStr()
        chat.audioId = data:GetVoiceid()
        chat.audioLength = data:GetVoicetime()
        chat.expressionId = data:GetExpressionId()
        chat.photo = data:GetPhotoInfo()
        chat.postcard = data:GetPostcardInfo()
        if self.saveCacheList[chatId] == nil then
            self.saveCacheList[chatId] = ClientPrivateChatIO_pb.PrivateChatDatas()
        end
        table.insert(self.saveCacheList[chatId].msgs, chat)
    end
end

function FunctionChatIO:SaveChatContent()
    local dirPath = self:GetServerTimeDirectory(self.privateChatRootPath)
    if dirPath == nil then
        return
    end
    for k, v in pairs(self.saveCacheList) do
        local path = dirPath .. "/" .. k .. ".bytes"
        local str = v:SerializeToString()
        local bytes = NetUtil.GetNewBytes(#str)
        for i = 1, #str do
            NetUtil.SetByteByIndex(bytes, string.byte(str, i), i - 1)
        end
        FileDirectoryHandler.AppendBytesToFile(path, bytes)
    end
    self.saveCacheList = {}
end

function FunctionChatIO:SaveChatList(datas)
    if self.privateChatRootPath == nil then
        return
    end
    local path = self.privateChatRootPath .. "/" .. self.chatListName
    local list = ClientPrivateChatIO_pb.PrivateChatList()
    for k, v in pairs(datas) do
        local chat = ClientPrivateChatIO_pb.ListData()
        chat.id = v.id
        chat.unreadCount = v.unreadCount or 0
        chat.chatTime = v.chatTime or 0
        table.insert(list.msgs, chat)
    end
    local str = list:SerializeToString()
    local bytes = NetUtil.GetNewBytes(#str)
    for i = 1, #str do
        NetUtil.SetByteByIndex(bytes, string.byte(str, i), i - 1)
    end
    FileDirectoryHandler.WriteFile(path, bytes)
end

function FunctionChatIO:ReadChatContentById(chatId)
    self.isLoadedContent[chatId] = true
    if self.privateChatRootPath == nil then
        return
    end
    local dateDirectory = FileDirectoryHandler.GetChildrenName(self.privateChatRootPath)
    local content = ClientPrivateChatIO_pb.PrivateChatDatas()
    if not dateDirectory then
        return content.msgs
    end
    for i = 1, #dateDirectory do
        local foldstr = string.split(dateDirectory[i], "-")
        if 1 < #foldstr then
            local path = self.privateChatRootPath .. "/" .. dateDirectory[i] .. "/" .. chatId
                .. ".bytes"
            local bytes = FileIOHelper.ReadBytes(path)
            if bytes then
                for i2 = 1, #bytes do
                    local b = Slua.ToString(bytes[i2])
                    local datas = ClientPrivateChatIO_pb.PrivateChatDatas()
                    datas:ParseFromString(b)
                    for j = 1, #datas.msgs do
                        table.insert(content.msgs, datas.msgs[j])
                    end
                end
            end
        end
    end
    return content.msgs
end

function FunctionChatIO:ReadChatList()
    if self.privateChatRootPath == nil then
        return
    end
    self.chatList = {}
    local path = self.privateChatRootPath .. "/" .. self.chatListName
    local bytes = FileDirectoryHandler.LoadFile(path)
    if not bytes then
        return
    end
    do
        local b = Slua.ToString(bytes)
        local datas = ClientPrivateChatIO_pb.PrivateChatList()
        datas:ParseFromString(b)
        for i = 1, #datas.msgs do
            self.chatList[datas.msgs[i].id] = datas.msgs[i]
        end
    end
end

function FunctionChatIO:ReadChatListById(chatId)
    if self.privateChatRootPath == nil then
        return
    end
    if not self.isLoadChatList then
        self:ReadChatList()
        self.isLoadChatList = true
    end
    return self.chatList[chatId]
end

function FunctionChatIO:SavePrivateChatSpeech(id, bytes)
    local dirPath = self:GetServerTimeDirectory(self.privateChatRootPath)
    if dirPath == nil then
        return
    end
    local path = dirPath .. "/" .. id .. self.speechFormat
    FileDirectoryHandler.WriteFile(path, bytes)
    return path
end

function FunctionChatIO:SaveChatSpeech(id, bytes)
    local dirPath = self.chatSpeechRootPath
    if dirPath == nil then
        return
    end
    local path = dirPath .. "/" .. id .. self.speechFormat
    local currentServerTime = ServerTime.CurServerTime() or -1
    local b = DiskFileManager.Instance:SaveFile(path, bytes, currentServerTime / 1000)
    return path
end

function FunctionChatIO:ReadChatSpeech(id, time)
    if self.privateChatRootPath == nil then
        return
    end
    if self.chatSpeechRootPath == nil then
        return
    end
    if time == nil then
        time = 0
    end
    local dateTime = ClientTimeUtil.FormatTimeTick(time)
    local path = self.privateChatRootPath .. "/" .. dateTime .. "/" .. id .. self.speechFormat
    local bytes = FileDirectoryHandler.LoadFile(path)
    if bytes ~= nil then
        return bytes, path
    end
    do
        local currentServerTime = ServerTime.CurServerTime() or -1
        path = self.chatSpeechRootPath .. "/" .. id .. self.speechFormat
        bytes = DiskFileManager.Instance:LoadFile(path, currentServerTime / 1000)
    end
    return bytes, path
end

function FunctionChatIO:GetServerTimeDirectory(rootPath)
    if ServerTime.CurServerTime() == nil then
        return nil
    end
    if rootPath == nil then
        return nil
    end
    local currentServerTime = ServerTime.CurServerTime() / 1000
    local dateTime = ClientTimeUtil.FormatTimeTick(currentServerTime)
    local dirPath = rootPath .. "/" .. dateTime
    if not FileDirectoryHandler.ExistDirectory(dirPath) then
        FileDirectoryHandler.CreateDirectory(dirPath)
    end
    return dirPath
end
