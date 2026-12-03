-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/AI/Creature/AI_CreatureWalkFollow.txt

autoImport("IdleAIManager")
AI_CreatureWalkFollow = class("AI_CreatureWalkFollow", AI_Creature)

function AI_CreatureWalkFollow:Construct(creature)
    AI_CreatureWalkFollow.super.Construct(self, creature)
    self.idleAIManager:PushAI(IdleAI_WalkFollow.new())
end

local idleAIManagerUpdate = IdleAIManager.Update

function AI_CreatureWalkFollow:_Idle(time, deltaTime, creature)
    if self.idle then
        self.idleElapsed = self.idleElapsed + deltaTime
    else
        self.idle = true
        self.idleElapsed = 0
    end
    idleAIManagerUpdate(self.idleAIManager, self.idleElapsed, time, deltaTime, creature)
    return true
end
