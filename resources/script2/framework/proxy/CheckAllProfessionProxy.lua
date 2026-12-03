-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/CheckAllProfessionProxy.txt

CheckAllProfessionProxy = class("CheckAllProfessionProxy", pm.Proxy)
CheckAllProfessionProxy.Instance = nil
CheckAllProfessionProxy.NAME = "CheckAllProfessionProxy"
local tempTable = {}

function CheckAllProfessionProxy:ctor(proxyName, data)
    self.proxyName = proxyName or CheckAllProfessionProxy.NAME
    if CheckAllProfessionProxy.Instance == nil then
        CheckAllProfessionProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
    self:AddEvts()
end

function CheckAllProfessionProxy:Init()

end

function CheckAllProfessionProxy:AddEvts()

end

function CheckAllProfessionProxy:GetCellFirstRowTable(heroInclude)
    tempTable = {}
    for k, v in pairs(Table_Class) do
        if ProfessionProxy.GetJobDepth(v.id) == 1 then
            table.insert(tempTable, v)
        end
    end
    local spJob = nil
    for i = 1, #ProfessionProxy.specialJobs do
        spJob = ProfessionProxy.specialJobs[i]
        if heroInclude then
            table.insert(tempTable, Table_Class[spJob])
        elseif not Table_Class[spJob] or Table_Class[spJob].FeatureSkill then
            helplog("当前class表中没有", spJob)
        else
            table.insert(tempTable, Table_Class[spJob])
        end
    end
    local forbidProf = ProfessionProxy.GetBannedProfessions()
    if forbidProf then
        for i = #tempTable, 1, -1 do
            if tempTable[i] and nil ~= forbidProf[tempTable[i].id] then
                table.remove(tempTable, i)
            end
        end
    end
    local S_data = ProfessionProxy.Instance:GetProfessionQueryUserTable()

    local function checkCanOpen(menuId)
        if FunctionUnLockFunc.Me():CheckCanOpen(menuId) then
            return
        end
        do
            local menuData = Table_Menu[menuId]
            if menuData and menuData.event and menuData.event.type == "unlockprofession" then
                forbidProf = menuData.event.param
            end
            if not forbidProf then
                return
            end
            for i = #tempTable, 1, -1 do
                local typeBranch = tempTable[i].TypeBranch
                if not S_data[typeBranch]
                    and tempTable[i]
                    and 0 < TableUtility.ArrayFindIndex(forbidProf, tempTable[i].id) then
                    table.remove(tempTable, i)
                end
            end
        end
    end

    local pairs2 = pairs
    local value = GameConfig.MenuUnlockProfession or {}
    for _, menuId in pairs2(value) do
        checkCanOpen(menuId)
    end
    if not ProfessionProxy.IsDoramForbidden() then
        table.sort(tempTable,
            function(a, b)
                local ax = a.Type
                ax = ax - (ProfessionProxy.IsDoramRace(a.id) and 10000 or 0)
                local bx = b.Type
                bx = bx - (ProfessionProxy.IsDoramRace(b.id) and 10000 or 0)
                return ax < bx
            end)
        return tempTable
    end
    for i = #tempTable, 1, -1 do
        if tempTable[i] and tempTable[i].Race == ECHARRACE.ECHARRACE_CAT then
            table.remove(tempTable, i)
        end
    end
    table.sort(tempTable,
        function(a, b)
            local ax = a.Type
            ax = ax - (ProfessionProxy.IsDoramRace(a.id) and 10000 or 0)
            local bx = b.Type
            bx = bx - (ProfessionProxy.IsDoramRace(b.id) and 10000 or 0)
            return ax < bx
        end)
    return tempTable
end
