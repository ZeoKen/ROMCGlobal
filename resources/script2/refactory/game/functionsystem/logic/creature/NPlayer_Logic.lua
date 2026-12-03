-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/Creature/NPlayer_Logic.txt

local SampleInterval = 0.1
local nextSampleTime = 0

function NPlayer.StaticUpdate(time, deltaTime)
    if nextSampleTime <= time then
        nextSampleTime = time + SampleInterval
    end
end

function NPlayer:Logic_SamplePosition(time)
    if time < nextSampleTime then
        self.logicTransform:SamplePosition()
    end
end

function NPlayer:Logic_PeakEffect()
    return false
end
