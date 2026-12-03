-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/SkillPrecond/SkillReplacePrecondCheck.txt

autoImport("SkillPrecondCheck")
SkillReplacePrecondCheck = class("SkillReplacePrecondCheck", SkillPrecondCheck)

function SkillReplacePrecondCheck:Init()
    self.notFitReasonType = {}
    self.checkReason = ConditionCheck.new()
    self.checkReason:SetReason(SkillPrecondCheck.CheckReason.Skill)
    local id = self.skillItemData and self.skillItemData:GetID() or 0
    self.skillItemData = SkillItemData.new(id)
end

function SkillReplacePrecondCheck:ReInitBySkillItemData(skillItemData)
    local staticID = skillItemData:GetID()
    if staticID ~= self.curSkillStaticID or not self.conditionCheck then
        self.skillItemData:Reset(staticID, skillItemData.pos, nil, nil, skillItemData.sourceId)
        self:ReInit()
        self.curSkillStaticID = staticID
        return
    end
    self.conditionCheck:Reset()
end

function SkillReplacePrecondCheck:ReInit()
    local staticData = self.skillItemData:GetStaticData()
    if staticData then
        TableUtility.TableClear(self.notFitReasonType)
        self:SetSkillStaticData(staticData)
        self.skillItemData:SetFitPreCond(true)
        return
    else
        return
    end
end

function SkillReplacePrecondCheck:SetCheckReason(reason)

end

function SkillReplacePrecondCheck:RemoveCheckReason(reason)

end
