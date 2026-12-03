-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/DiskFileHandler/DiskFileHandler.txt

DiskFileHandler = class("DiskFileHandler")
local IOPathConfig = autoImport("IOPathConfig")

function DiskFileHandler.Ins()
    if DiskFileHandler.ins == null then
        DiskFileHandler.ins = DiskFileHandler.new()
    end
    return DiskFileHandler.ins
end

function DiskFileHandler:EnterRoot()
    IOPathConfig.Init("", "")
    local usersDirectoryPath = IOPathConfig.Paths.Root
    local capacity = IOPathConfig.Datas.USER.Root.LRU_Count or 0
    local currentServerTime = ServerTime.CurServerTime() or -1
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(usersDirectoryPath, capacity,
            currentServerTime / 1000, false, false)
    else
        DiskFileManager.Instance:InitializeDirectory(usersDirectoryPath, currentServerTime / 1000,
            false)
    end
end

function DiskFileHandler:EnterExtension()
    local extensionDirectoryPath = IOPathConfig.Paths.Extension.Root
    local capacity = IOPathConfig.Datas.Extension.Root.LRUCount or 0
    local currentServerTime = ServerTime.CurServerTime() or -1
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(extensionDirectoryPath, capacity,
            currentServerTime / 1000, false, false)
    else
        DiskFileManager.Instance:InitializeDirectory(extensionDirectoryPath,
            currentServerTime / 1000, false)
    end
end

function DiskFileHandler:SetUser(user)
    self.user = user
end

function DiskFileHandler:SetServer(server)
    self.server = server
end

function DiskFileHandler:SetRole(role)
    self.role = role
end

function DiskFileHandler:GetServer()
    return self.server
end

function DiskFileHandler:EnterServer()
    IOPathConfig.Init(self.user, self.server, self.role)
    local userDirectoryPath = IOPathConfig.Paths.USER.UserGuid
    local capacity = IOPathConfig.Datas.USER.UserGuid.LRU_Count or 0
    local currentServerTime = ServerTime.CurServerTime()
    currentServerTime = currentServerTime == nil and -1 or currentServerTime / 1000
    local parentLRUCount = IOPathConfig.Datas.USER.Root.LRU_Count or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(userDirectoryPath, capacity,
            currentServerTime, 0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(userDirectoryPath, currentServerTime,
            0 < parentLRUCount)
    end
    local serverDirectoryPath = IOPathConfig.Paths.USER.Server
    capacity = IOPathConfig.Datas.USER.Server.LRU_Count or 0
    parentLRUCount = IOPathConfig.Datas.USER.UserGuid.LRU_Count or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(serverDirectoryPath, capacity,
            currentServerTime, 0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(serverDirectoryPath, currentServerTime,
            0 < parentLRUCount)
    end
    local roleDirectoryPath = IOPathConfig.Paths.USER.Role
    capacity = IOPathConfig.Datas.USER.Role.LRU_Count or 0
    parentLRUCount = IOPathConfig.Datas.USER.Server.LRU_Count or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(roleDirectoryPath, capacity,
            currentServerTime, 0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(roleDirectoryPath, currentServerTime,
            0 < parentLRUCount)
    end
    local accountDirectoryPath = IOPathConfig.Paths.Extension.Account
    local LRUCount = IOPathConfig.Datas.Extension.Account.LRUCount
    capacity = LRUCount or 0
    local LRUCount2 = IOPathConfig.Datas.Extension.Root.LRUCount
    parentLRUCount = LRUCount2 or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(accountDirectoryPath, capacity,
            currentServerTime, 0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(accountDirectoryPath, currentServerTime,
            0 < parentLRUCount)
    end
    local accountX_DirectoryPath = IOPathConfig.Paths.Extension.AccountX
    local LRUCount3 = IOPathConfig.Datas.Extension.AccountX.LRUCount
    capacity = LRUCount3 or 0
    local LRUCount4 = IOPathConfig.Datas.Extension.Account.LRUCount
    parentLRUCount = LRUCount4 or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(accountX_DirectoryPath, capacity,
            currentServerTime, 0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(accountX_DirectoryPath, currentServerTime,
            0 < parentLRUCount)
    end
    serverDirectoryPath = IOPathConfig.Paths.Extension.Server
    local LRUCount5 = IOPathConfig.Datas.Extension.Server.LRUCount
    capacity = LRUCount5 or 0
    local LRUCount6 = IOPathConfig.Datas.Extension.AccountX.LRUCount
    parentLRUCount = LRUCount6 or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(serverDirectoryPath, capacity,
            currentServerTime, 0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(serverDirectoryPath, currentServerTime,
            0 < parentLRUCount)
    end
    local serverX_DirectoryPath = IOPathConfig.Paths.Extension.ServerX
    local LRUCount7 = IOPathConfig.Datas.Extension.ServerX.LRUCount
    capacity = LRUCount7 or 0
    local LRUCount8 = IOPathConfig.Datas.Extension.Server.LRUCount
    parentLRUCount = LRUCount8 or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(serverX_DirectoryPath, capacity,
            currentServerTime, 0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(serverX_DirectoryPath, currentServerTime,
            0 < parentLRUCount)
    end
end

function DiskFileHandler:EnterBeautifulArea()
    local baPath = IOPathConfig.Paths.USER.ScenicSpot
    local capacity = IOPathConfig.Datas.USER.ScenicSpot.LRU_Count or 0
    local currentServerTime = ServerTime.CurServerTime()
    currentServerTime = currentServerTime == nil and -1 or currentServerTime / 1000
    local parentLRUCount = IOPathConfig.Datas.USER.Role.LRU_Count or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(baPath, capacity, currentServerTime,
            0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(baPath, currentServerTime, 0 < parentLRUCount)
    end
    local baPicturePath = IOPathConfig.Paths.USER.ScenicSpotPhoto
    capacity = IOPathConfig.Datas.USER.ScenicSpotPhoto.LRU_Count or 0
    parentLRUCount = IOPathConfig.Datas.USER.ScenicSpot.LRU_Count or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(baPicturePath, capacity, currentServerTime,
            0 < parentLRUCount, true)
    else
        DiskFileManager.Instance:InitializeDirectory(baPicturePath, currentServerTime,
            0 < parentLRUCount)
    end
    local baThumbnailPath = IOPathConfig.Paths.USER.ScenicSpotPreview
    capacity = IOPathConfig.Datas.USER.ScenicSpotPreview.LRU_Count or 0
    parentLRUCount = IOPathConfig.Datas.USER.ScenicSpot.LRU_Count or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(baThumbnailPath, capacity, currentServerTime,
            0 < parentLRUCount, true)
    else
        DiskFileManager.Instance:InitializeDirectory(baThumbnailPath, currentServerTime,
            0 < parentLRUCount)
    end
    local gamePhotoDirectoryPath = IOPathConfig.Paths.Extension.GamePhoto
    local LRUCount = IOPathConfig.Datas.Extension.GamePhoto.LRUCount
    capacity = LRUCount or 0
    local LRUCount2 = IOPathConfig.Datas.Extension.ServerX.LRUCount
    parentLRUCount = LRUCount2 or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(gamePhotoDirectoryPath, capacity,
            currentServerTime, 0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(gamePhotoDirectoryPath, currentServerTime,
            0 < parentLRUCount)
    end
    local scenicSpotPhotoDirectoryPath = IOPathConfig.Paths.Extension.ScenicSpotPhoto
    local LRUCount3 = IOPathConfig.Datas.Extension.ScenicSpotPhoto.LRUCount
    capacity = LRUCount3 or 0
    local LRUCount4 = IOPathConfig.Datas.Extension.GamePhoto.LRUCount
    parentLRUCount = LRUCount4 or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(scenicSpotPhotoDirectoryPath, capacity,
            currentServerTime, 0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(scenicSpotPhotoDirectoryPath, currentServerTime,
            0 < parentLRUCount)
    end
    local postcardDirectoryPath = IOPathConfig.Paths.Extension.Postcard
    local LRUCount5 = IOPathConfig.Datas.Extension.Postcard.LRUCount
    capacity = LRUCount5 or 0
    local LRUCount6 = IOPathConfig.Datas.Extension.ServerX.LRUCount
    parentLRUCount = LRUCount6 or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(postcardDirectoryPath, capacity,
            currentServerTime, 0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(postcardDirectoryPath, currentServerTime,
            0 < parentLRUCount)
    end
    local ssPhotoShareDP = IOPathConfig.Paths.Extension.ScenicSpotPhotoShare
    local LRUCount7 = IOPathConfig.Datas.Extension.ScenicSpotPhotoShare.LRUCount
    capacity = LRUCount7 or 0
    local LRUCount8 = IOPathConfig.Datas.Extension.ScenicSpotPhoto.LRUCount
    parentLRUCount = LRUCount8 or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(ssPhotoShareDP, capacity, currentServerTime,
            0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(ssPhotoShareDP, currentServerTime,
            0 < parentLRUCount)
    end
    local ssPhotoShareOriginDP = IOPathConfig.Paths.Extension.ScenicSpotPhotoShareOrigin
    local LRUCount9 = IOPathConfig.Datas.Extension.ScenicSpotPhotoShareOrigin.LRUCount
    capacity = LRUCount9 or 0
    local LRUCount10 = IOPathConfig.Datas.Extension.ScenicSpotPhotoShare.LRUCount
    parentLRUCount = LRUCount10 or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(ssPhotoShareOriginDP, capacity,
            currentServerTime, 0 < parentLRUCount, true)
    else
        DiskFileManager.Instance:InitializeDirectory(ssPhotoShareOriginDP, currentServerTime,
            0 < parentLRUCount)
    end
    local ssPhotoShareThumbnailDP = IOPathConfig.Paths.Extension.ScenicSpotPhotoShareThumbnail
    local LRUCount11 = IOPathConfig.Datas.Extension.ScenicSpotPhotoShareThumbnail.LRUCount
    capacity = LRUCount11 or 0
    local LRUCount12 = IOPathConfig.Datas.Extension.ScenicSpotPhotoShare.LRUCount
    parentLRUCount = LRUCount12 or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(ssPhotoShareThumbnailDP, capacity,
            currentServerTime, 0 < parentLRUCount, true)
    else
        DiskFileManager.Instance:InitializeDirectory(ssPhotoShareThumbnailDP, currentServerTime,
            0 < parentLRUCount)
    end
    local ssPhotoRolesDP = IOPathConfig.Paths.Extension.ScenicSpotPhotoRoles
    local LRUCount13 = IOPathConfig.Datas.Extension.ScenicSpotPhotoRoles.LRUCount
    capacity = LRUCount13 or 0
    local LRUCount14 = IOPathConfig.Datas.Extension.ScenicSpotPhoto.LRUCount
    parentLRUCount = LRUCount14 or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(ssPhotoRolesDP, capacity, currentServerTime,
            0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(ssPhotoRolesDP, currentServerTime,
            0 < parentLRUCount)
    end
    local ssPhotoRolesOriginDP = IOPathConfig.Paths.Extension.ScenicSpotPhotoRolesOrigin
    local LRUCount15 = IOPathConfig.Datas.Extension.ScenicSpotPhotoRolesOrigin.LRUCount
    capacity = LRUCount15 or 0
    local LRUCount16 = IOPathConfig.Datas.Extension.ScenicSpotPhotoRoles.LRUCount
    parentLRUCount = LRUCount16 or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(ssPhotoRolesOriginDP, capacity,
            currentServerTime, 0 < parentLRUCount, true)
    else
        DiskFileManager.Instance:InitializeDirectory(ssPhotoRolesOriginDP, currentServerTime,
            0 < parentLRUCount)
    end
    local ssPhotoRolesThumbnailDP = IOPathConfig.Paths.Extension.ScenicSpotPhotoRolesThumbnail
    local LRUCount17 = IOPathConfig.Datas.Extension.ScenicSpotPhotoRolesThumbnail.LRUCount
    capacity = LRUCount17 or 0
    local LRUCount18 = IOPathConfig.Datas.Extension.ScenicSpotPhotoRoles.LRUCount
    parentLRUCount = LRUCount18 or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(ssPhotoRolesThumbnailDP, capacity,
            currentServerTime, 0 < parentLRUCount, true)
    else
        DiskFileManager.Instance:InitializeDirectory(ssPhotoRolesThumbnailDP, currentServerTime,
            0 < parentLRUCount)
    end
end

function DiskFileHandler:EnterUnionWallPhoto()
    local uwpPath = IOPathConfig.Paths.USER.UnionWallPhoto
    local capacity = IOPathConfig.Datas.USER.UnionWallPhoto.LRU_Count or 0
    local currentServerTime = ServerTime.CurServerTime() or -1
    local parentLRUCount = IOPathConfig.Datas.USER.Role.LRU_Count or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(uwpPath, capacity, currentServerTime / 1000,
            0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(uwpPath, currentServerTime / 1000,
            0 < parentLRUCount)
    end
    local uwpOriginPath = IOPathConfig.Paths.USER.UnionWallPhotoOrigin
    capacity = IOPathConfig.Datas.USER.UnionWallPhotoOrigin.LRU_Count or 0
    parentLRUCount = IOPathConfig.Datas.USER.UnionWallPhoto.LRU_Count or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(uwpOriginPath, capacity,
            currentServerTime / 1000, 0 < parentLRUCount, true)
    else
        DiskFileManager.Instance:InitializeDirectory(uwpOriginPath, currentServerTime / 1000,
            0 < parentLRUCount)
    end
    local uwpThumbnailPath = IOPathConfig.Paths.USER.UnionWallPhotoThumbnail
    capacity = IOPathConfig.Datas.USER.UnionWallPhotoThumbnail.LRU_Count or 0
    parentLRUCount = IOPathConfig.Datas.USER.UnionWallPhoto.LRU_Count or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(uwpThumbnailPath, capacity,
            currentServerTime / 1000, 0 < parentLRUCount, true)
    else
        DiskFileManager.Instance:InitializeDirectory(uwpThumbnailPath, currentServerTime / 1000,
            0 < parentLRUCount)
    end
end

function DiskFileHandler:EnterPersonalPhoto()
    local ppPath = IOPathConfig.Paths.USER.PersonalPhoto
    local capacity = IOPathConfig.Datas.USER.PersonalPhoto.LRU_Count or 0
    local currentServerTime = ServerTime.CurServerTime() or -1
    local parentLRUCount = IOPathConfig.Datas.USER.Role.LRU_Count or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(ppPath, capacity, currentServerTime / 1000,
            0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(ppPath, currentServerTime / 1000,
            0 < parentLRUCount)
    end
    local ppOriginPath = IOPathConfig.Paths.USER.PersonalPhotoOrigin
    capacity = IOPathConfig.Datas.USER.PersonalPhotoOrigin.LRU_Count or 0
    parentLRUCount = IOPathConfig.Datas.USER.PersonalPhoto.LRU_Count or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(ppOriginPath, capacity,
            currentServerTime / 1000, 0 < parentLRUCount, true)
    else
        DiskFileManager.Instance:InitializeDirectory(ppOriginPath, currentServerTime / 1000,
            0 < parentLRUCount)
    end
    local ppThumbnailPath = IOPathConfig.Paths.USER.PersonalPhotoThumbnail
    capacity = IOPathConfig.Datas.USER.PersonalPhotoThumbnail.LRU_Count or 0
    parentLRUCount = IOPathConfig.Datas.USER.PersonalPhoto.LRU_Count or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(ppThumbnailPath, capacity,
            currentServerTime / 1000, 0 < parentLRUCount, true)
    else
        DiskFileManager.Instance:InitializeDirectory(ppThumbnailPath, currentServerTime / 1000,
            0 < parentLRUCount)
    end
end

function DiskFileHandler:EnterUnionLogo()
    local ulPath = IOPathConfig.Paths.USER.UnionLogo
    local capacity = IOPathConfig.Datas.USER.UnionLogo.LRU_Count or 0
    local currentServerTime = ServerTime.CurServerTime() or -1
    local parentLRUCount = IOPathConfig.Datas.USER.Role.LRU_Count or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(ulPath, capacity, currentServerTime / 1000,
            0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(ulPath, currentServerTime / 1000,
            0 < parentLRUCount)
    end
    local ulOriginPath = IOPathConfig.Paths.USER.UnionLogoOrigin
    local LRU_Count = IOPathConfig.Datas.USER.UnionLogoOrigin.LRU_Count
    capacity = LRU_Count or 0
    local LRU_Count2 = IOPathConfig.Datas.USER.UnionLogo.LRU_Count
    parentLRUCount = LRU_Count2 or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(ulOriginPath, capacity,
            currentServerTime / 1000, 0 < parentLRUCount, true)
    else
        DiskFileManager.Instance:InitializeDirectory(ulOriginPath, currentServerTime / 1000,
            0 < parentLRUCount)
    end
    local ulThumbnailPath = IOPathConfig.Paths.USER.UnionLogoThumbnail
    local LRU_Count3 = IOPathConfig.Datas.USER.UnionLogoThumbnail.LRU_Count
    capacity = LRU_Count3 or 0
    local LRU_Count4 = IOPathConfig.Datas.USER.UnionLogo.LRU_Count
    parentLRUCount = LRU_Count4 or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(ulThumbnailPath, capacity,
            currentServerTime / 1000, 0 < parentLRUCount, true)
    else
        DiskFileManager.Instance:InitializeDirectory(ulThumbnailPath, currentServerTime / 1000,
            0 < parentLRUCount)
    end
end

function DiskFileHandler:EnterMarryPhoto()
    local mpPath = IOPathConfig.Paths.USER.MarryPhoto
    local capacity = IOPathConfig.Datas.USER.MarryPhoto.LRU_Count or 0
    local currentServerTime = ServerTime.CurServerTime() or -1
    local parentLRUCount = IOPathConfig.Datas.USER.Role.LRU_Count or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(mpPath, capacity, currentServerTime / 1000,
            0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(mpPath, currentServerTime / 1000,
            0 < parentLRUCount)
    end
    local mpOriginPath = IOPathConfig.Paths.USER.MarryPhotoOrigin
    local LRU_Count = IOPathConfig.Datas.USER.MarryPhotoOrigin.LRU_Count
    capacity = LRU_Count or 0
    local LRU_Count2 = IOPathConfig.Datas.USER.MarryPhoto.LRU_Count
    parentLRUCount = LRU_Count2 or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(mpOriginPath, capacity,
            currentServerTime / 1000, 0 < parentLRUCount, true)
    else
        DiskFileManager.Instance:InitializeDirectory(mpOriginPath, currentServerTime / 1000,
            0 < parentLRUCount)
    end
end

function DiskFileHandler:EnterPrivateChat()
    local pcPath = IOPathConfig.Paths.USER.PrivateChat
    local capacity = IOPathConfig.Datas.USER.PrivateChat.LRU_Count or 0
    local currentServerTime = ServerTime.CurServerTime() or -1
    local parentLRUCount = IOPathConfig.Datas.USER.Server.LRU_Count or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(pcPath, capacity, currentServerTime,
            0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(pcPath, currentServerTime, 0 < parentLRUCount)
    end
end

function DiskFileHandler:EnterChat()
    local chatPath = IOPathConfig.Paths.USER.Chat
    local capacity = IOPathConfig.Datas.USER.Chat.LRU_Count or 0
    local currentServerTime = ServerTime.CurServerTime() or -1
    local parentLRUCount = IOPathConfig.Datas.USER.Server.LRU_Count or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(chatPath, capacity, currentServerTime,
            0 < parentLRUCount, false)
    else
        DiskFileManager.Instance:InitializeDirectory(chatPath, currentServerTime, 0 < parentLRUCount)
    end
    local chatSpeechPath = IOPathConfig.Paths.USER.ChatSpeech
    local capacity2 = IOPathConfig.Datas.USER.ChatSpeech.LRU_Count or 0
    local currentServerTime2 = ServerTime.CurServerTime() or -1
    local parentLRUCount2 = IOPathConfig.Datas.USER.Chat.LRU_Count or 0
    if 0 < capacity2 then
        DiskFileManager.Instance:InitializeLRUDirectory(chatSpeechPath, capacity2,
            currentServerTime2, 0 < parentLRUCount2, true)
    else
        DiskFileManager.Instance:InitializeDirectory(chatSpeechPath, currentServerTime2,
            0 < parentLRUCount2)
    end
end

function DiskFileHandler:EnterPublicPicRoot()
    local publicPicRootPath = IOPathConfig.Paths.PublicPicRoot
    local capacity = IOPathConfig.Datas.PUBLICPIC.Root.LRU_Count or 0
    local currentServerTime = ServerTime.CurServerTime() or -1
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(publicPicRootPath, capacity,
            currentServerTime / 1000, false, false)
    else
        DiskFileManager.Instance:InitializeDirectory(publicPicRootPath, currentServerTime / 1000,
            false)
    end
end

function DiskFileHandler:EnterActivityPicture()
    local apPath = IOPathConfig.Paths.PUBLICPIC.ActivityPicture
    local capacity = IOPathConfig.Datas.PUBLICPIC.ActivityPicture.LRU_Count or 0
    local currentServerTime = ServerTime.CurServerTime() or -1
    local parentLRUCount = IOPathConfig.Datas.PUBLICPIC.Root.LRU_Count or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(apPath, capacity, currentServerTime / 1000,
            0 < parentLRUCount, true)
    else
        DiskFileManager.Instance:InitializeDirectory(apPath, currentServerTime / 1000,
            0 < parentLRUCount)
    end
end

function DiskFileHandler:EnterLotteryPicture()
    local apPath = IOPathConfig.Paths.PUBLICPIC.LotteryPicture
    local capacity = IOPathConfig.Datas.PUBLICPIC.LotteryPicture.LRU_Count or 0
    local currentServerTime = ServerTime.CurServerTime() or -1
    local parentLRUCount = IOPathConfig.Datas.PUBLICPIC.Root.LRU_Count or 0
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(apPath, capacity, currentServerTime / 1000,
            0 < parentLRUCount, true)
    else
        DiskFileManager.Instance:InitializeDirectory(apPath, currentServerTime / 1000,
            0 < parentLRUCount)
    end
end

function DiskFileHandler:EnterDirectory(path, pCapacity, parent_lru_count)
    local capacity = pCapacity or 0
    local parentLRUCount = parent_lru_count or 0
    local currentServerTime = ServerTime.CurServerTime()
    currentServerTime = currentServerTime == nil and -1 or currentServerTime / 1000
    if 0 < capacity then
        DiskFileManager.Instance:InitializeLRUDirectory(path, capacity, currentServerTime,
            0 < parentLRUCount, true)
    else
        DiskFileManager.Instance:InitializeDirectory(path, currentServerTime, 0 < parentLRUCount)
    end
end

function DiskFileHandler.GetCurrentServerTime()
    local currentServerTime = ServerTime.CurServerTime()
    currentServerTime = currentServerTime == nil and -1 or currentServerTime / 1000
    return currentServerTime
end
