-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/SceneCarrierProxy.txt

autoImport("LCarrier")
autoImport("SceneObjectProxy")
SceneCarrierProxy = class("SceneCarrierProxy", SceneObjectProxy)
SceneCarrierProxy.Instance = nil
SceneCarrierProxy.NAME = "SceneCarrierProxy"

function SceneCarrierProxy:ctor(proxyName, data)
    self.proxyName = proxyName or SceneCarrierProxy.NAME
    self.waitMembers = {}
    self:Reset()
    self.addMode = SceneObjectProxy.AddMode.Normal
    if SceneCarrierProxy.Instance == nil then
        SceneCarrierProxy.Instance = self
    end
    EventManager.Me():AddEventListener(SceneCreatureEvent.CreatureRemove, self.CreatureRemoveHandler,
        self)
    EventManager.Me():AddEventListener(MyselfEvent.LeaveCarrier, self.MeLeaveCarrierHandler, self)
end

function SceneCarrierProxy:Reset()
    self.carrierMap = {}
    self.inCarriers = {}
    self.myCarrier = nil
end

function SceneCarrierProxy:GetMyCarrier()
    return self.myCarrier
end

function SceneCarrierProxy:GetMyWaitMembers()
    return self.myCarrier and self.waitMembers[self.myCarrier.masterID] or nil
end

function SceneCarrierProxy:RemoveOtherWaitMembers(masterid)
    for k, v in pairs(self.waitMembers) do
        if k ~= masterid then
            self.waitMembers[k] = nil
        end
    end
end

function SceneCarrierProxy:CarrierWaitMembers(masterid, members)
    local waits = {}
    self.waitMembers = self.waitMembers or {}
    self.waitMembers[masterid] = waits
    local member, data = nil
    local myselfID = Game.Myself.data.id
    for i = 1, #members do
        member = members[i]
        if member.id ~= myselfID then
            data = { id = member.id, name = member.name }
            waits[#waits + 1] = data
            if member.id == masterid then
                data.agree = true
            end
        end
    end
end

function SceneCarrierProxy:MemberAgree(data)
    local waits = self.waitMembers[data.masterid]
    local member = nil
    if not waits then
        return
    end
    for i = 1, #waits do
        member = waits[i]
        if member.id == data.memberid then
            member.agree = data.agree
            break
        end
    end
end

function SceneCarrierProxy:SetInCarrier(id, carrier)
    self.inCarriers[id] = carrier
end

function SceneCarrierProxy:CreatureIsInCarrier(id)
    return self.inCarriers[id] ~= nil
end

function SceneCarrierProxy:Find(guid)
    return self.carrierMap[guid]
end

function SceneCarrierProxy:CreatureRemoveHandler(evt)
    local id = evt.data
    local carrier = self:Find(id)
    if carrier and not carrier.isMine then
        self:RemoveCarrier(carrier)
    end
end

function SceneCarrierProxy:TryCreateCarrier(carrierID, masterID)
    local carrier = self:Find(masterID)
    if carrier then
        return carrier
    end
    do
        local alreadyInCarrier = self:CreatureIsInCarrier(masterID)
        if alreadyInCarrier then
            errorLog(string.format("场景中已经有masterid为%s的载具了，服务器九屏又通知添加了一次",
                masterID))
        else
            carrier = LCarrier.CreateAsTable()
            carrier:Reset(masterID, carrierID)
            self.carrierMap[masterID] = carrier
        end
    end
    return carrier
end

function SceneCarrierProxy:ChangeCarrier(masterid, carrierid)
    local carrier = self:Find(masterid)
    if carrier then
        carrier:ChangeCarrier(carrierid)
    end
end

function SceneCarrierProxy:CarrierChangeMaster(carrier, masterID, newMasterID)
    local carrier2 = carrier or self:Find(data.masterid)
    if not carrier2 then
        return
    end
    self.carrierMap[masterID] = nil
    self.carrierMap[newMasterID] = carrier2
    carrier2:Reset(newMasterID)
    carrier2:GetOn(newMasterID, LCarrier.MasterSeat)
    if newMasterID == Game.Myself.data.id then
        self.myCarrier = carrier2
    end
end

function SceneCarrierProxy:CarrierAddMember(carrier, memberID, index, needAnim)
    helplog("SceneCarrierProxy:CarrierAddMember 1", carrier, memberID, index, needAnim)
    if not carrier then
        return
    end
    do
        local myselfID = Game.Myself.data.id
        if memberID == myselfID then
            self.myCarrier = carrier
            GameFacade.Instance:sendNotification(InviteConfirmEvent.RemoveInviteByType,
                InviteType.Carrier)
            FunctionCheck.Me():SetSyncMove(FunctionCheck.CannotSyncMoveReason.OnCarrier, false)
            self:RemoveOtherWaitMembers(carrier.masterID)
            helplog("SceneCarrierProxy:CarrierAddMember 2", carrier.carrierID, index)
        end
        carrier:GetOn(memberID, index, needAnim)
    end
end

function SceneCarrierProxy:CreateMyCarrier(data)

end

function SceneCarrierProxy:SyncCarrierMove(data)
    local carrier = self:Find(data.masterid)
    if carrier then
        carrier:SetProgress(data.progress / 100)
    end
end

function SceneCarrierProxy:CarrierStart(data)
    local carrier = self:Find(data.masterid)
    if not carrier then
        return
    end
    carrier.line = data.line
    if carrier:StartMove() and carrier.isMine then
        GameFacade.Instance:sendNotification(CarrierEvent.MyCarrierStart)
    end
end

function SceneCarrierProxy:ReachCarrier(data)
    local carrier = self:Find(data.masterid)
    if carrier then
        self:RemoveCarrier(carrier, data.pos)
    end
end

function SceneCarrierProxy:LeaveCarrier(data)
    local carrier = self:Find(data.masterid)
    if not carrier then
        return
    end
    carrier:GetOff(data.charid, data.pos)
    if carrier.isMine then
        FunctionCheck.Me():SetSyncMove(FunctionCheck.CannotSyncMoveReason.OnCarrier, true)
        GameFacade.Instance:sendNotification(CarrierEvent.MyCarrierLeaveMember, data.charid)
    end
    if 0 < data.newmasterid then
        self:CarrierChangeMaster(carrier, data.masterid, data.newmasterid)
    elseif data.all then
        self:RemoveCarrier(carrier, data.pos)
    end
end

function SceneCarrierProxy:MeLeaveCarrierHandler(bus)
    self.myCarrier = nil
    self.waitMembers = {}
end

function SceneCarrierProxy:Add(data)
    local carrierInfo = data.carrier
    local id = data.guid or data.id
    if id == Game.Myself.data.id then
        if carrierInfo and carrierInfo.id == 0 and carrierInfo.masterid == 0 and self.myCarrier then
            self.myCarrier:GetOff(id, data.pos)
            self:RemoveCarrier(self.myCarrier, data.pos)
        end
    elseif carrierInfo and 0 < carrierInfo.masterid and 0 < carrierInfo.id then
        local carrier = self:TryCreateCarrier(carrierInfo.id, carrierInfo.masterid)
        carrier.line = carrierInfo.line
        if 0 < carrierInfo.progress then
            carrier:SetProgress(carrierInfo.progress / 100)
            if carrierInfo.masterid == id then
                carrier:StartMove()
            end
        end
        if carrierInfo.assemble and 0 < carrierInfo.assemble then
            carrier:ChangeCarrier(carrierInfo.assemble)
        end
        self:CarrierAddMember(carrier, id, carrierInfo.index)
    end
end

function SceneCarrierProxy:PureAddSome(datas)
    for i = 1, #datas do
        if datas[i] ~= nil then
            self:Add(datas[i])
        end
    end
end

function SceneCarrierProxy:RefreshAdd(datas)
    return nil
end

function SceneCarrierProxy:AddSome(datas)
    if self.addMode == SceneObjectProxy.AddMode.Normal then
        return self:PureAddSome(datas)
    end
    if self.addMode == SceneObjectProxy.AddMode.Refresh then
        return self:RefreshAdd(datas)
    else
        return
    end
end

function SceneCarrierProxy:InfoAdd(data)
    local carrier = self:TryCreateCarrier(data.carrierid, data.masterid)
    helplog("SceneCarrierProxy:InfoAdd", data.carrierid, data.masterid, carrier)
    if not carrier then
        return
    end
    do
        local needAnim = data.needanimation == 1
        self:CarrierAddMember(carrier, data.masterid, LCarrier.MasterSeat, needAnim)
        for i = 1, #data.members do
            self:CarrierAddMember(carrier, data.members[i].id, data.members[i].index, needAnim)
        end
    end
end

function SceneCarrierProxy:InfoPureAddSome(datas)
    for i = 1, #datas do
        if datas[i] ~= nil then
            self:InfoAdd(datas[i])
        end
    end
end

function SceneCarrierProxy:InfoRefreshAdd(datas)
    return nil
end

function SceneCarrierProxy:InfoAddSome(datas)
    if self.addMode == SceneObjectProxy.AddMode.Normal then
        return self:InfoPureAddSome(datas)
    end
    if self.addMode == SceneObjectProxy.AddMode.Refresh then
        return self:InfoRefreshAdd(datas)
    else
        return
    end
end

function SceneCarrierProxy:RemoveCarrier(carrier, pos)
    if not carrier then
        return
    end
    if carrier.isMine then
        FunctionCheck.Me():SetSyncMove(FunctionCheck.CannotSyncMoveReason.OnCarrier, true)
    end
    self.carrierMap[carrier.masterID] = nil
    carrier:DestroyCarrier(pos)
end

function SceneCarrierProxy:Remove(guid)
    local carrier = self:Find(guid)
end

function SceneCarrierProxy:RemoveSome(guids)
    if guids == nil or not (0 < #guids) then
        return
    end
    for i = 1, #guids do
        self:Remove(guids[i])
    end
end

function SceneCarrierProxy:Clear()
    self:ChangeAddMode(SceneObjectProxy.AddMode.Normal)
    for k, v in pairs(self.carrierMap) do
        if v == self.myCarrier then
            v:MyForceLeave()
        end
        v:DestroyCarrier()
    end
    self:Reset()
end
