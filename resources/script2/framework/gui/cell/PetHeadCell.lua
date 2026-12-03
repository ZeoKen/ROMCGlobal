-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PetHeadCell.txt

autoImport("PlayerFaceCell")
PetHeadCell = class("PetHeadCell", PlayerFaceCell)

function PetHeadCell:Init()
    PetHeadCell.super.Init(self)
    self.headData = HeadImageData.new()
    self.restTip = self:FindGO("RestTip")
    self.restTime = self:FindComponent("RestTime", UILabel)
    self:SetData(nil)
end

function PetHeadCell:RefreshSelf(data)
    local data2 = data or self.data
    if data2 == nil then
        self.gameObject:SetActive(false)
        return
    end
    self.gameObject:SetActive(true)
    self.headData:TransByPetInfoData(data2)
    PetHeadCell.super.RefreshSelf(self, self.headData)
    self.level.text = self.headData.level
    self:UpdateRestTip(data2.relivetime)
    self:UpdateHp()
end

function PetHeadCell:UpdateRestTip(resttime)
    if type(self.data) ~= "table" then
        self.restTip:SetActive(false)
        self:RemoveRestTimeTick()
        return
    end
    if not resttime then
        resttime = 0
    end
    local curtime = ServerTime.CurServerTime() / 1000
    local restSec = resttime - curtime
    if 0 < restSec then
        self.restTip:SetActive(true)
        if not self.restTimeTick then
            self.restTimeTick = TimeTickManager.Me():CreateTick(0, 1000, self.UpdateRestTime, self)
        end
        self:SetIconActive(false)
        self.name.gameObject:SetActive(false)
    else
        self.restTip:SetActive(false)
        self:RemoveRestTimeTick()
    end
end

function PetHeadCell:UpdateRestTime()
    if type(self.data) ~= "table" then
        self.restTip:SetActive(false)
        self:RemoveRestTimeTick()
        return
    end
    local resttime = self.data and self.data.relivetime or 0
    local restSec = resttime - ServerTime.CurServerTime() / 1000
    if 0 < restSec then
        if 60 <= restSec then
            local min, sec = ClientTimeUtil.GetFormatSecTimeStr(restSec)
            self.restTime.text = string.format(ZhString.TMInfoCell_RestTip, min, sec)
        else
            self.restTime.text = string.format(ZhString.TMInfoCell_RestTipSecond, math.ceil(restSec))
        end
    else
        self:RemoveRestTimeTick()
    end
end

function PetHeadCell:RemoveRestTimeTick()
    if self.restTimeTick then
        TimeTickManager.Me():ClearTick(self, 1)
        self.restTimeTick = nil
        self.restTime.text = ""
    end
    if not self.headData or self.headData.offline == true then
        self:SetIconActive(false, false)
    else
        self:SetIconActive(true, true)
    end
    self.name.gameObject:SetActive(true)
end

function PetHeadCell:UpdateHp()
    if self.data == nil then
        return
    end
    local npet = NScenePetProxy.Instance:Find(self.data.guid)
    if not npet then
        PetHeadCell.super.UpdateHp(self, self.data.hp)
        return
    end
    do
        local props = npet.data.props
        if props then
            local hp = ((props:GetPropByName("Hp"))):GetValue()
            local maxhp = ((props:GetPropByName("MaxHp"))):GetValue()
            self.data.hp = hp / maxhp
        end
        PetHeadCell.super.UpdateHp(self, self.data.hp)
    end
end
