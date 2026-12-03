-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Common/QuestSymbolCheck.txt

QuestSymbolCheck = class("QuestSymbolCheck")
autoImport("QuestTypeConfig")

function QuestSymbolCheck.GetQuestSymbolByQuest(quest)
    if quest.questDataStepType == QuestDataStepType.QuestDataStepType_VISIT then
        if quest.staticData.WhetherTrace ~= 3 then
            local symbolType = 100
            if Table_WorldQuest[quest.id] then
                if quest.staticData.headIcon and quest.staticData.headIcon ~= 0 then
                    return quest.staticData.headIcon
                end
                return quest.staticData.IconFromServer or 20
            end
            if quest.staticData.TraceInfo == "" then
                if quest.staticData.headIcon and quest.staticData.headIcon ~= 0 then
                    return quest.staticData.headIcon
                end
                if quest.type and QuestDataTypeSymbolMap[quest.type] then
                    return QuestDataTypeSymbolMap[quest.type]
                end
                if quest.headicon and quest.headicon ~= 0 then
                    return quest.headicon
                end
            elseif QuestSymbolType.TraceTalk < symbolType then
                local TraceTalk = QuestSymbolType.TraceTalk
                if TraceTalk then
                    symbolType = TraceTalk
                end
            end
            if symbolType ~= 100 then
                return symbolType
            end
        end
    elseif (quest.questDataStepType == QuestDataStepType.QuestDataStepType_KILL
        or quest.questDataStepType == QuestDataStepType.QuestDataStepType_GATHER
        or quest.questDataStepType == QuestDataStepType.QuestDataStepType_COLLECT)
        and quest.staticData.Params.ShowIcon then
        return quest.staticData.ColorFromServer
    end
end

function QuestSymbolCheck.HasDailySymbol(npcSData)
    if npcSData == nil then
        return false
    end
    if QuestSymbolCheck.HasSealSymbol(npcSData) then
        return true
    end
    if QuestSymbolCheck.HasInstituteSymbol(npcSData) then
        return true
    end
    if QuestSymbolCheck.HasWantedSymbol(npcSData) then
        return true
    end
    return QuestSymbolCheck.HasPveCardSymbolCheck(npcSData) and true or false
end

function QuestSymbolCheck.HasSealSymbol(npcSData)
    if not npcSData then
        return false
    end
    do
        local npcFuncs = npcSData.NpcFunction
        if not npcFuncs then
            errorLog(string.format("npcSData not has npcFunction: %s", tostring(npcSData.id)))
            return false
        end
        for i = 1, #npcFuncs do
            local single = npcFuncs[i]
            if type(single) ~= "table" or single.type == nil then
                error(string.format("NpcFunction no find param:type.. (NPC ID:%s)", npcSData.id))
            end
            local cfg = Table_NpcFunction[single.type]
            if not (not cfg
                or cfg.Type ~= "seal"
                or not FunctionUnLockFunc.Me():CheckCanOpenByPanelId(cfg.id, nil,
                    MenuUnlockType.NpcFunction)) then
                local sealDailyTime = MyselfProxy.Instance:getVarValueByType(Var_pb.EVARTYPE_SEAL)
                    or 0
                local maxSealTime = GameConfig.Seal.maxSealNum
                return sealDailyTime < maxSealTime
            end
        end
    end
    return false
end

function QuestSymbolCheck.HasInstituteSymbol(npcSData)
    if not npcSData then
        return false
    end
    local npcFuncs = npcSData.NpcFunction
    if npcFuncs == nil then
        errorLog(string.format("npcSData not has npcFunction: %s", tostring(npcSData.id)))
        return false
    end
    local canEnterInstitute = false
    for i = 1, #npcFuncs do
        local single = npcFuncs[i]
        local cfg = Table_NpcFunction[single.type]
        if cfg
            and cfg.NameEn == "Laboratory"
            and FunctionUnLockFunc.Me():CheckCanOpenByPanelId(cfg.id, nil,
                MenuUnlockType.NpcFunction) then
            canEnterInstitute = true
            break
        end
    end
    if not canEnterInstitute then
        return false
    end
    local instituteDailyTime = MyselfProxy.Instance:getVarValueByType(Var_pb.EVARTYPE_LABORATORY)
        or 0
    return instituteDailyTime < 1
end

function QuestSymbolCheck.HasWantedSymbol(npcSData)
    if not npcSData then
        return false
    end
    local npcFuncs = npcSData.NpcFunction
    if npcFuncs == nil then
        errorLog(string.format("npcSData not has npcFunction: %s", tostring(npcSData.id)))
        return false
    end
    for i = 1, #npcFuncs do
        local single = npcFuncs[i]
        local cfg = Table_NpcFunction[single.type]
        if not (not cfg
            or cfg.Type ~= "wanted"
            or not FunctionUnLockFunc.Me():CheckCanOpenByPanelId(PanelConfig.AnnounceQuestPanel.id)) then
            local wantedDailyTime = MyselfProxy.Instance:getVarValueByType(Var_pb.EVARTYPE_QUEST_WANTED)
                or 0
            local maxwantedTime = QuestProxy.Instance:getMaxWanted() or 0
            return wantedDailyTime < maxwantedTime
        end
    end
    return false
end

function QuestSymbolCheck.HasQuestSymbolByMap(mapid)
    local list = QuestProxy.Instance:getQuestListByMapAndSymbol(mapid)
    if list ~= nil and 0 < #list then
        return true
    end
    local questInfo = WorldMapProxy.Instance:GetWorldQuestInfo(mapid)
    if questInfo then
        if questInfo[1] or questInfo[2] or questInfo[3] then
            return true
        end
    end
    local config = Table_MapInfo and Table_MapInfo[mapid]
    if not config then
        return false
    end
    do
        local units = config.units
        if not units then
            redlog('Cannot find config "units" in Table_MapInfo, id: ' .. tostring(mapid))
            return false
        end
        for id, _ in pairs(units) do
            local npcSData = Table_Npc[id]
            if npcSData and QuestSymbolCheck.HasDailySymbol(npcSData) then
                return true
            end
        end
    end
    return false
end

function QuestSymbolCheck.HasPveCardSymbolCheck(npcSData)
    if npcSData == nil then
        return false
    end
    local npcFuncs = npcSData.NpcFunction
    if npcFuncs == nil or #npcFuncs == 0 then
        return false
    end
    local table_NpcFunction = Table_NpcFunction
    local ftype, cfg, finded = nil
    for i = 1, #npcFuncs do
        ftype = npcFuncs[i].type
        cfg = table_NpcFunction[ftype]
        if cfg and cfg.Type == "PveCardReward" then
            finded = true
            break
        end
    end
    if not finded then
        return false
    end
    local count = MyselfProxy.Instance:getVarValueByType(Var_pb.EVARTYPE_PVECARD_GETREWARD)
    return count == 0
end
