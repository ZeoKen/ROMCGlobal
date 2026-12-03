-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/MultiProfessionSave/SkillSaveData.txt

autoImport("SkillProfessData")
autoImport("SkillBeingData")
autoImport("BeingInfoData")
autoImport("ShortCutData")
autoImport("MasterSkillProfessData")
autoImport("InheritSkillProfessData")
SkillSaveData = class("SkillSaveData")

function SkillSaveData:ctor(serverSkillData, pro, jobLv)
    self.professionSkillList = {}
    self.beingSkillList = {}
    self.equipedSkills = {}
    self.equipedAutoSkills = {}
    self.inheritSkillProfessDatas = {}
    self.inheritLoadSkills = {}
    self.extendCostPointBuffEffects = {}
    self.extendCostPointCurBuffEffect = {}
    self.extendCostPointAttrs = {}
    self.beinginfo = {}
    self.jobLevel = jobLv
    self.left_point = serverSkillData.left_point
    self.skillShortCut = ShortCutData.new()
    local shortCutAuto = ShortCutProxy.SkillShortCut.Auto
    local length = 0
    if serverSkillData.beings then
        length = #serverSkillData.beings
        local data, skillBeingData, skill = nil
        for i = 1, length do
            data = serverSkillData.beings[i]
            local config = Table_Being[data.id]
            skillBeingData = SkillBeingData.new(data.id, config, 0, 0)
            self.beingSkillList[data.id] = skillBeingData
            skillBeingData:UpdatePoints(data.usedpoint)
            skillBeingData:SetLeftPoint(data.leftpoint)
            skillBeingData:Server_UpdateDynamicSkillInfos(data)
            for j = 1, #data.items do
                skill = data.items[j]
                skillBeingData:UpdateSkill(skill)
            end
            skillBeingData:ResetSimulateDatas()
            for i2 = 1, 50 do
                local t = config["Skill_" .. i2]
                if t == nil then
                    break
                end
                skillBeingData:SetSkillRequiredLevel(t[1], t[2])
            end
        end
        self:GetBeingsArray()
    end
    if serverSkillData.datas then
        length = #serverSkillData.datas
        for i = 1, length do
            self:AddProfessSkill(self:CreateProfessSkill(serverSkillData.datas[i]))
        end
    end
    if ISNoviceServerType then
        local config = Table_JobLevel[jobLv]
        if config and config.MasterLv and 0 < config.MasterLv then
            local serverMasterSkillData = serverSkillData.master_skill_data
            if serverMasterSkillData then
                self:CreateMasterSkillProfessData(pro,
                    serverMasterSkillData.unlock_limit_skill_index)
                if serverMasterSkillData.skill_ids then
                    for i = 1, #serverMasterSkillData.skill_ids do
                        local skillId = serverMasterSkillData.skill_ids[i]
                        local skill = self.masterSkillProfessData:AddMasterSkill(skillId, true)
                        self:LearnedSkill(skill)
                    end
                end
                if self.masterSkillProfessData then
                    self.masterSkillProfessData:SortSkills()
                    self.equipMasterSkillFamilyId = serverMasterSkillData.equip_skill_family_id
                    self.masterSkillProfessData:UpdateMasterSkillPoints(self.equipMasterSkillFamilyId)
                    local skill = self.masterSkillProfessData:FindSkillByFamilyId(self.equipMasterSkillFamilyId)
                    if skill then
                        local shortcuts = serverMasterSkillData.shortcuts
                        if shortcuts then
                            skill:UpdateShortcuts(shortcuts)
                        end
                        if self:_CheckPosInShortCut(skill) then
                            table.insert(self.equipedSkills, skill)
                        end
                        if 0 < skill:GetPosInShortCutGroup(shortCutAuto) then
                            table.insert(self.equipedAutoSkills, skill)
                        end
                    end
                end
            end
        end
    end
    if serverSkillData.curbeingid then
        self.curBeingID = serverSkillData.curbeingid
    end
    if serverSkillData.beinginfos then
        length = #serverSkillData.beinginfos
        local temp, beingInfo = nil
        for i = 1, length do
            temp = serverSkillData.beinginfos[i]
            beingInfo = BeingInfoData.new()
            self.beinginfo[temp.beingid] = beingInfo
            beingInfo:Server_SetData(temp)
        end
    end
    if serverSkillData.shortcut then
        self.skillShortCut:ResetSkillShortCuts()
        local shortcuts = serverSkillData.shortcut.shortcuts
        for i = 1, #shortcuts do
            local shortcut = shortcuts[i]
            self.skillShortCut:UnLockSkillShortCuts(shortcut)
        end
    end
    if not serverSkillData.inherit then
        return
    end
    do
        local serverSkills = serverSkillData.inherit.items
        if serverSkills then
            for i = 1, #serverSkills do
                local familyId = serverSkills[i].id // 1000
                local skill = InheritSkillItemData.new(familyId)
                skill:UpdateSkill(serverSkills[i])
                local pro2 = InheritSkillProxy.GetSkillProfess(familyId)
                self:AddInheritSkill(pro2, skill)
                if skill.isLoad then
                    self:AddLoadSkill(skill)
                    self:LearnedSkill(skill)
                end
                if self:_CheckPosInShortCut(skill) then
                    table.insert(self.equipedSkills, skill)
                end
                if 0 < skill:GetPosInShortCutGroup(shortCutAuto) then
                    table.insert(self.equipedAutoSkills, skill)
                end
            end
        end
        for familyId, data in pairs(Table_SkillInherit) do
            local pro2 = self:FindInheritSkillByFamilyId(familyId)
            if not pro2 then
                pro2 = InheritSkillProxy.GetSkillProfess(familyId)
                local skill = InheritSkillItemData.new(familyId)
                self:AddInheritSkill(pro2, skill)
            end
        end
        for _, professData in pairs(self.inheritSkillProfessDatas) do
            professData:UpdateConditionSkills()
        end
        self.extendCostPoints = serverSkillData.inherit.extendpoints or 0
        self:InitCostPointAttr()
    end
end

function SkillSaveData:GetProfessionSkill()
    return self.professionSkillList
end

function SkillSaveData:GetBeingSkill()
    return self.beingSkillList
end

function SkillSaveData:GetBeingInfo(beingid)
    return self.beinginfo[beingid]
end

function SkillSaveData:GetUnusedSkillPoint()
    local masterSkillLeftPoint = 0
    if not self.masterSkillProfessData then
        return self.left_point + masterSkillLeftPoint
    end
    do
        local config = Table_JobLevel[self.jobLevel]
        if config and config.MasterLv and 0 < config.MasterLv then
            masterSkillLeftPoint = config.ShowLevel - self.masterSkillProfessData.points
        end
    end
    return self.left_point + masterSkillLeftPoint
end

function SkillSaveData:GetCurrentBeing()
    return self.curBeingID
end

function SkillSaveData:GetEquipedSkills()
    return self.equipedSkills
end

function SkillSaveData:GetEquipedAutoSkills()
    return self.equipedAutoSkills
end

function SkillSaveData:CreateProfessSkill(serverSkillData)
    local data, skill = nil
    local professSkill = SkillProfessData.new(serverSkillData.profession, serverSkillData.usedpoint)
    local shortCutAuto = ShortCutProxy.SkillShortCut.Auto
    for j = 1, #serverSkillData.items do
        data = serverSkillData.items[j]
        data.skipLeftCD = true
        skill = professSkill:UpdateSkill(data)
        if self:_CheckPosInShortCut(skill) then
            table.insert(self.equipedSkills, skill)
        end
        if 0 < skill:GetPosInShortCutGroup(shortCutAuto) then
            table.insert(self.equipedAutoSkills, skill)
        end
        if skill.profession == ProfessionProxy.CommonClass and not skill.learned then
            skill.learned = true
        end
        if skill.learned then
            self:LearnedSkill(skill)
        end
    end
    professSkill:SortSkills()
    return professSkill
end

function SkillSaveData:_CheckPosInShortCut(skill)
    if skill == nil then
        return false
    end
    do
        local _ShortCutEnum = ShortCutProxy.ShortCutEnum
        for k, v in pairs(_ShortCutEnum) do
            if 0 < skill:GetPosInShortCutGroup(v) then
                return true
            end
        end
    end
    return false
end

function SkillSaveData:AddProfessSkill(professSkill)
    self.professionSkillList[#self.professionSkillList + 1] = professSkill
    table.sort(self.professionSkillList,
        function(l, r)
            return l.profession < r.profession
        end)
end

function SkillSaveData:GetBeingsArray()
    local arrays = {}
    local hasSelect = false
    for k, v in pairs(self.beingSkillList) do
        arrays[#arrays + 1] = v
        if v.isSelect then
            hasSelect = true
        end
    end
    table.sort(arrays,
        function(l, r)
            return l.profession < r.profession
        end)
    if hasSelect == false and 0 < #arrays then
        arrays[1]:SetSelect(true)
    end
    return arrays
end

function SkillSaveData:LearnedSkill(skillItemData)
    local beings = self:GetSummonBeings(skillItemData.staticData)
    if beings and 0 < #beings then
        self:SetEnableBeings(beings, true)
    end
end

function SkillSaveData:GetSummonBeings(staticData)
    if not staticData then
        return
    end
    local Logic_Param = staticData.Logic_Param
    if Logic_Param then
        return Logic_Param.being_ids
    else
        return
    end
end

function SkillSaveData:SetEnableBeings(beingIDs, val)
    if not beingIDs then
        return
    end
    for i = 1, #beingIDs do
        local being = self:GetSkillBeingData(beingIDs[i])
        if being then
            being.isEnabled = val
        end
    end
end

function SkillSaveData:GetSkillBeingData(creatureID)
    if creatureID then
        return self.beingSkillList[creatureID]
    else
        return
    end
end

function SkillSaveData:GetUsedPoints()
    self.totalUsedPoint = 0
    for i = 1, #self.professionSkillList do
        if self.professionSkillList[i].points then
            self.totalUsedPoint = self.totalUsedPoint + self.professionSkillList[i].points
        end
    end
    if self.masterSkillProfessData then
        self.totalUsedPoint = self.totalUsedPoint + self.masterSkillProfessData.points
    end
    return self.totalUsedPoint
end

function SkillSaveData:GetCurrentEquipedSkillData(autoFill, shortCutID)
    if shortCutID == nil then
        shortCutID = ShortCutProxy.ShortCutEnum.ID1
    end
    if not autoFill then
        return
    end
    local equipedSkillData = {}
    for i = 1, ShortCutData.CONFIGSKILLNUM do
        local item = SkillItemData.new(0, i, nil, nil, nil, i)
        equipedSkillData[i] = item
    end
    local pos = nil
    for k, v in pairs(self.equipedSkills) do
        if autoFill then
            pos = v:GetPosInShortCutGroup(shortCutID)
            if pos ~= nil and pos ~= 0 then
                equipedSkillData[pos] = v
            end
        elseif not v.shadow then
            table.insert(equipedSkillData, v)
        end
    end
    return equipedSkillData
end

function SkillSaveData:ShortCutListIsEnable(id)
    return self.skillShortCut:ShortCutListIsEnable(id)
end

function SkillSaveData:SkillIsLocked(index, id)
    return self.skillShortCut:SkillIsLocked(index, id)
end

function SkillSaveData:AutoSkillIsLocked(index)
    return self.skillShortCut:AutoSkillIsLocked(index)
end

function SkillSaveData:GetLearnItemCost()
    local tbl = {}
    local skills, cost, icost = nil
    for i = 1, #self.professionSkillList do
        skills = self.professionSkillList[i].skills
        for j = i, #skills do
            if skills[j].learned then
                cost = Table_Skill[skills[j].id].ItemCost
                for i2 = 1, #cost do
                    icost = cost[i2]
                    if icost.id and icost.count then
                        tbl[icost.id] = tbl[icost.id] and tbl[icost.id] + icost.count or icost.count
                    end
                end
            end
        end
    end
    return tbl
end

function SkillSaveData:CreateMasterSkillProfessData(profession, unlockSkillIndex)
    local config = Table_Class[profession]
    if not config then
        return
    end
    if config.MasterSkills and config.MasterSkills ~= _EmptyTable then
        self.masterSkillProfessData = MasterSkillProfessData.new(profession, 0, true)
        for i = 1, #config.MasterSkills do
            local skillIds = config.MasterSkills[i]
            for j = 1, #skillIds do
                self.masterSkillProfessData:AddMasterSkill(skillIds[j], nil, i)
            end
        end
    end
    if not unlockSkillIndex
        or not config.LimitMasterSkills
        or config.LimitMasterSkills == _EmptyTable then
        return
    end
    if not self.masterSkillProfessData then
        self.masterSkillProfessData = MasterSkillProfessData.new(myProfess, 0, true)
    end
    self.masterSkillProfessData:SetUnlockLimitSkillIndex(unlockSkillIndex)
    for i = 1, #unlockSkillIndex do
        local skillIds = config.LimitMasterSkills[ unlockSkillIndex[i] ]
        if skillIds then
            for j = 1, #skillIds do
                self.masterSkillProfessData:AddExtraMasterSkill(skillIds[j], nil,
                    unlockSkillIndex[i])
            end
        end
    end
end

function SkillSaveData:GetMasterSkillProfessData()
    return self.masterSkillProfessData
end

function SkillSaveData:GetEquipMasterSkillFamilyId()
    return self.equipMasterSkillFamilyId
end

function SkillSaveData:AddInheritSkill(pro, skill)
    if not pro then
        return
    end
    local professData = self.inheritSkillProfessDatas[pro]
    if not professData then
        professData = InheritSkillProfessData.new(pro)
        self.inheritSkillProfessDatas[pro] = professData
    end
    professData:AddSkill(skill)
end

function SkillSaveData:AddLoadSkill(skill)
    if TableUtility.ArrayFindIndex(self.inheritLoadSkills, skill) == 0 then
        self.inheritLoadSkills[#self.inheritLoadSkills + 1] = skill
    end
end

function SkillSaveData:GetInheritSkillProfessDatas()
    local datas = {}
    for pro, professData in pairs(self.inheritSkillProfessDatas) do
        if not professData:IsEmpty() then
            datas[#datas + 1] = professData
        end
    end
    return datas
end

function SkillSaveData:GetInheritSkillLoadSkills()
    return self.inheritLoadSkills
end

function SkillSaveData:FindInheritSkillByFamilyId(familyId)
    for pro, professData in pairs(self.inheritSkillProfessDatas) do
        local skill = professData:FindSkill(familyId)
        if skill then
            return pro, skill
        end
    end
    return nil
end

function SkillSaveData:GetExtendedCostPoints()
    return self.extendCostPoints
end

local function sortFunc(l, r)
    local configl = Game.Config_PropName[l.name]
    local configr = Game.Config_PropName[r.name]
    return configl.id < configr.id
end

function SkillSaveData:GetTotalCostPointAttrs(costPoint)
    if #self.extendCostPointBuffEffects < costPoint then
        return
    end
    local attrs = self.extendCostPointBuffEffects[#self.extendCostPointBuffEffects]
    local curAttrs = self.extendCostPointBuffEffects[costPoint]
    local datas = self.extendCostPointAttrs[costPoint]
    if datas then
        return datas
    end
    datas = {}
    self.extendCostPointAttrs[costPoint] = datas
    for k in pairs(attrs) do
        local data = {}
        data.name = k
        data.value = curAttrs and curAttrs[k] and curAttrs[k] or 0
        datas[#datas + 1] = data
    end
    table.sort(datas, sortFunc)
    return datas
end

function SkillSaveData:InitCostPointAttr()
    local extendPointCost = GameConfig.SkillInherit and GameConfig.SkillInherit.PointExtendCost
    if not extendPointCost then
        return
    end
    do
        local buffEffects = {}
        for i = 1, #extendPointCost do
            self.extendCostPointBuffEffects[i] = {}
            self.extendCostPointCurBuffEffect[i] = {}
            local config = extendPointCost[i]
            if config.Buffs then
                for _, buffId in ipairs(config.Buffs) do
                    local buffConf = Table_Buffer[buffId]
                    for k, v in pairs(buffConf.BuffEffect) do
                        if Game.Config_PropName[k] then
                            buffEffects[k] = buffEffects[k] or 0
                            buffEffects[k] = buffEffects[k] + v
                            self.extendCostPointCurBuffEffect[i][k] = buffEffects[k]
                        end
                    end
                end
                for k, v in pairs(buffEffects) do
                    self.extendCostPointBuffEffects[i][k] = v
                end
            end
        end
    end
end
