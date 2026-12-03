-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Skill/InheritSkillProfessData.txt

autoImport("InheritSkillItemData")
InheritSkillProfessData = class("InheritSkillProfessData")

function InheritSkillProfessData:ctor(profession)
    self.profession = profession
    self.skills = {}
    self.conditionSkillMap = {}
end

function InheritSkillProfessData:AddSkill(skillItemData)
    self.skills[#self.skills + 1] = skillItemData
    if skillItemData.inheritStaticData and skillItemData.inheritStaticData.Condition then
        self.conditionSkillMap[skillItemData.sortID] = skillItemData.inheritStaticData.Condition
    end
end

function InheritSkillProfessData:RemoveSkill(skillItemData)
    TableUtility.ArrayRemove(self.skills, skillItemData)
end

function InheritSkillProfessData:FindSkill(familyId)
    return TableUtility.ArrayFindByPredicate(self.skills,
        function(v, args)
            return v.sortID == args
        end,
        familyId)
end

local function sortFunc(l, r)
    if l.isInherited ~= r.isInherited then
        return l.isInherited
    end
    if l.isInherited then
        if l.inheritStaticData.Quality == r.inheritStaticData.Quality then
            return l.id < r.id
        else
            return l.inheritStaticData.Quality > r.inheritStaticData.Quality
        end
    end
    if l.isUnlock ~= r.isUnlock then
        return l.isUnlock
    end
    if not l.isUnlock then
        local lpro = InheritSkillProxy.GetSkillProfess(l.sortID)
        local rpro = InheritSkillProxy.GetSkillProfess(r.sortID)
        if lpro ~= rpro then
            return lpro < rpro
        end
    end
    if l.inheritStaticData.Quality == r.inheritStaticData.Quality then
        return l.id < r.id
    else
        return l.inheritStaticData.Quality > r.inheritStaticData.Quality
    end
end

function InheritSkillProfessData:GetSkills()
    table.sort(self.skills, sortFunc)
    return self.skills
end

function InheritSkillProfessData:IsEmpty()
    return #self.skills == 0
end

function InheritSkillProfessData:UpdateConditionSkills()
    for familyId, condition in pairs(self.conditionSkillMap) do
        local skillItemData = self:FindSkill(familyId)
        if skillItemData then
            local conditionFamilyId = condition // 1000
            local conditionLevel = condition % 1000
            local conditionSkill = self:FindSkill(conditionFamilyId)
            if conditionSkill then
                if conditionSkill.level < conditionLevel then
                    skillItemData:SetUnlock(false)
                else
                    skillItemData:SetUnlock(true)
                end
            end
        end
    end
end
