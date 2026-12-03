-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Map/SkillWorkerManager.txt

SkillWorkerManager = class("SkillWorkerManager")

local function DestroyWorkers(workers)
    if not (0 < #workers) then
        return
    end
    for i = #workers, 1, -1 do
        workers[i]:Destroy()
        workers[i] = nil
    end
end

local function UpdateWorkers(workers, time, deltaTime)
    if not (0 < #workers) then
        return
    end
    for i = #workers, 1, -1 do
        local worker = workers[i]
        worker:Update(time, deltaTime)
        if not worker:Alive() then
            table.remove(workers, i)
        end
    end
end

function SkillWorkerManager:ctor()
    self.comboHitWorkers = {}
    self.comboEmitWorkers = {}
    self.subSkillWorkers = {}
    self.skillHitDelayWorks = {}
    self:_Reset()
end

function SkillWorkerManager:_Reset()
    self.running = false
    DestroyWorkers(self.comboHitWorkers)
    DestroyWorkers(self.comboEmitWorkers)
    DestroyWorkers(self.subSkillWorkers)
    DestroyWorkers(self.skillHitDelayWorks)
end

function SkillWorkerManager:CreateWorker_ComboHit(args)
    local worker = SkillComboHitWorker.Create(args)
    TableUtility.ArrayPushBack(self.comboHitWorkers, worker)
    return worker
end

function SkillWorkerManager:DestroyWorker_ComboHit(worker)
    TableUtility.ArrayRemove(self.comboHitWorkers, worker)
    worker:Destroy()
end

function SkillWorkerManager:CreateWorker_ComboEmit(args)
    local worker = SkillComboEmitWorker.Create(args)
    TableUtility.ArrayPushBack(self.comboEmitWorkers, worker)
    return worker
end

function SkillWorkerManager:DestroyWorker_ComboEmit(worker)
    TableUtility.ArrayRemove(self.comboEmitWorkers, worker)
    worker:Destroy()
end

function SkillWorkerManager:CreateWorker_SubSkillProjectile(args)
    local worker = SubSkillProjectile.Create(args)
    if worker:Alive() then
        TableUtility.ArrayPushBack(self.subSkillWorkers, worker)
    end
    return worker
end

function SkillWorkerManager:DestroyWorker_SubSkill(worker)
    TableUtility.ArrayRemove(self.subSkillWorkers, worker)
    worker:Destroy()
end

function SkillWorkerManager:CreateWorker_SkillHitDelayWorks(hitwork, interval, fireIndex, fireCount)
    local worker = SkillHitWork_Delay.Create(hitwork, interval, fireIndex, fireCount)
    if worker:Alive() then
        TableUtility.ArrayPushBack(self.skillHitDelayWorks, worker)
    end
    return worker
end

function SkillWorkerManager:DestroyWorker_SkillHitDelayWorks(worker)
    TableUtility.ArrayRemove(self.skillHitDelayWorks, worker)
    worker:Destroy()
end

function SkillWorkerManager:Launch()
    if self.running then
        return
    end
    self.running = true
end

function SkillWorkerManager:Shutdown()
    if self.running then
        self.running = false
        self:_Reset()
        return
    else
        return
    end
end

function SkillWorkerManager:Update(time, deltaTime)
    if self.running then
        UpdateWorkers(self.comboHitWorkers, time, deltaTime)
        UpdateWorkers(self.comboEmitWorkers, time, deltaTime)
        UpdateWorkers(self.subSkillWorkers, time, deltaTime)
        UpdateWorkers(self.skillHitDelayWorks, time, deltaTime)
        return
    else
        return
    end
end
