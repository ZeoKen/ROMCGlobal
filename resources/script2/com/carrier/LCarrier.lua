-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Carrier/LCarrier.txt

LCarrier = reusableClass("LCarrier")
LCarrier.PoolSize = 10
LCarrier.Status = { Wait = 0, Moving = 1, Arrived = 2 }
LCarrier.MasterSeat = -1
LCarrier.SOLO_CARRIER_ID = 34

function LCarrier.GetHiddenRoot(carrierID)
    local go = LCarrier._hiddenRoot
    if go and not Slua.IsNull(go) then
        return go.transform
    end
    local x = 0
    local y = -7000
    local z = 0
    local bus = carrierID and BusManager.Instance and BusManager.Instance:GetBus(carrierID)
    if bus and not Slua.IsNull(bus) then
        local px, py, pz = LuaGameObject.GetPosition(bus.transform)
        x, y, z = px, py - 7000, pz
    end
    go = GameObject("RO_HiddenCarrierRoot")
    go.transform.position = LuaGeometry.GetTempVector3(x, y, z)
    go:SetActive(false)
    LCarrier._hiddenRoot = go
    return go.transform
end

function LCarrier.HideOtherRiders(carrierID)
    local proxy = SceneCarrierProxy.Instance
    if not proxy or not proxy.carrierMap then
        return
    end
    local myID = Game.Myself.data.id
    for _, carrier in pairs(proxy.carrierMap) do
        if carrier.carrierID == carrierID then
            for memberID, _ in pairs(carrier.member) do
                if memberID ~= myID then
                    local creature = SceneCreatureProxy.FindCreature(memberID)
                    if creature then
                        creature:SetParent(LCarrier.GetHiddenRoot(carrierID))
                        creature:SetVisible(false, LayerChangeReason.CarrierWaiting)
                    end
                end
            end
        end
    end
end

function LCarrier.SetSceneBusActive(carrierID, active)
    local bus = BusManager.Instance and BusManager.Instance:GetBus(carrierID)
    if bus and not Slua.IsNull(bus.gameObject) then
        bus.gameObject:SetActive(active)
    end
end

local tmpPos = LuaVector3.Zero()

function LCarrier:ctor()
    LCarrier.super.ctor(self)
    self.member = {}
    self.objRenderers = {}
end

function LCarrier:DoConstruct(asArray, serverData)
    self.myselfID = Game.Myself.data.id
    self.status = LCarrier.Status.Wait
    self.iAmMaster = false
    self.isMine = false
    self.masterID = 0
    self.carrierID = -1
    self.line = -1
    self.progress = 0
    self.destroyed = false
end

function LCarrier:DoDeconstruct(asArray)
    TableUtility.TableClear(self.objRenderers)
end

function LCarrier:SetIsMine(value)
    if self.isMine == value then
        return
    end
    self.isMine = value
    if not self.carrier then
        return
    end
    if value then
        if self:IsWaiting() then
            self:Visible(true)
        end

        function self.carrier.progressListener(info)
            ServiceCarrierCmdProxy.Instance:CallCarrierMoveUserCmd(info.position,
                info.progress * 100)
        end

        function self.carrier.arrivedListener(info)
            self:Arrive()
            ServiceCarrierCmdProxy.Instance:CallReachCarrierUserCmd(info.position)
        end
    else
        self.carrier.progressListener = nil
        self.carrier.arrivedListener = nil
    end
end

function LCarrier:Visible(value)
    if self.carrier then
        local tarLayer = value and Game.ELayer.Default or Game.ELayer.InVisible
        for i = 1, #self.objRenderers do
            if self.objRenderers[i] then
                self.objRenderers[i].layer = tarLayer
            end
        end
    end
    self.visiblity = value
    if self.carrierID == LCarrier.SOLO_CARRIER_ID then
        LCarrier.HideOtherRiders(self.carrierID)
        return
    end
    local passenger = nil
    for k, v in pairs(self.member) do
        passenger = SceneCreatureProxy.FindCreature(k)
        self:_VisiblePlayer(passenger, value)
    end
end

function LCarrier:_VisiblePlayer(player, value)
    if player then
        player:SetVisible(value, LayerChangeReason.CarrierWaiting)
        self:_VisiblePlayerUI(player, value)
    end
end

function LCarrier:_VisiblePlayerUI(player, value)
    if value then
        FunctionPlayerUI.Me():UnMaskAllUI(player, PUIVisibleReason.CarrierWait)
    else
        FunctionPlayerUI.Me():MaskAllUI(player, PUIVisibleReason.CarrierWait)
    end
end

function LCarrier:SetIAmMaster(value)
    if self.iAmMaster ~= value then
        self.iAmMaster = value
    end
end

function LCarrier:CreateBus(force)
    TableUtility.TableClear(self.objRenderers)
    if self.carrier ~= nil or not (0 < self.carrierID) then
        return
    end
    if self.carrierID == LCarrier.SOLO_CARRIER_ID and not force and self.masterID ~= self.myselfID then
        LCarrier.HideOtherRiders(self.carrierID)
        return
    end
    self.carrier = BusManager.Instance:CloneBus(self.carrierID)
    if self.carrierID == LCarrier.SOLO_CARRIER_ID then
        LCarrier.SetSceneBusActive(self.carrierID, false)
    end
    if not self.carrier or not self.carrier.gameObject then
        self:Visible(false)
        return
    end
    do
        local renderers = self.carrier.gameObject:GetComponentsInChildren(Renderer, true)
        if not renderers then
            self:Visible(false)
            return
        end
        for i = 1, #renderers do
            self.objRenderers[#self.objRenderers + 1] = renderers[i].gameObject
        end
        self:Visible(false)
    end
end

function LCarrier:DestroyCarrier(pos)
    self.destroyed = true
    local hadBus = self.carrier ~= nil
    TableUtility.TableClear(self.objRenderers)
    if self.carrier then
        local passenger = nil
        for k, v in pairs(self.member) do
            self:GetOff(k, pos)
        end
        if self.carrier
            and not Game.GameObjectUtil:ObjectIsNULL(self.carrier.gameObject)
            and not self.isMine then
            GameObject.Destroy(self.carrier.gameObject)
        end
        self.carrier = nil
    elseif self.carrierID == LCarrier.SOLO_CARRIER_ID then
        local passenger = nil
        for k, v in pairs(self.member) do
            self:GetOff(k, pos)
        end
    end
    if self.carrierID == LCarrier.SOLO_CARRIER_ID and hadBus then
        LCarrier.SetSceneBusActive(self.carrierID, true)
    end
    if not self.isMine then
        self:Destroy()
    end
end

function LCarrier:IsWaiting()
    return self.status == LCarrier.Status.Wait
end

function LCarrier:IsMoving()
    return self.status == LCarrier.Status.Moving
end

function LCarrier:Reset(masterID, carrierID)
    self.masterID = masterID
    self.carrierID = carrierID or self.carrierID
    self:CreateBus()
    self:SetIAmMaster(self.masterID == self.myselfID)
end

function LCarrier:StartMove()
    if not self.carrier then
        return false
    end
    if self.status == LCarrier.Status.Moving then
        return false
    end
    self.status = LCarrier.Status.Moving
    self:Visible(true)
    self.carrier:GO(self.line, self.progress)
    if self.progress ~= 0 then
        self.carrier:ActionEventPlayAction("walk")
    end
    return true
end

function LCarrier:Arrive()
    self.status = LCarrier.Status.Arrived
end

function LCarrier:GetOn(memberID, index, needAnim)
    local oldIndex = self.member[memberID]
    if memberID == self.myselfID
        and self.carrierID == LCarrier.SOLO_CARRIER_ID
        and self.carrier == nil then
        self:CreateBus(true)
    end
    if memberID == self.myselfID then
        self:SetIsMine(true)
    end
    self.member[memberID] = index
    SceneCarrierProxy.Instance:SetInCarrier(memberID, self)
    helplog("LCarrier:GetOn", memberID, index, self.carrier)
    if self.carrier then
        if oldIndex ~= nil or memberID ~= self.myselfID then
            local passenger = SceneCreatureProxy.FindCreature(memberID)
            self:_GetOn(passenger, index)
        else
            Game.Myself:SetOnCarrier(true)
            FunctionBus.Me():Launch(self.carrier, self.carrierID, index, needAnim)
        end
    end
    if self.carrierID == LCarrier.SOLO_CARRIER_ID then
        LCarrier.HideOtherRiders(self.carrierID)
    end
end

function LCarrier:MyForceLeave(pos)
    if pos then
        ProtolUtility.Better_S2C_Vector3(pos, tmpPos)
    else
        local num = 0
        local num2 = 0
        tmpPos[3] = 0
        tmpPos[2] = num2
        tmpPos[1] = num
    end
    SceneCarrierProxy.Instance:SetInCarrier(self.myselfID, nil)
    self.member[self.myselfID] = nil
    if not self.carrier then
        return
    end
    if self.myselfID ~= self.masterID and not self.destroyed then
        ((FunctionBus.Me())):SetBusNil()
    end
    FunctionBus.Me():Shutdown(tmpPos,
        function()
            Game.Myself:SetOnCarrier(false)
            self:SetIsMine(false)
            self:Visible(false)
            if self.destroyed then
                self:Destroy()
            end
        end,
        true)
end

function LCarrier:GetOff(memberID, pos)
    if pos then
        ProtolUtility.Better_S2C_Vector3(pos, tmpPos)
    else
        local num = 0
        local num2 = 0
        tmpPos[3] = 0
        tmpPos[2] = num2
        tmpPos[1] = num
    end
    self.member[memberID] = nil
    SceneCarrierProxy.Instance:SetInCarrier(memberID, nil)
    if self.carrierID == LCarrier.SOLO_CARRIER_ID then
        if memberID == self.myselfID then
            local me = SceneCreatureProxy.FindCreature(memberID)
            if me then
                me:SetOnCarrier(false)
                me:SetParent(nil)
                me:Client_PlaceXYZTo(tmpPos[1], tmpPos[2], tmpPos[3])
                me.assetRole:SetShadowEnable(true)
                self:_VisiblePlayer(me, true)
            end
            Game.Myself:SetOnCarrier(false)
            self:SetIsMine(false)
            self:Visible(false);
            ((FunctionBus.Me())):SetBusNil();
            ((FunctionBus.Me())):ClosePhotographUI();
            ((FunctionBus.Me())):Reset()
            Game.AreaTriggerManager:SetIgnore(false)
        else
            local passenger = SceneCreatureProxy.FindCreature(memberID)
            if passenger then
                self:_GetOff(passenger, tmpPos)
            end
        end
        LCarrier.HideOtherRiders(self.carrierID)
        return
    end
    if not self.carrier then
        return
    end
    if memberID == self.myselfID then
        if self.myselfID ~= self.masterID and not self.destroyed then
            ((FunctionBus.Me())):SetBusNil()
        end
        FunctionBus.Me():Shutdown(tmpPos,
            function()
                Game.Myself:SetOnCarrier(false)
                self:SetIsMine(false)
                self:Visible(false)
                if self.destroyed then
                    self:Destroy()
                end
            end)
    else
        local passenger = SceneCreatureProxy.FindCreature(memberID)
        self:_GetOff(passenger, tmpPos)
    end
end

function LCarrier:_GetOn(creature, seatID)
    if not creature then
        return
    end
    if self.carrierID == LCarrier.SOLO_CARRIER_ID then
        if not creature.data or creature.data.id ~= Game.Myself.data.id then
            LCarrier.HideOtherRiders(self.carrierID)
            return
        end
    end
    do
        local seat = self.carrier:GetSeat(seatID)
        if not seat then
            self:_VisiblePlayer(creature, self.visiblity)
            return
        end
        creature:SetOnCarrier(true)
        local actionName = Table_Bus[self.carrierID] and Table_Bus[self.carrierID].RaiderAction
        if StringUtil.IsEmpty(actionName) then
            creature.assetRole:PlayAction_Sitdown()
        else
            creature.assetRole:PlayAction_Simple(actionName)
        end
        creature:SetParent(seat.transform)
        creature.assetRole:SetShadowEnable(false)
        creature:Client_SetDirCmd(AI_CMD_SetAngleY.Mode.SetAngleY, 0, true)
        self:_VisiblePlayer(creature, self.visiblity)
    end
end

function LCarrier:_GetOff(creature, pos)
    if not creature then
        return
    end
    creature:SetOnCarrier(false)
    FunctionSystem.InterruptCreature(creature)
    creature.assetRole:SetShadowEnable(true)
    creature:SetParent(nil)
    if not pos then
        pos = creature:GetPosition()
    end
    creature:Client_PlaceXYZTo(pos[1], pos[2], pos[3])
    self:_VisiblePlayer(creature, true)
end

function LCarrier:SetProgress(progress)
    self.progress = progress
    if self.carrier and self:IsMoving() then
        self.carrier:GO(self.line, self.progress)
    end
end

function LCarrier:AllGetOffAtOnce()
    local passenger, pos = nil
    for id, index in pairs(self.member) do
        passenger = SceneCreatureProxy.FindCreature(id)
        if passenger then
            self:_GetOff(passenger)
        end
    end
end

function LCarrier:AllReGetOn()
    local passenger, pos = nil
    for id, index in pairs(self.member) do
        passenger = SceneCreatureProxy.FindCreature(id)
        self:_GetOn(passenger, index)
    end
end

function LCarrier:ChangeCarrier(carrierID)
    if carrierID ~= self.carrierID then
        self.carrierID = carrierID
        self:AllGetOffAtOnce()
        self.carrier:SResetAllCarriers(ResourcePathHelper.BusCarrier(carrierID))
        self:AllReGetOn()
    end
end

function LCarrier:HasMultiSeat()
    local seatCount = self.carrier:GetSeatCount()
    if seatCount < 2 then
        return false
    end
    local realSeatCount = 0
    local seat = nil
    for i = 0, seatCount do
        seat = self.carrier:GetSeat(i)
        if not Slua.IsNull(seat) then
            realSeatCount = realSeatCount + 1
        end
        if 1 < realSeatCount then
            return true
        end
    end
    return false
end
