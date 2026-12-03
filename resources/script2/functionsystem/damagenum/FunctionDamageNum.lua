-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/DamageNum/FunctionDamageNum.txt

FunctionDamageNum = class("FunctionDamageNum")
autoImport("StaticHurtNum")
autoImport("DynamicHurtNum")
autoImport("DynamicMissNum")
local table_remove = table.remove
local table_insert = table.insert
local LODLevel = { High = 0, Mid = 1, Low = 2, Invisible = 3 }
local MaxHurtNumPerFrame = 5

function FunctionDamageNum.Me()
    if nil == FunctionDamageNum.me then
        FunctionDamageNum.me = FunctionDamageNum.new()
    end
    return FunctionDamageNum.me
end

function FunctionDamageNum:ctor()
    self.dynamicCellPool = {}
    self.missCellPool = {}
    self.staticCellPool = {}
    self.sNumArrayMap = { [HurtNumColorType.Combo] = {} }
    self.dNumArrayMap = {}
    for k, v in pairs(HurtNumColorType) do
        self.dNumArrayMap[v] = {}
    end
    self.missNumArray = {}
    self.lastUpdateFrame = 0
    self.hurtNumCreatedLastFrame = 0
end

local hurtNumArgs = {}
local hurtNumPos = LuaVector3.Zero()

function FunctionDamageNum:GetStaticHurtLabelWorker()
    hurtNumArgs[3] = HurtNumType.DamageNum_U
    hurtNumArgs[4] = HurtNumColorType.Combo
    local hurtHum = self:mGetStaticCellFromPool(hurtNumArgs)
    local colorType = HurtNumColorType.Combo
    local comboArray = self.sNumArrayMap[colorType]
    if #comboArray >= HurtNumLimit[colorType] then
        local numCell = table_remove(comboArray, 1)
        self:mAddStaticCellToPool(numCell)
    end
    table_insert(comboArray, hurtHum)
    return hurtHum
end

function FunctionDamageNum:ShowDynamicHurtNum(pos, text, type, hurtNumColorType, critType, isFromMe,
    isToMe)
    if UnityFrameCount ~= self.lastUpdateFrame then
        self.lastUpdateFrame = UnityFrameCount
        self.hurtNumCreatedLastFrame = 0
    end
    local isMyself = isFromMe or isToMe
    if isToMe
        and critType == HurtNum_CritType.None
        and hurtNumColorType ~= HurtNumColorType.Treatment
        and hurtNumColorType ~= HurtNumColorType.Treatment_Sp then
        hurtNumColorType = HurtNumColorType.Player
    end
    if not isMyself then
        if self.hurtNumCreatedLastFrame > MaxHurtNumPerFrame then
            return
        end
        if not Game.MapManager:IsIgnoreSceneUIMapCellLod()
            and Game.LogicManager_MapCell:MapCellLodLevelByPos(pos[1], pos[3]) ~= LODLevel.High then
            return
        end
    end
    self.hurtNumCreatedLastFrame = self.hurtNumCreatedLastFrame + 1
    LuaVector3.Better_Set(hurtNumPos, pos[1], pos[2], pos[3])
    TableUtility.ArrayClear(hurtNumArgs)
    hurtNumArgs[1] = hurtNumPos
    hurtNumArgs[2] = text
    hurtNumArgs[3] = type
    hurtNumArgs[4] = hurtNumColorType
    local value = critType or HurtNum_CritType.None
    hurtNumArgs[5] = value
    hurtNumArgs[6] = isMyself
    local hurtHum = nil
    if HurtNumType.Miss == type then
        hurtHum = self:mGetMissCellFromPool(hurtNumArgs)
    else
        hurtHum = self:mGetDynamicCellFromPool(hurtNumArgs)
    end
    if not hurtNumColorType then
        return hurtHum
    end
    do
        local cellArray = nil
        if HurtNumType.Miss == type then
            cellArray = self.missNumArray
        else
            cellArray = self.dNumArrayMap[hurtNumColorType]
        end
        if not (#cellArray >= HurtNumLimit[hurtNumColorType]) then
            table_insert(cellArray, hurtHum)
            return hurtHum
        end
        local numCell = table_remove(cellArray, 1)
        if HurtNumType.Miss == numCell.type then
            self:mAddMissCellToPool(numCell)
        else
            self:mAddDynamicCellToPool(numCell)
        end
        table_insert(cellArray, hurtHum)
    end
    return hurtHum
end

function FunctionDamageNum:Update(time, deltaTime)
    for _, array in pairs(self.dNumArrayMap) do
        self:mHelpUpdateUsedCells(array, deltaTime, self.dynamicCellPool)
    end
    for _, array in pairs(self.sNumArrayMap) do
        self:mHelpUpdateUsedCells(array, deltaTime, self.staticCellPool)
    end
    self:mHelpUpdateUsedCells(self.missNumArray, deltaTime, self.missCellPool)
end

function FunctionDamageNum:mHelpUpdateUsedCells(array, deltaTime, pool)
    local cell = nil
    local arrayCount = #array
    for i = arrayCount, 1, -1 do
        cell = array[i]
        if cell:Alive() then
            cell:Update(deltaTime)
            if cell:IsLifeEnd() then
                table_remove(array, i)
                if HurtNum.HideLogic then
                    cell:Hide()
                    self:mHelpAddCellToPool(cell, pool)
                else
                    cell:Destroy()
                end
            else
                cell:Show()
            end
        else
            table_remove(array, i)
        end
    end
end

function FunctionDamageNum:mGetStaticCellFromPool(initArgs)
    return self:mHelpGetCellFromPool(self.staticCellPool, initArgs, StaticHurtNum)
end

function FunctionDamageNum:mGetDynamicCellFromPool(initArgs)
    return self:mHelpGetCellFromPool(self.dynamicCellPool, initArgs, DynamicHurtNum)
end

function FunctionDamageNum:mGetMissCellFromPool(initArgs)
    return self:mHelpGetCellFromPool(self.missCellPool, initArgs, DynamicMissNum)
end

function FunctionDamageNum:mHelpGetCellFromPool(pool, initArgs, cls)
    local cell = nil
    for i = #pool, 1, -1 do
        cell = table.remove(pool, i)
        if cell:Alive() then
            break
        end
        cell = nil
    end
    if cell then
        cell:InitArgs(initArgs)
    else
        cell = cls.CreateAsTable(initArgs)
    end
    return cell
end

function FunctionDamageNum:mAddStaticCellToPool(cell)
    self:mHelpAddCellToPool(cell, self.staticCellPool)
end

function FunctionDamageNum:mAddDynamicCellToPool(cell)
    self:mHelpAddCellToPool(cell, self.dynamicCellPool)
end

function FunctionDamageNum:mAddMissCellToPool(cell)
    self:mHelpAddCellToPool(cell, self.missCellPool)
end

function FunctionDamageNum:mHelpAddCellToPool(cell, pool)
    if cell == nil or not cell:Alive() then
        return
    end
    cell:Hide()
    table_insert(pool, cell)
end
