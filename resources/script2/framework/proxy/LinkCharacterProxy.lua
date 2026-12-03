-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/LinkCharacterProxy.txt

LinkCharacterProxy = class("LinkCharacterProxy", pm.Proxy)
LinkCharacterProxy.Instance = nil

function LinkCharacterProxy:ctor(proxyName, data)
    self.proxyName = proxyName or "LinkCharacterProxy"
    if LinkCharacterProxy.Instance == nil then
        LinkCharacterProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function LinkCharacterProxy:Init()
    self:InitCfgs()
end

function LinkCharacterProxy:InitCfgs()
    self.staticCfgs = {}
    self.questIdMap = {}
    if not GameConfig.LinkCharacter then
        return
    end
    for _, cfg in pairs(GameConfig.LinkCharacter) do
        self.staticCfgs[cfg.CharacterID] = cfg
        self.questIdMap[cfg.QuestID] = true
    end
end

local arr = { 0, 0.88, 0 }
local arr2 = { 0, 0, 0 }
local initialOrthographicSize = 1

function LinkCharacterProxy:SetCurrentCharacter(charId)
    self.curCharCfg = charId and self.staticCfgs[charId]
    if not self.curCharCfg then
        return
    end
    do
        local pCfg = self.curCharCfg.CameraPosition or arr
        local rCfg = self.curCharCfg.CameraRotation or arr2
        local osCfg = self.curCharCfg.OrthographicSize or initialOrthographicSize
        UIModelCameraTrans.LinkCharacter.position = Vector3(pCfg[1], pCfg[2], pCfg[3])
        UIModelCameraTrans.LinkCharacter.rotation = Quaternion.Euler(rCfg[1], rCfg[2], rCfg[3])
        UIModelCameraTrans.LinkCharacter.orthographicSize = osCfg
    end
end

function LinkCharacterProxy:GetCurrentCharacterConfig()
    self:CheckValidity()
    return self.curCharCfg
end

function LinkCharacterProxy:CheckValidity()
    if not self.curCharCfg then
        return
    end
    local result = MyselfProxy.Instance:RoleLevel()
    local mapId = SceneProxy.Instance:GetCurMapID()
    if not self.curCharCfg.QuestLv or not (result < self.curCharCfg.QuestLv) then
        if not self.curCharCfg.QuestMap
            or not (0 < TableUtility.ArrayFindIndex(self.curCharCfg.QuestMap, mapId)) then
            return
        end
    end
    self.curCharCfg = nil
end

function LinkCharacterProxy:CheckIsQuestIdOfLinkCharacter(questId)
    return self.questIdMap[questId] or false
end
