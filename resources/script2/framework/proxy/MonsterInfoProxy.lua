-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/MonsterInfoProxy.txt

MonsterInfoProxy = class("MonsterInfoProxy", pm.Proxy)
MonsterInfoProxy.Instance = nil
MonsterInfoProxy.NAME = "MonsterInfoProxy"

function MonsterInfoProxy:ctor(proxyName, data)
    self.proxyName = proxyName or MonsterInfoProxy.NAME
    if MonsterInfoProxy.Instance == nil then
        MonsterInfoProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function MonsterInfoProxy:Init()
    self.curWeekMonsterInfo = {}
    self.nextWeekMonsterInfo = {}
end

function MonsterInfoProxy:RecvMonsterBatchInfo(data)
    local curMonsterIds = data.curmonsterids
    local nextMonsterIds = data.nextmonsterids
    if curMonsterIds and 0 < #curMonsterIds then
        for i = 1, #curMonsterIds do
            local id = curMonsterIds[i]
            self.curWeekMonsterInfo[#self.curWeekMonsterInfo + 1] = id
        end
    end
    if not nextMonsterIds or not (0 < #nextMonsterIds) then
        return
    end
    for i = 1, #nextMonsterIds do
        local id = nextMonsterIds[i]
        self.nextWeekMonsterInfo[#self.nextWeekMonsterInfo + 1] = id
    end
end

function MonsterInfoProxy:GetCurMonsterBatchInfo()
    if not self.curWeekMonsterInfo or not (0 < #self.curWeekMonsterInfo) then
        return
    else
        return self.curWeekMonsterInfo
    end
end

function MonsterInfoProxy:GetNextMonsterBatchInfo()
    if not self.nextWeekMonsterInfo or not (0 < #self.nextWeekMonsterInfo) then
        return
    else
        return self.nextWeekMonsterInfo
    end
end
