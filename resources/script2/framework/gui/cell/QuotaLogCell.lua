-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/QuotaLogCell.txt

local BaseCell = autoImport("BaseCell")
QuotaLogCell = class("QuotaLogCell", BaseCell)

function QuotaLogCell:Init()
    self.date = self:FindComponent("Date", UILabel)
    self.desc = self:FindComponent("Desc", UILabel)
    self.count = self:FindComponent("Count", UILabel)
    self.lockTip = self:FindGO("LockTip"):GetComponent(UILabel)
end

function QuotaLogCell:SetData(data)
    self.data = data
    if data then
        self:Show(self.gameObject)
        self.date.text = ClientTimeUtil.FormatTimeTick(data.time, "yyyy-MM-dd")
        self.desc.text = data.logTitle
        self.count.text = StringUtil.NumThousandFormat(data.value)
        self:UpdateLockTip()
    else
        self:Hide(self.gameObject)
    end
end

function QuotaLogCell:UpdateLockTip()
    if self.data.quotaType ~= QuotaCardProxy.Type.ChargeLock then
        self.lockTip.text = ""
        return
    end
    local delayTime = GameConfig.System.charge_delay
    if delayTime == nil then
        self.lockTip.text = ""
        return
    end
    local leftTime = ServerTime.CurServerTime() / 1000 - self.data.time
    if leftTime <= delayTime then
        self.lockTip.text = string.format(ZhString.QuotaCard_ChargeLockTip,
            math.ceil((delayTime - leftTime) / 3600))
        return
    end
    self.lockTip.text = ""
end
