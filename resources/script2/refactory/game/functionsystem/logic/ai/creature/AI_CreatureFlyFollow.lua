-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/AI/Creature/AI_CreatureFlyFollow.txt

autoImport("IdleAIManager")
AI_CreatureFlyFollow = class("AI_CreatureFlyFollow", AI_Creature)

function AI_CreatureFlyFollow:FlyFollow()
    self.idleAIManager:PushAI_Sort(IdleAI_FlyFollow.new())
end

function AI_CreatureFlyFollow:WalkFollow()
    self.idleAIManager:PushAI_Sort(IdleAI_WalkFollow.new())
end

local idleAIManagerUpdate = IdleAIManager.Update

function AI_CreatureFlyFollow:_Idle(time, deltaTime, creature)
    if self.idle then
        self.idleElapsed = self.idleElapsed + deltaTime
    else
        self.idle = true
        self.idleElapsed = 0
    end
    idleAIManagerUpdate(self.idleAIManager, self.idleElapsed, time, deltaTime, creature)
    return true
end
