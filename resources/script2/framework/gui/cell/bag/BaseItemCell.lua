-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/BaseItemCell.txt

autoImport("ItemCell")
BaseItemCell = class("BaseItemCell", ItemCell)

function BaseItemCell:Init()
    BaseItemCell.super.Init(self)
    self.cdCtrl = FunctionCDCommand.Me():GetCDProxy(BagCDRefresher)
    self:AddCellClickEvent()
end

function BaseItemCell:SetData(data)
    BaseItemCell.super.SetData(self, data)
    if self.bebreakedbg then
        self.bebreakedbg:SetActive(false)
    end
    if not self.cdCtrl then
        return
    end
    if 0 < self:GetCD() then
        self.cdCtrl:Add(self)
    else
        self.cdCtrl:Remove(self)
    end
end

function BaseItemCell:GetCD()
    local data = self.data
    if not data then
        return 0
    end
    local equipInfo = data.equipInfo
    if equipInfo and equipInfo.breakendtime and 0 < equipInfo.breakendtime then
        return math.max(0, ServerTime.ServerDeltaSecondTime(equipInfo.breakendtime * 1000))
    end
    if data.cdTime then
        return data.cdTime
    else
        return 0
    end
end

function BaseItemCell:GetMaxCD()
    local data = self.data
    if not data then
        return 0
    end
    local equipInfo = data.equipInfo
    if equipInfo and equipInfo.breakduration then
        return equipInfo.breakduration
    end
    if 0 < data:GetCdConfigTime() then
        return data:GetCdConfigTime()
    else
        return 0
    end
end

function BaseItemCell:RefreshCD(f)
    local data = self.data
    if data then
        local equipInfo = data.equipInfo
        if not equipInfo or not equipInfo.breakendtime or not (0 < equipInfo.breakendtime) then
            if not Slua.IsNull(self.bebreakedbg) then
                self.bebreakedbg:SetActive(false)
            end
            self.coldDown.fillAmount = f
            if not data.cdTime or not (data.cdTime <= 0) then
                return
            else
                return true
            end
        end
        self.coldDown.fillAmount = f
        local lefttime = ServerTime.ServerDeltaSecondTime(equipInfo.breakendtime * 1000)
        if not Slua.IsNull(self.bebreakedbg) then
            self.bebreakedbg:SetActive(0 < lefttime)
        end
        return lefttime <= 0
    end
    if not Slua.IsNull(self.bebreakedbg) then
        self.bebreakedbg:SetActive(true)
    end
    return true
end

function BaseItemCell:ClearCD()
    self.coldDown.fillAmount = 0
end

function BaseItemCell:IsEmpty()
    local ok
    if self.data then
        ok = not self.data.staticData
    else
        ok = true
    end
    return ok
end
