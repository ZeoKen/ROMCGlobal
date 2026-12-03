-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/SoundItemChoosePopUp.txt

autoImport("SoundItemCell")
autoImport("HappyShopBuyItemCell")
SoundItemChoosePopUp = class("SoundItemChoosePopUp", BaseView)
SoundItemChoosePopUp.ViewType = UIViewType.PopUpLayer
local soundItemId = "SoundItem"

function SoundItemChoosePopUp:Init()
    self:InitData()
    self:InitUI()
    self:AddListenEvts()
end

function SoundItemChoosePopUp:InitData()
    self.npc = self.viewdata.viewdata.npc
    if not self.npc then
        self.furniture = self.viewdata.viewdata.furniture
    end
end

function SoundItemChoosePopUp:InitUI()
    self.soundItemCtl = UIGridListCtrl.new(self:FindComponent("SoundListGrid", UIGrid),
        SoundItemCell, "SoundItemCell")
    self.soundItemCtl:AddEventListener(SoundItemCellEvent.Play, self.OnClickPlay, self)
    self.soundItemCtl:AddEventListener(SoundItemCellEvent.Buy, self.OnClickPlay, self)
    self:UpdateSoundItems()
end

function SoundItemChoosePopUp:AddListenEvts()
    self:AddListenEvt(ItemEvent.ItemUpdate, self.UpdateSoundItems)
    self:AddListenEvt(HomeEvent.ExitHome, self.CloseSelf)
end

local function comparer(a, b)
    local hasA = a.id ~= soundItemId
    local hasB = b.id ~= soundItemId
    if hasA ~= hasB then
        return hasA
    end
    return a.staticData.id < b.staticData.id
end

function SoundItemChoosePopUp:UpdateSoundItems()
    local list = ReusableTable.CreateArray()
    local bagIns = BagProxy.Instance
    for _, mdata in pairs(Table_MusicBox) do
        local item = bagIns:GetItemByStaticID(mdata.id)
        if not item and mdata.SaleChannel ~= 0 then
            item = ItemData.new(soundItemId, mdata.id)
        end
        table.insert(list, item)
    end
    table.sort(list, comparer)
    self.soundItemCtl:ResetDatas(list)
    ReusableTable.DestroyAndClearArray(list)
end

function SoundItemChoosePopUp:OnClickPlay(cellctl)
    local data = cellctl and cellctl.data
    if not data then
        return
    end
    if self:GetRemainingMusicCountOfList() <= 0 then
        MsgManager.ShowMsgByID(42086)
        return
    end
    local value = self
    local DoPlay = value.DoPlay
    local id = data.staticData.id
    DoPlay(value, id, 1, self.npc and self.npc.data.id, self.furniture and self.furniture.data.id,
        data.num == 0)
end

function SoundItemChoosePopUp:DoPlay(musicId, count, npcId, furnitureId, checkRob)
    if not musicId or not Table_Item[musicId] then
        return
    end
    if not count then
        count = 1
    end
    local remainingCount = self:GetRemainingMusicCountOfList()
    if remainingCount < count then
        MsgManager.ShowMsgByID(42086)
        return
    end
    local MusicCost = GameConfig.Music.cost and GameConfig.Music.cost[2] or 10000
    if checkRob and MyselfProxy.Instance:GetROB() < MusicCost * count then
        MsgManager.ShowMsgByID(40803)
        return
    end
    for i = 1, count do
        if npcId then
            ServiceNUserProxy.Instance:CallDemandMusic(npcId, musicId)
        elseif furnitureId then
            ServiceHomeCmdProxy.Instance:CallFurnitureOperHomeCmd(HomeCmd_pb.EFURNITUREOPER_RADIO_DEMAND,
                furnitureId, musicId)
        end
    end
    AudioUtil.Play2DRandomSound(AudioMap.Maps.PlayMusic)
end

function SoundItemChoosePopUp:GetRemainingMusicCountOfList()
    local list = nil
    if self.npc then
        list = ServiceNUserProxy.Instance.musicList
    elseif self.furniture then
        list = HomeProxy.Instance:GetCurSoundList()
    end
    local max_music_count = GameConfig.Music.max_music_count
    return max_music_count - (list and #list or 0)
end
