-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/StateMachine/LStateMachine.txt

autoImport("LState")
autoImport("LStack")
autoImport("EventDispatcher")
LStateMachine = class("LStateMachine", EventDispatcher)

function LStateMachine:ctor()
    self:Reset()
end

function LStateMachine:Reset()
    self:SetCurrentState(nil)
    self.previousState = nil
    self.onStateChange = nil
end

function LStateMachine:SetOnStateChange(func, owner)
    self.onStateChange = { call = func, owner = owner }
end

function LStateMachine:SetCurrentState(state)
    if state == self.currentState then
        if not self.currentState or state.class == self.currentState.class then
            if self.currentState then
                self.currentState:Reset()
            end
            return
        end
    end
    self.previousState = self.currentState
    if self.currentState then
        self.currentState:Exit()
    end
    self.currentState = state
    if self.onStateChange then
        self.onStateChange.func(self.onStateChange.owner, self.previousState, self.currentState)
    end
    if self.currentState then
        self.currentState:Enter()
    end
end

function LStateMachine:SwitchState(state)
    self:SetCurrentState(state)
end

function LStateMachine:Exit()
    self:Reset()
end
