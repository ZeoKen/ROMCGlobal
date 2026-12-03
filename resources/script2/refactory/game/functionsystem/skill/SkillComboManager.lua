-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Skill/SkillComboManager.txt

SkillComboManager = class("SkillComboManager")
local State = { Launch = 1, End = 2, Interrupt = 3 }
local SkillAutoReplaceID = {
    [2010] = { 2011, 2012, 2013 },
    [2400] = { 2410, 2412, 2428, 2430 },
    [2503] = { 2515, 2516, 2517 },
    [2523] = { 2524, 2525, 2526 },
    [2731] = { 2732, 2733, 2734 }
}
local SkillComboChainGroups = { [2010] = { 2011, 2012 } }

local function GetComboChainGroupContent(groupID)
    local groups = GameConfig.SkillComboChainGroups or SkillComboChainGroups
    local item = groups[groupID]
    if item then
        return item
    end
    item = (GameConfig.SkillAutoReplaceID or SkillAutoReplaceID)[groupID]
    return item
end

local KickSkillReplaceID = 2400
local ThanatosComboID = 2503
local ThanatosComboID2 = 2523

function SkillComboManager:ctor()
    self.state = nil
    self.skillid = nil
    self.autoReplaceSortID = nil
    self.allowAutoInterrupt = nil
    self.kickSkillID = 0
    self:InitAutoReplaceSkill()
    EventManager.Me():AddEventListener(AutoBattleManagerEvent.StateChanged, self.AutoBattle, self)
end

function SkillComboManager:Reset()
    self.skillid = nil
end

function SkillComboManager:OnLaunch(skillid)
    self.state = State.Launch
end

function SkillComboManager:OnEnd(skillid, autoInterrupt)
    self.state = State.End
    local sortid = self:GetSortID(skillid)
    local parentid = self.autoReplaceSkill[sortid]
    if autoInterrupt and self.allowAutoInterrupt then
        if ThanatosComboID == parentid or ThanatosComboID2 == parentid then
            return false
        end
        self.skillid = self:GetReplaceSkillID(skillid)
        if self.skillid ~= nil then
            self:AutoReplaceSkill(skillid, self.skillid)
        end
    end
    local _waitForComboID = Game.SkillClickUseManager:GetWaitForCombo()
    if not _waitForComboID then
        self:ResetReplaceSkill()
        self:Reset()
    end
end

function SkillComboManager:OnInterrupt(skillid)
    self.state = State.Interrupt
    self:UseSkill(skillid)
end

function SkillComboManager:PushSkill(skillid)
    if self.state ~= State.Launch and self.state ~= State.Interrupt then
        return false
    end
    local sortid = self:GetSortID(skillid)
    local parentid = self.autoReplaceSkill[sortid]
    if KickSkillReplaceID == parentid and skillid // 1000 ~= KickSkillReplaceID then
        return false
    end
    if ThanatosComboID == parentid or ThanatosComboID2 == parentid then
        return false
    end
    if self.skillid ~= nil then
        return true
    end
    self.skillid = self:GetReplaceSkillID(skillid)
    self:UseSkill(skillid)
    return self.skillid ~= nil
end

function SkillComboManager:CanPushSkill(skillid)
    if self.state ~= State.Launch and self.state ~= State.Interrupt then
        return false
    end
    if self.skillid ~= nil then
        return true
    end
    self.skillid = self:GetReplaceSkillID(skillid)
    return self.skillid ~= nil
end

function SkillComboManager:UseSkill(skillid)
    if self.skillid == nil then
        return false
    end
    if self.state ~= State.Interrupt and self.state ~= State.End then
        return false
    end
    local replaceskillid = self:AutoReplaceSkill(skillid, self.skillid)
    if replaceskillid == nil then
        return false
    end
    Game.Myself:Client_UseSkill(replaceskillid)
    return true
end

function SkillComboManager:AutoBattle()
    self.allowAutoInterrupt = Game.AutoBattleManager.on
end

function SkillComboManager:InitAutoReplaceSkill()
    local autoReplaceSkill = {}
    local pairs2 = pairs
    local value = GameConfig.SkillAutoReplaceID or SkillAutoReplaceID
    for k, v in pairs2(value) do
        autoReplaceSkill[k] = k
        for i = #v, 1, -1 do
            autoReplaceSkill[ v[i] ] = k
        end
    end
    self.autoReplaceSkill = autoReplaceSkill
end

function SkillComboManager:AutoReplaceSkill(skillid, replaceskillid)
    local sortid = self:GetSortID(skillid)
    local parentid = self.autoReplaceSkill[sortid]
    if parentid then
        local replaceskillid2 = self:SetReplaceSkill(parentid, replaceskillid)
        self.autoReplaceSortID = parentid
        return replaceskillid2
    else
        return
    end
end

function SkillComboManager:ResetReplaceSkill()
    if self.skillid ~= nil then
        return
    end
    local autoReplaceSortID = self.autoReplaceSortID
    if autoReplaceSortID == nil then
        return
    end
    self:SetReplaceSkill(autoReplaceSortID)
    self.autoReplaceSortID = nil
end

function SkillComboManager:SetReplaceSkill(sortid, replaceskillid)
    local skillid, skillitem = self:GetSkillID(sortid)
    if skillitem ~= nil then
        if replaceskillid == nil then
            skillitem:SetReplaceID(0)
        else
            skillitem:SetReplaceID(skillid == replaceskillid and 0 or replaceskillid)
        end
    end
    local myselfData = Game.Myself.data
    if skillid == replaceskillid or skillid ~= myselfData.normalAtkID then
        myselfData:SetReplaceNormalAtkID()
    else
        myselfData:SetReplaceNormalAtkID(replaceskillid)
    end
    return replaceskillid
end

function SkillComboManager:GetComboChainConfig(parentid)
    local map = Game.Myself.data:GetBuffTypes(BuffType.ChangeComboChain)
    if map then
        for buffID, _ in pairs(map) do
            local buffInfo = Table_Buffer[buffID]
            local changeConfig = buffInfo
                and buffInfo.BuffEffect
                and buffInfo.BuffEffect.combo_change
            if changeConfig and changeConfig.ori == parentid then
                local overrideContent = GetComboChainGroupContent(changeConfig.override)
                if overrideContent then
                    return overrideContent
                end
            end
        end
    end
    return (GameConfig.SkillAutoReplaceID or SkillAutoReplaceID)[parentid]
end

function SkillComboManager:GetReplaceSkillID(skillid)
    local sortid = self:GetSortID(skillid)
    local parentid = self.autoReplaceSkill[sortid]
    if not parentid then
        return nil
    end
    local config = self:GetComboChainConfig(parentid)
    if KickSkillReplaceID == parentid then
        return self:GetSkillID(KickSkillReplaceID)
    end
    if sortid == parentid then
        if ThanatosComboID ~= parentid and ThanatosComboID2 ~= parentid then
            return self:GetSkillID(config[1])
        end
        if not self:CheckComboCondition(skillid) then
            return self:GetSkillID(parentid)
        end
        local _, currentID = Game.SkillClickUseManager:GetWaitForCombo()
        return self:GetSkillID(currentID and currentID // 1000 or config[1])
    end
    local rawIndex = TableUtility.ArrayFindIndex(config, sortid)
    if rawIndex == 0 then
        return self:GetSkillID(parentid)
    end
    local index = rawIndex + 1
    if #config < index then
        return self:GetSkillID(parentid)
    end
    if ThanatosComboID ~= parentid and ThanatosComboID2 ~= parentid then
        return self:GetSkillID(config[index])
    end
    if self:CheckComboCondition(skillid) then
        return self:GetSkillID(config[index])
    else
        return self:GetSkillID(parentid)
    end
end

function SkillComboManager:GetSortID(skillid)
    return math.floor(skillid / 1000)
end

function SkillComboManager:GetSkillID(sortid)
    local skillitem = SkillProxy.Instance:GetLearnedSkillBySortID(sortid)
    if skillitem == nil then
        return sortid * 1000 + 1
    else
        return skillitem.id, skillitem
    end
end

function SkillComboManager:RecvTriggerKickSkillSkillCmd(skillid)
    if not ProfessionProxy.IsTaekwon() then
        return
    end
    if not skillid or skillid == 0 then
        self.kickSkillID = nil
    else
        self.kickSkillID = skillid
    end
end

function SkillComboManager:GetTriggerKickSkillID()
    return self.kickSkillID
end

function SkillComboManager:CheckComboCondition(skillid)
    local skillinfo = Game.LogicManager_Skill:GetSkillInfo(skillid)
    if not skillinfo then
        return false
    end
    local conditinSkillID = skillinfo:GetComboConditionSkill()
    if conditinSkillID then
        return SkillProxy.Instance:HasLearnedSkillBySort(conditinSkillID)
    else
        return true
    end
end
