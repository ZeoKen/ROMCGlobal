-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/FunctionAbyssLake.txt

FunctionAbyssLake = class("FunctionAbyssLake")

function FunctionAbyssLake.Me()
    if nil == FunctionAbyssLake.me then
        FunctionAbyssLake.me = FunctionAbyssLake.new()
    end
    return FunctionAbyssLake.me
end

function FunctionAbyssLake:ctor()
    self.running = false
    self.triggerDatas = {}
end

function FunctionAbyssLake:Launch()
    local curMap = Game.MapManager:GetMapID()
    if curMap == 154 then
        self.running = true
        self.objStateRecord = {}
        self:InitBattleTriggers()
        return
    else
        return
    end
end

function FunctionAbyssLake:InitBattleTriggers()
    local AbyssBossTable = Table_AbyssBoss
    local config = nil
    self.summonMap = {}
    for _, v in pairs(AbyssBossTable) do
        config = v.AreaPos
        self:AddBattleTrigger(v.id, config.center, config.range)
        for _, v1 in pairs(v.MonsterMini) do
            self.summonMap[v1.unique] = { mapstepID = v1.mapstepid, areaID = v.id }
        end
    end
end

function FunctionAbyssLake:AddBattleTrigger(index, pos, triggerArea)
    self:RemoveBattleTrigger(index)
    local triggerData = ReusableTable.CreateTable()
    triggerData.id = index
    triggerData.type = AreaTrigger_Common_ClientType.AybssLake_BattlePoint
    local triggerPos = LuaVector3(pos[1], pos[2], pos[3])
    triggerData.pos = triggerPos
    triggerData.range = triggerArea or 5
    self.triggerDatas[index] = triggerData
    SceneTriggerProxy.Instance:Add(triggerData)
end

function FunctionAbyssLake:RemoveBattleTrigger(index)
    if not self.triggerDatas then
        return
    end
    local triggerData = self.triggerDatas[index]
    if triggerData == nil then
        return
    end
    SceneTriggerProxy.Instance:Remove(index)
    if triggerData.pos then
        triggerData.pos:Destroy()
        triggerData.pos = nil
    end
    ReusableTable.DestroyTable(triggerData)
    self.triggerDatas[index] = nil
end

function FunctionAbyssLake:ClearTirggerDatas()
    if not self.triggerDatas then
        return
    end
    for index, _ in pairs(self.triggerDatas) do
        self:RemoveBattleTrigger(index)
    end
end

function FunctionAbyssLake:Shutdown()
    self:ClearTirggerDatas()
    self.objStateRecord = nil
end

function FunctionAbyssLake:TrySetSummonProgress(uniqueid, ncreature)
    if not self.running or not ncreature then
        return false
    end
    if not uniqueid or not self.summonMap[uniqueid] then
        return false
    end
    local mapstepID = self.summonMap[uniqueid].mapstepID
    local areaid = self.summonMap[uniqueid].areaID
    local roleTopUI = ncreature:GetSceneUI().roleTopUI
    if roleTopUI then
        roleTopUI:SetSummonProgress(ncreature, areaid, mapstepID)
        return true
    else
        return false
    end
end

function FunctionAbyssLake:RecordObjState(objID, anim)
    if not self.running or not objID then
        return
    end
    if not self.objStateRecord then
        self.objStateRecord = {}
    end
    self.objStateRecord[objID] = anim
end

function FunctionAbyssLake:GetObjState(objID)
    if self.running then
        return self.objStateRecord[objID]
    else
        return false
    end
end
