-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/SimulateSkillProxy.txt

autoImport("SkillSimulateData")
SimulateSkillProxy = class("SimulateSkillProxy", pm.Proxy)
SimulateSkillProxy.Instance = nil
SimulateSkillProxy.NAME = "SimulateSkillProxy"

function SimulateSkillProxy:ctor(proxyName, data)
    self.proxyName = proxyName or SimulateSkillProxy.NAME
    if SimulateSkillProxy.Instance == nil then
        SimulateSkillProxy.Instance = self
    end
    self:Reset()
end

function SimulateSkillProxy:Reset()
    self.simulateSkillID = {}
    self.simulateProfessSkillTab = {}
    self.masterProfessData = nil
end

function SimulateSkillProxy:RollBack()
    for k, sskill in pairs(self.simulateSkillID) do
        sskill:Reset()
    end
    for k, p in pairs(self.simulateProfessSkillTab) do
        p.points = p.sourcePoint
    end
end

function SimulateSkillProxy:ReInit()
    local myProfess = MyselfProxy.Instance:GetMyProfession()
    local needReset = false
    if self.professionID ~= myProfess then
        self:Reset()
        self.professionID = myProfess
        needReset = true
        local professTree = ProfessionProxy.Instance:GetProfessionTreeByClassId(myProfess)
        if professTree ~= nil then
            local p = professTree.transferRoot
            local typeBranch = Table_Class[myProfess].TypeBranch
            while p ~= nil do
                SkillProxy.Instance:FindProfessSkill(p.id, true)
                p = p:GetNextByBranch(typeBranch)
            end
        end
    end
    self.totalUsedPoint = 0
    self.totalUsedBasePoint = 0
    local professes = SkillProxy.Instance.professionSkills
    local masterProfessData = SkillProxy.Instance:GetMasterSkillProfessData()
    local rootClass = ProfessionProxy.RootClass
    local commonClass = ProfessionProxy.CommonClass
    local p, skill, data, cacheSkill, previousProfess, basePoints = nil
    for i = 1, #professes do
        p = professes[i]
        if SkillProxy.IsBeforeFourthProfess(p.profession) then
            self.totalUsedPoint = self.totalUsedPoint + p.points
            basePoints = p.basePoints or p.points
            self.totalUsedBasePoint = self.totalUsedBasePoint + basePoints
            local tbl = { id = p.profession, points = p.points, sourcePoint = p.points }
            tbl.nextProfession = SkillProxy.IsBeforeFourthProfess(professes[i + 1]
                and professes[i + 1].profession)
                and professes[i + 1]
                or nil
            tbl.active = p.points >= SkillProxy.UNLOCKPROSKILLPOINTS
            data = tbl
            local skills = {}
            self.simulateProfessSkillTab[p.profession] = data
            if p.profession == commonClass then
                data.active = true
            else
                for j = 1, #p.skills do
                    skill = p.skills[j]
                    cacheSkill = self.simulateSkillID[skill.sortID]
                    if cacheSkill == nil then
                        cacheSkill = SkillSimulateData.new(skill)
                        self.simulateSkillID[skill.sortID] = cacheSkill
                    else
                        cacheSkill:ResetSource(skill)
                    end
                    skills[#skills + 1] = cacheSkill
                end
                data.skills = skills
            end
        end
    end
    self.masterProfessData = nil
    if masterProfessData then
        needReset = true
        data = { id = "master", points = masterProfessData.points }
        self.masterProfessData = data
        local skills = {}
        for i = 1, #masterProfessData.skills do
            skill = masterProfessData.skills[i]
            cacheSkill = self.simulateSkillID[skill.sortID]
            if cacheSkill == nil then
                cacheSkill = SkillSimulateData.new(skill, true)
                self.simulateSkillID[skill.sortID] = cacheSkill
            else
                cacheSkill:ResetSource(skill)
            end
            skills[#skills + 1] = cacheSkill
        end
        data.skills = skills
    end
    for k, v in pairs(rootClass) do
        local professRoot = self:GetSimulateProfessNext(k)
        if professRoot then
            local index = 1
            professRoot.active = true
            professRoot.index = index
            while professRoot.nextProfession ~= nil do
                self:RefreshProfessPoints(professRoot.id, 0)
                local nextP = self:GetSimulateProfessNext(professRoot.id)
                nextP.previousProfessID = professRoot.id
                professRoot = nextP
                index = index + 1
                professRoot.index = index
            end
        end
    end
    if needReset then
        self:ResetSkillLinks()
    end
end

function SimulateSkillProxy:ResetSkillLinks()
    local sortID, requiredSkill, requiredSkillID = nil
    for k, skill in pairs(self.simulateSkillID) do
        if skill.sourceSkill.requiredSkillID then
            sortID = math.floor(skill.sourceSkill.requiredSkillID / 1000)
            requiredSkill = self.simulateSkillID[sortID]
            if requiredSkill then
                requiredSkill:SetUnlockSimulate(skill, skill.sourceSkill.requiredSkillID)
                skill:SetRequiredSimulate(requiredSkill)
            end
        end
        if skill.sourceSkill.requiredSkills then
            local requiredSkills = skill.sourceSkill.requiredSkills
            for i = 1, #requiredSkills do
                requiredSkillID = requiredSkills[i]
                sortID = math.floor(requiredSkillID / 1000)
                requiredSkill = self.simulateSkillID[sortID]
                if requiredSkill then
                    requiredSkill:SetUnlockSimulate(skill, skill.sourceSkill.requiredSkillID)
                    skill:AddMultiRequirements(requiredSkill)
                end
            end
        end
    end
end

function SimulateSkillProxy:GetSimulateProfess(pro)
    return self.simulateProfessSkillTab[pro]
end

function SimulateSkillProxy:GetSimulateProfessPrevious(pro)
    local p = self.simulateProfessSkillTab[pro]
    local previous = nil
    if p and p.previousProfessID then
        previous = self.simulateProfessSkillTab[p.previousProfessID]
    end
    return previous
end

function SimulateSkillProxy:GetSimulateProfessNext(pro)
    local p = self.simulateProfessSkillTab[pro]
    local nextP = nil
    if p and p.nextProfession then
        nextP = self.simulateProfessSkillTab[p.nextProfession.profession]
    end
    return nextP
end

function SimulateSkillProxy:RefreshProfessPoints(pro, delta, recursive, baseDelta)
    local p = self.simulateProfessSkillTab[pro]
    if not p then
        return
    end
    if not baseDelta then
        baseDelta = 0
    end
    p.points = p.points + delta
    self.totalUsedPoint = self.totalUsedPoint + delta
    self.totalUsedBasePoint = self.totalUsedBasePoint + baseDelta
    if not p.nextProfession then
        return
    end
    do
        local nextP = self.simulateProfessSkillTab[p.nextProfession.profession]
        if not nextP then
            return
        end
        local config = GameConfig.Peak
        local extraIndex = config.UnlockSpecialClass[pro] and p.index + 2 or p.index
        local extraPoints = config.UnlockExtraSkillPoints[extraIndex] or 0
        nextP.active = self.totalUsedPoint >= p.index * SkillProxy.UNLOCKPROSKILLPOINTS
            + extraPoints
        if recursive then
            self:RefreshProfessPoints(nextP.id, 0, recursive)
        end
    end
end

function SimulateSkillProxy:RefreshMasterProfessPoints(delta)
    if self.masterProfessData then
        self.masterProfessData.points = self.masterProfessData.points + delta
    end
end

function SimulateSkillProxy:UpgradeSkillBySortID(sortID, delta)
    local simulateData = self.simulateSkillID[sortID]
    local changed, delta2, baseDelta = simulateData:Upgrade(delta)
    if not changed then
        return changed, delta2
    end
    if simulateData.isMaster then
        self:RefreshMasterProfessPoints(delta2)
    else
        self:RefreshProfessPoints(simulateData.profession, delta2, true, baseDelta)
    end
    return changed, delta2
end

function SimulateSkillProxy:DowngradeSkillBySortID(sortID, level)
    local simulateData = self.simulateSkillID[sortID]
    local changed, delta, baseDelta = simulateData:Downgrade(level)
    if changed then
        self:RefreshProfessPoints(simulateData.profession, delta, true, baseDelta)
    end
    return changed, delta
end

function SimulateSkillProxy:HasNextSimulateSkillData(sortID)
    local skill = self.simulateSkillID[sortID]
    if skill then
        return skill:HasNextLevel()
    else
        return false
    end
end

function SimulateSkillProxy:HasPreviousSimulateSkillData(sortID)
    local skill = self.simulateSkillID[sortID]
    if skill then
        return skill:HasPreviousLevel()
    else
        return false
    end
end

function SimulateSkillProxy:GetSimulateSkill(sortID)
    return self.simulateSkillID[sortID]
end

function SimulateSkillProxy:GetSimulateSkillItemData(sortID, autoCreate)
    if autoCreate == nil then
        autoCreate = true
    end
    local simulateData = self.simulateSkillID[sortID]
    if not simulateData then
        return nil
    end
    local data = simulateData.data
    if data ~= nil or not autoCreate then
        if data.id ~= simulateData.id then
            data:Reset(simulateData.id, 0, 0, simulateData.profession, 0)
        end
    else
        simulateData.data = SkillItemData.new(simulateData.id, 0, 0, simulateData.profession, 0)
        data = simulateData.data
        data.learned = simulateData.sourceSkill.learned
    end
    return data
end

function SimulateSkillProxy:GetSkillCanBreak()
    local _MyselfProxy = MyselfProxy.Instance
    if not _MyselfProxy:HasJobBreak() or not FunctionSkillSimulate.Me().isIsSimulating then
        return false
    end
    local point = _MyselfProxy:GetMyProfessionSpecial()
        and GameConfig.Peak.SuperNoviceSkillPointToBreak
        or GameConfig.Peak.SkillPointToBreak
    return point <= self.totalUsedBasePoint
end

function SimulateSkillProxy:GetSkillCanExtra()
    if not FunctionSkillSimulate.Me().isIsSimulating then
        return false
    end
    local config = GameConfig.ExtraSkill
    local point = config.point[MyselfProxy.Instance:GetMyProfessionTypeBranch()]
        or config.defaultPoint
    return point <= self.totalUsedPoint
end

function SimulateSkillProxy:GetExtraSkillPoint()
    local config = GameConfig.ExtraSkill
    return config.point[MyselfProxy.Instance:GetMyProfessionTypeBranch()] or config.defaultPoint
end

function SimulateSkillProxy:GetExtraSkillUsedPoints()
    local config = GameConfig.ExtraSkill.skillid
    local skill = self.simulateSkillID[config // 1000]
    if not skill or not skill.learned then
        return 0
    else
        return skill:GetSimulateLevel()
    end
end

function SimulateSkillProxy:GetSkillCanExtraWithoutExtraskill()
    if not FunctionSkillSimulate.Me().isIsSimulating then
        return false
    end
    local config = GameConfig.ExtraSkill
    local point = config.point[MyselfProxy.Instance:GetMyProfessionTypeBranch()]
        or config.defaultPoint
    return point <= self.totalUsedPoint - self:GetExtraSkillUsedPoints()
end

function SimulateSkillProxy:GetMasterSimulateProfess()
    return self.masterProfessData
end

function SimulateSkillProxy:IsMasterSkill(skillId)
    local sortID = skillId // 1000
    local skill = self.simulateSkillID[sortID]
    local config = skill and Table_Class[skill.profession]
    if not config then
        return false
    end
    if config.MasterSkills and config.MasterSkills ~= _EmptyTable then
        for i = 1, #config.MasterSkills do
            local skillIds = config.MasterSkills[i]
            for j = 1, #skillIds do
                if skillIds[j] // 1000 == sortID then
                    return true
                end
            end
        end
    end
    do
        local masterProfessData = SkillProxy.Instance:GetMasterSkillProfessData()
        local unlockSkillIndex = masterProfessData and masterProfessData:GetUnlockLimitSkillIndex()
        if not unlockSkillIndex
            or not config.LimitMasterSkills
            or config.LimitMasterSkills == _EmptyTable then
            return false
        end
        for i = 1, #unlockSkillIndex do
            local skillIds = config.LimitMasterSkills[ unlockSkillIndex[i] ]
            if skillIds then
                for j = 1, #skillIds do
                    if skillIds[j] // 1000 == sortID then
                        return true
                    end
                end
            end
        end
    end
    return false
end
