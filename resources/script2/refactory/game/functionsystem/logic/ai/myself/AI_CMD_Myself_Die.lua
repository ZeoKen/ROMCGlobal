-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/AI/Myself/AI_CMD_Myself_Die.txt

AI_CMD_Myself_Die = {}
local Duration = 2
local waitForActionCmd = nil

local function OnActionFinished(creatureGUID, cmdInstanceID)
    if nil ~= waitForActionCmd and waitForActionCmd.instanceID == cmdInstanceID then
        waitForActionCmd.args[3] = true
        waitForActionCmd = nil
    end
end

function AI_CMD_Myself_Die:Construct(args)
    self.args[1] = args[2]
    return 1
end

function AI_CMD_Myself_Die:Deconstruct()

end

function AI_CMD_Myself_Die:Start(time, deltaTime, creature)
    FunctionSystem.InterruptMyMissionCommand()
    creature:Logic_DeathBegin()
    if creature:IsDeadCanMove() then
        creature:Logic_DeathEnd()
        return true
    end
    local dieActionName = Asset_Role.ActionName.Die
    local assetRole = creature.assetRole
    if assetRole:HasActionRaw(dieActionName) then
        local params = Asset_Role.GetPlayActionParams(dieActionName)
        if self.args[1] then
            params[4] = 1
            creature:Logic_DeathEnd()
            creature:Logic_PlayAction(params, true)
        else
            params[6] = true
            params[7] = OnActionFinished
            params[8] = self.instanceID
            if creature:Logic_PlayAction(params, true) then
                waitForActionCmd = self
                self.args[2] = time + Duration
                self.args[3] = false
            else
                creature:Logic_DeathEnd()
            end
        end
        Asset_Role.ClearPlayActionParams(params)
    else
        creature:Logic_DeathEnd()
    end
    return true
end

function AI_CMD_Myself_Die:End(time, deltaTime, creature)
    if waitForActionCmd == self then
        waitForActionCmd = nil
    end
end

function AI_CMD_Myself_Die:Update(time, deltaTime, creature)
    if creature:IsDead() then
        if not self.args[3] then
            if nil == self.args[2] or not (self.args[2] < time) then
                return
            end
        end
        self.args[2] = nil
        self.args[3] = false
        if waitForActionCmd == self then
            waitForActionCmd = nil
        end
        creature:Logic_DeathEnd()
    else
        self:End(time, deltaTime, creature)
    end
end

function AI_CMD_Myself_Die.ToString()
    return "AI_CMD_Myself_Die", AI_CMD_Myself_Die
end
