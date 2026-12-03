-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/ViewWidget/Controller/QueuePusherCtrl.txt

QueuePusherCtrl = class("QueuePusherCtrl")
QueuePusherCtrl.Dir = { Horizontal = 1, Vertical = 2 }

function QueuePusherCtrl:ctor(container, classRef)
    self.container = container
    self.classRef = classRef
    self.timeTick = nil
    self.hideDelay = 0.5
    self.hideDelayGrow = 0.1
    self.startPos = { 0, 0 }
    self.endPos = { 0, 0 }
    self.speed = 10
    self.gap = 0
    self.maxNum = -1
    self.isPushing = false
    self.datas = {}
    self:SetDir(QueuePusherCtrl.Dir.Horizontal)
    self:Reset()
end

function QueuePusherCtrl:SetDir(dir)
    self.dir = dir
    if self.dir == QueuePusherCtrl.Dir.Vertical then
        self.CheckCanShow = self.CheckVCanShow
        self.ResetPushTargetPos = self.VResetPushTargetPos
        self.FixStick = self.VFixStick
    end
end

function QueuePusherCtrl:SetCellPos(cell, x, y)
    if cell.gameObject ~= nil then
        local pos = cell.gameObject.transform.localPosition
        pos.x = x
        pos.y = y
        cell.gameObject.transform.localPosition = pos
    end
end

function QueuePusherCtrl:SetStartPos(x, y)
    self.startPos[1] = x
    self.startPos[2] = y
    for i = 1, #self.waiting do
        self:SetCellPos(self.waiting[i], x, y)
    end
end

function QueuePusherCtrl:SetEndPos(x, y)
    self.endPos[1] = x
    self.endPos[2] = y
end

function QueuePusherCtrl:Reset()
    self.waiting = {}
    self.pushing = {}
end

function QueuePusherCtrl:AddData(data)
    if data and data.params and type(data.params) == "table" and type(data.params[1]) == "string" then
        local suffix = OverseasConfig.OriginTeamName
        data.params[1] = data.params[1]:gsub(suffix,
            OverSea.LangManager.Instance():GetLangByKey(suffix))
    end
    self.datas[#self.datas + 1] = data
    self:FillWaitingByData()
end

function QueuePusherCtrl:FillWaitingByData()
    if not (0 < #self.datas) or #self.waiting ~= 0 then
        return
    end
    do
        local data = table.remove(self.datas, 1)
        local classRef = data.classRef or self.classRef
        local cell = classRef.new(self.container, data.cellType)
        cell:SetData(data)
        self:AddCell(cell)
    end
end

function QueuePusherCtrl:AddCell(cell)
    local last = self:GetLast()
    if last ~= nil then
        cell.previous = last
        last.next = cell
    end
    self.waiting[#self.waiting + 1] = cell
    self:SetCellPos(cell, self.startPos[1], self.startPos[2])
    self:CheckWaitingShow(#self.waiting)
end

function QueuePusherCtrl:GetLast()
    local last = self.waiting[#self.waiting]
    if last == nil then
        last = self.pushing[#self.pushing]
    end
    return last
end

function QueuePusherCtrl:PushForward()
    self:ResetPushTargetPos(self.waiting[1])
end

function QueuePusherCtrl:CheckVCanShow(cell)
    local previous = cell.previous
    if previous == nil then
        return true
    end
    if self.startPos[2] < self.endPos[2] then
        return (previous:GetY() - cell:GetY() >= (previous:GetH() + cell:GetH()) / 2 + self.gap)
            == true
    else
        return (cell:GetY() - previous:GetY() >= (previous:GetH() + cell:GetH()) / 2 + self.gap)
            == true
    end
end

function QueuePusherCtrl:CheckWaitingShow(checkIndex)
    if not checkIndex then
        checkIndex = 1
    end
    local cell = self.waiting[checkIndex]
    if cell == nil then
        return
    end
    if cell:Parsed() == false and checkIndex == 1 then
        cell:NextToPush()
    end
    if self:CheckCanShow(cell) then
        self:StartPush()
    elseif not cell.isPushed then
        cell:Hide()
        self:PushForward()
        self:StartTimerCheck()
    end
end

function QueuePusherCtrl:VFixStick(cell)
    local factor = -1
    if self.startPos[2] > self.endPos[2] then
        factor = 1
    end
    self:SetCellPos(cell, self.startPos[1],
        cell.previous:GetY() + (self.gap + (cell:GetH() + cell.previous:GetH()) / 2) * factor)
end

function QueuePusherCtrl:StartPush()
    local cell = table.remove(self.waiting, 1)
    if cell ~= nil then
        self.pushing[#self.pushing + 1] = cell
        if cell.previous ~= nil then
            self:FixStick(cell)
        end
        cell:Show()
        if 0 < self.maxNum and #self.pushing > self.maxNum then
            self:DestroyCell(self.pushing[1])
        end
        self:PushForward()
    end
    if #self.waiting == 0 then
        self:FillWaitingByData()
    end
end

function QueuePusherCtrl:VResetPushTargetPos(firstWaitCell)
    local pushCell = nil
    local endY = self.endPos[2]
    local time = 0
    local ltd = nil
    local factor = 1
    if self.startPos[2] > self.endPos[2] then
        factor = -1
    end
    if firstWaitCell ~= nil then
        firstWaitCell.isPushed = true
        if self.pushing[#self.pushing] == nil then
            endY = endY + (self.gap + firstWaitCell:GetH()) * factor
        else
            endY = endY + (self.gap + (firstWaitCell:GetH() + self.pushing[#self.pushing]:GetH())
                / 2) * factor
        end
    end
    local datalen = self.datas and #self.datas or 0
    local speedFactor = datalen / 10 + 1
    if 4 < speedFactor then
        speedFactor = 4
    end
    for i = #self.pushing, 1, -1 do
        local cell = self.pushing[i]
        if pushCell ~= nil then
            endY = endY + cell:GetH() / 2 * factor
        end
        time = math.abs(endY - cell:GetY()) / (self.speed * speedFactor)
        LeanTween.cancel(cell.gameObject)
        LeanTween.moveLocalY(cell.gameObject, endY, time)
        if 0 < self.hideDelay then
            local delay = LeanTween.delayedCall(cell.gameObject,
                time + self.hideDelay + i * self.hideDelayGrow,
                function()
                    self:DestroyCell(cell)
                end)
        end
        endY = endY + (self.gap + cell:GetH() / 2) * factor
        pushCell = cell
    end
end

function QueuePusherCtrl:DestroyCell(cell)
    if cell == nil then
        return
    end
    LeanTween.cancel(cell.gameObject)
    if cell.Destroy ~= nil then
        cell:Destroy()
    end
    if cell.next ~= nil then
        cell.next.previous = nil
    end
    TableUtil.Remove(self.pushing, cell)
end

function QueuePusherCtrl:CheckPush()
    local cell = self.waiting[1]
    if cell ~= nil then
        self:CheckWaitingShow()
    end
end

function QueuePusherCtrl:StartTimerCheck()
    if self.timeTick == nil then
        self.timeTick = TimeTickManager.Me():CreateTick(0, 16,
            function()
                self:CheckPush()
            end,
            self)
    end
end
