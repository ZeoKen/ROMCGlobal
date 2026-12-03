-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/Home/HomePhonographManager.txt

HomePhonographManager = class("HomePhonographManager")
local musicFadeDuration = 0.2
local phonographStaticType = 916

function HomePhonographManager:ctor()
    self.musicStaticDatas = Table_MusicBox
    self.phonographIds = {}
    EventManager.Me():AddEventListener(HomeEvent.AddFurniture, self.OnAddFurniture, self)
    EventManager.Me():AddEventListener(HomeEvent.RemoveFurniture, self.OnRemoveFurniture, self)
end

function HomePhonographManager:OnAddFurniture(note)
    self:TryAddPhonograph(note.data)
end

function HomePhonographManager:OnRemoveFurniture(note)
    self:TryRemovePhonograph(note.data and note.data[1])
end

function HomePhonographManager:Launch()

end

function HomePhonographManager:Shutdown()
    self:StopPhonographMusic()
    TableUtility.ArrayClear(self.phonographIds)
end

function HomePhonographManager:ExitEditMode()
    if self.nowPlayingMusicStartTime then
        self:PlayPhonographsAction(2001)
    end
end

function HomePhonographManager:Update(deltaTime)
    if not (0 < #self.phonographIds) then
        return
    end
    if not self.musicUpdateTime then
        self.musicUpdateTime = 0
    end
    self.musicUpdateTime = self.musicUpdateTime + deltaTime
    if 1 < self.musicUpdateTime then
        self:_PhonographUpdate()
        self.musicUpdateTime = 0
    end
end

function HomePhonographManager:TryAddPhonograph(nFurniture)
    if not self:CheckIsPhonograph(nFurniture) then
        return
    end
    TableUtility.ArrayPushBack(self.phonographIds, nFurniture.id)
    if not self.phonographQueryTick then
        self.phonographQueryTick = TimeTickManager.Me():CreateTick(60000, 60000,
            self._PhonographQueryTickUpdate, self, 1)
    end
end

function HomePhonographManager:TryRemovePhonograph(nFurnitureId)
    if not nFurnitureId then
        return
    end
    local removed = 0 < TableUtility.ArrayRemove(self.phonographIds, nFurnitureId)
    if removed and #self.phonographIds < 1 then
        self:StopPhonographMusic()
    end
end

function HomePhonographManager:StopPhonographMusic()
    FunctionBGMCmd.Me():StopJukeBox(musicFadeDuration, 0)
    self.musicUpdateTime = nil
    self.nowPlayingMusicStartTime = nil
    self:PlayPhonographsAction()
    TimeTickManager.Me():ClearTick(self, 1)
    self.phonographQueryTick = nil
end

function HomePhonographManager:PauseMusic()
    FunctionBGMCmd.Me():StopJukeBox(musicFadeDuration, 0)
    self.musicUpdateTime = nil
    self.nowPlayingMusicStartTime = nil
    self:PlayPhonographsAction()
end

function HomePhonographManager:_PhonographUpdate()
    if #self.phonographIds < 1 then
        return
    end
    local soundList = HomeProxy.Instance:GetCurSoundList()
    if not soundList or not next(soundList) then
        if self.nowPlayingMusicStartTime then
            self:StopPhonographMusic()
        end
        return
    end
    local soundData, soundData1, staticData, pastTime = nil
    local nowTime = ServerTime.CurServerTime() / 1000
    for i = 1, #soundList do
        soundData = soundList[i]
        soundData1 = soundList[i + 1]
        staticData = self.musicStaticDatas[soundData.musicid]
        if not (not staticData or not (soundData.starttime <= nowTime)) then
            if (not soundData1 or nowTime < soundData1.starttime)
                and self.nowPlayingMusicStartTime ~= soundData.starttime then
                pastTime = math.max(0, math.floor(nowTime - soundData.starttime))
                if pastTime < staticData.MusicTim then
                    self:_PlayMusic(soundData.musicid, soundData.starttime, pastTime)
                    break
                else
                    break
                end
            end
        end
    end
    HomeProxy.Instance:RemoveOutOfDateSounds(nowTime)
end

function HomePhonographManager:_PlayMusic(musicId, startTime, pastTime)
    helplog("Play Furniture Music", musicId, startTime, pastTime)
    local path = self.musicStaticDatas[musicId] and self.musicStaticDatas[musicId].MusicAd
    if path then
        FunctionBGMCmd.Me():PlayJukeBox(path, pastTime, nil, nil, musicFadeDuration,
            musicFadeDuration, musicFadeDuration, 0)
        self.nowPlayingMusicStartTime = startTime
        self:PlayPhonographsAction(2001)
        HomeProxy.Instance:PassSoundListUpdateEvent()
        return
    end
    LogUtility.ErrorFormat("Cannot play music with musicId = {0}", musicId)
end

function HomePhonographManager:_PhonographQueryTickUpdate(interval)
    local phonographs = self:GetPhonographs()
    if #phonographs <= 0 then
        return
    end
    if phonographs[1].data then
        ServiceHomeCmdProxy.Instance:CallFurnitureOperHomeCmd(HomeCmd_pb.EFURNITUREOPER_RADIO_QUERY,
            phonographs[1].data.id)
        return
    else
        return
    end
end

function HomePhonographManager:PlayPhonographsAction(stateId)
    if not stateId then
        stateId = 1001
    end
    local actionName = "state" .. tostring(stateId)
    local phonographs = self:GetPhonographs()
    for _, phonograph in pairs(phonographs) do
        phonograph:PlayAction(actionName)
    end
end

function HomePhonographManager:CheckIsPhonograph(nFurniture)
    if not nFurniture or not nFurniture.data then
        return false
    end
    return nFurniture.data:GetItemType() == phonographStaticType
end

function HomePhonographManager:GetPhonographs()
    return HomeManager.Me():GetFurnituresByStaticType(phonographStaticType)
end
