-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Util/ConditionUtil.txt

ConditionUtil = {}
ConditionUtil.CostType = { SkillPoint = 1 }

function ConditionUtil.Init()
    if not ConditionUtil.inited then
        ConditionUtil.inited = true
        ConditionUtil.SkillCheck = {
            {
                checkParam = "allquestid",
                func = ConditionUtil.SkillCheckTask,
                params = ConditionUtil.GetQuestParams,
                fit = ZhString.SkillTip_FitQuest,
                notfit = ZhString.SkillTip_NeedFitQuest
            },
            {
                checkParam = "joblv",
                func = ConditionUtil.SkillCheckJobLevel,
                params = ConditionUtil.GetJobLVParams,
                fit = ZhString.SkillTip_FitJobLV,
                notfit = ZhString.SkillTip_NeedFitJobLV
            },
            {
                checkParam = "skillid",
                func = ConditionUtil.SkillCheckSkill,
                params = ConditionUtil.GetSkillParams,
                fit = ZhString.SkillTip_SkillLV,
                notfit = ZhString.SkillTip_NeedSkillLV
            },
            {
                checkParam = "riskid",
                func = ConditionUtil.SkillCheckRisk,
                params = ConditionUtil.GetRiskParams,
                fit = ZhString.SkillTip_FitRisk,
                notfit = ZhString.SkillTip_NeedFitRisk
            },
            {
                checkParam = "skills",
                func = ConditionUtil.SkillCheckSkill,
                params = ConditionUtil.GetSkillParams,
                fit = ZhString.SkillTip_SkillLV,
                notfit = ZhString.SkillTip_NeedSkillLV
            }
        }
    end
end

function ConditionUtil.SkillCheckJobLevel(skilldata)
    local myJobLevel = MyselfProxy.Instance:JobLevel()
    return skilldata.Contidion.joblv <= myJobLevel
end

function ConditionUtil.SkillCheckTask(quest)
    return QuestProxy.Instance:isQuestComplete(quest)
end

function ConditionUtil.SkillCheckSkill(skilldata, index)
    if FunctionSkillSimulate.Me().isIsSimulating then
        local simulateSkill = nil
        if index then
            simulateSkill = SimulateSkillProxy.Instance:GetSimulateSkill(math.floor(skilldata.Contidion.skills[index]
                / 1000))
            local ok
            if simulateSkill == nil then
                ok = false
            else
                ok = simulateSkill.learned and simulateSkill.id >= skilldata.Contidion.skills[index]
            end
            return ok
        end
        simulateSkill = SimulateSkillProxy.Instance:GetSimulateSkill(math.floor(skilldata.Contidion.skillid
            / 1000))
        local ok
        if simulateSkill == nil then
            ok = false
        else
            ok = simulateSkill.learned and simulateSkill.id >= skilldata.Contidion.skillid
        end
        return ok
    elseif index then
        return SkillProxy.Instance:HasLearnedSkill(skilldata.Contidion.skills[index])
    else
        return SkillProxy.Instance:HasLearnedSkill(skilldata.Contidion.skillid)
    end
end

function ConditionUtil.SkillCheckRisk(skilldata)
    local myAppelationID = MyselfProxy.Instance:GetCurManualAppellation().id
    return skilldata.Contidion.riskid <= myAppelationID
end

function ConditionUtil.CondStrHelper(cond, config, param, showFittedCond, breakOnNotFit, class,
    index)
    if config.func(param, index) then
        if showFittedCond and not breakOnNotFit then
            cond = cond .. string.format(config.fit, config.params(param, class, index)) .. "\n"
        end
    else
        cond = cond .. string.format(config.notfit, config.params(param, class, index))
        if breakOnNotFit then
            return cond, true
        end
        cond = cond .. "\n"
    end
    return cond
end

function ConditionUtil.GetSkillConditionStr(skilldata, showFittedCond, breakOnNotFit, costType,
    class)
    ConditionUtil.Init()
    if not costType then
        costType = ConditionUtil.CostType.SkillPoint
    end
    local cond = ""
    local config, condition, needBreak = nil
    for i = 1, #ConditionUtil.SkillCheck do
        config = ConditionUtil.SkillCheck[i]
        if skilldata.Contidion then
            condition = skilldata.Contidion[config.checkParam]
        end
        if condition then
            if type(condition) == "table" then
                local flag = config.checkParam == "skills"
                for i2 = 1, #condition do
                    if flag then
                        cond, needBreak = ConditionUtil.CondStrHelper(cond, config, skilldata,
                            showFittedCond, breakOnNotFit, class, i2)
                    else
                        cond, needBreak = ConditionUtil.CondStrHelper(cond, config, condition[i2],
                            showFittedCond, breakOnNotFit, class)
                    end
                    if needBreak then
                        break
                    end
                end
            else
                cond, needBreak = ConditionUtil.CondStrHelper(cond, config, skilldata,
                    showFittedCond, breakOnNotFit, class)
            end
            if needBreak then
                break
            end
        end
    end
    return cond
end

function ConditionUtil.GetQuestParams(quest)
    return QuestProxy.Instance:getStaticDataById(quest).Name
end

function ConditionUtil.GetJobLVParams(skilldata, class)
    return ProfessionProxy.GetProfessionName(class, MyselfProxy.Instance:GetMySex()), Occupation.GetFixedJobLevel(skilldata.Contidion.joblv,
        class)
end

function ConditionUtil.GetSkillParams(skilldata, class, index)
    local skill = nil
    if index then
        skill = Table_Skill[ skilldata.Contidion.skills[index] ]
    else
        skill = Table_Skill[skilldata.Contidion.skillid]
    end
    return ProfessionProxy.GetProfessionName(class, MyselfProxy.Instance:GetMySex()), skill.NameZh, skill.Level
end

function ConditionUtil.GetRiskParams(skilldata)
    local appellation = Table_Appellation[skilldata.Contidion.riskid]
    if appellation then
        return appellation.Name
    else
        return "NULL"
    end
end
