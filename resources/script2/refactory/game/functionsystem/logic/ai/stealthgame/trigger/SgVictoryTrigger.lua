-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/AI/StealthGame/Trigger/SgVictoryTrigger.txt

autoImport("SgBaseTrigger")
SgVictoryTrigger = class("SgVictoryTrigger", SgBaseTrigger)

function SgVictoryTrigger:onExecute()
    self:showEffect(true)
    if 0 == self.m_plotID or "" == self.m_plotID or self.m_plotID == nil then
        ServiceNUserProxy.Instance:ReturnToHomeCity()
    else
        local function playEnd(result)
            ServiceNUserProxy.Instance:ReturnToHomeCity()
        end

        Game.PlotStoryManager:Start_PQTLP(self.m_plotID, playEnd, nil, nil, false, nil, false)
    end
    redlog("胜利触发器" .. self.m_plotID)
end
