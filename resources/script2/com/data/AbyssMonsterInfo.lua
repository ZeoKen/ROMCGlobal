-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/AbyssMonsterInfo.txt

AbyssMonsterInfo = class("AbyssMonsterInfo")

function AbyssMonsterInfo:ctor(mapstepid, unique)
    self.mapstepid = mapstepid
    self.unique = unique
end

function AbyssMonsterInfo:UpdateBossProgress(serverdata)
    self.npcID = serverdata.npcid
    self.summon_process = serverdata.summon_process
    if not self.unique then
        return
    end
    local npcs = NSceneNpcProxy.Instance:FindNpcByUniqueId(self.unique)
    if not npcs or not npcs[1] then
        return
    end
    local npc = npcs[1]
    local roleTopUI = npc:GetSceneUI().roleTopUI
    if roleTopUI then
        roleTopUI:UpdateSummonProgress(self.summon_process, self.npcID)
        return
    else
        return
    end
end

function AbyssMonsterInfo:SetPos(pos)
    self.pos = pos
end

function AbyssMonsterInfo:GetPos()
    return self.pos
end

function AbyssMonsterInfo:GetSummonProgress()
    return self.npcID, self.summon_process
end
