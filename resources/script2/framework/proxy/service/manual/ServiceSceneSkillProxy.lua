-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceSceneSkillProxy.txt

autoImport("ServiceSceneSkillAutoProxy")
ServiceSceneSkillProxy = class("ServiceSceneSkillProxy", ServiceSceneSkillAutoProxy)
ServiceSceneSkillProxy.Instance = nil
ServiceSceneSkillProxy.NAME = "ServiceSceneSkillProxy"

function ServiceSceneSkillProxy:ctor(proxyName)
    if ServiceSceneSkillProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceSceneSkillProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceSceneSkillProxy.Instance = self
end
