-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/StateMachine/LState.txt

LState = class("LState")

function LState:ctor()
    self:ReInit()
end

function LState:ReInit()
    self.running = false
end

function LState:AllowInterruptedBy(other)
    return self:DoAllowInterruptedBy(other)
end

function LState:DoAllowInterruptedBy(other)
    return not self.running
end

function LState:Reset()

end

function LState:Enter()
    if self.running then
        return false
    end
    self.running = true
    return true
end

function LState:Exit()
    self:ReInit()
end
