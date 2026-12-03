-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/Creature/NFollowOwnerNpc.txt

NFollowOwnerNpc = reusableClass("NFollowOwnerNpc", NNpc)

function NFollowOwnerNpc:ctor()
    NFollowOwnerNpc.super.ctor(self, AI_CreatureFlyFollow)
end

function NFollowOwnerNpc:GetCreatureType()
    return Creature_Type.Npc
end

function NFollowOwnerNpc:Init(serverData, reinit)
    NFollowOwnerNpc.super.Init(self, serverData, reinit)
    self:InitAI()
end

function NFollowOwnerNpc:InitAssetRole()
    NFollowOwnerNpc.super.InitAssetRole(self)
    self.assetRole:SetColliderEnable(false)
end

function NFollowOwnerNpc:InitAI()
    self:SetPauseAI(false)
    self.ai:FlyFollow()
end

function NFollowOwnerNpc:SetPauseAI(isTrue)
    if isTrue then
        if not self.ai.idleAIManager:IsPausing() then
            self.ai.idleAIManager:Pause()
        end
    elseif self.ai.idleAIManager:IsPausing() then
        self.ai.idleAIManager:Resume()
    end
end

function NFollowOwnerNpc:DoConstruct(asArray, serverData)
    NFollowOwnerNpc.super.DoConstruct(self, asArray, serverData)
end

function NFollowOwnerNpc:SetMaster(masterCreature)
    self.masterCreature = masterCreature
    if self.masterCreature == nil then
        self:SetPauseAI(true)
    else
        self:SetWeakData("CreatureFollowTarget", self.masterCreature)
    end
    if self.assetRole == nil or self.masterCreature == nil then
        return
    end
    do
        local targetDis = 1
        local pos, dir, rad, offsetX, offsetZ
        if not self.data or not self.data.staticData then
            pos = self.masterCreature:GetPosition()
            dir = self.masterCreature:GetAngleY()
            rad = math.rad(dir)
            offsetX = targetDis * math.sin(rad)
            offsetZ = targetDis * math.cos(rad)
            pos[1] = pos[1] + offsetX
            pos[3] = pos[3] + offsetZ
            self.assetRole:SetPosition(pos)
            return
        end
        local followData = Table_NPCFollow[self.data.staticData.id]
        if followData and followData.FollowDistance_Start then
            targetDis = followData.FollowDistance_Start
        end
        pos = self.masterCreature:GetPosition()
        dir = self.masterCreature:GetAngleY()
        rad = math.rad(dir)
        offsetX = targetDis * math.sin(rad)
        offsetZ = targetDis * math.cos(rad)
        pos[1] = pos[1] + offsetX
        pos[3] = pos[3] + offsetZ
        self.assetRole:SetPosition(pos)
    end
end
