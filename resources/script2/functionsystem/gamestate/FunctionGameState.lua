-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/GameState/FunctionGameState.txt

autoImport("EventDispatcher")
autoImport("LStateMachine")
autoImport("GameLoadSceneState")
autoImport("GameEnteredSceneState")
autoImport("GameAfterLoadSceneState")
FunctionGameState = class("FunctionGameState", EventDispatcher)

function FunctionGameState.Me()
    if nil == FunctionGameState.me then
        FunctionGameState.me = FunctionGameState.new()
    end
    return FunctionGameState.me
end

function FunctionGameState:ctor()
    self.stateMachine = LStateMachine.new()
    self.loadState = GameLoadSceneState.new()
    self.enteredSceneState = GameEnteredSceneState.new()
    self.afterLoadedState = GameAfterLoadSceneState.new()
end

function FunctionGameState:Reset()

end

function FunctionGameState:NeedLoadScene(data)
    EventManager.Me():DispatchEvent(ServiceEvent.PlayerMapChange, data.mapID)
    local mapInfo = SceneProxy.Instance:GetMapInfo(data.mapID)
    if mapInfo == nil then
        error("未找到地图id:" .. data.mapID .. "的信息")
    else
        data.mapName = "Scene" .. mapInfo.NameEn
    end
    if SceneProxy.Instance:IsCurrentScene(data) ~= true then
        SceneProxy.Instance:AddLoadingScene(data)
        self.stateMachine:SwitchState(self.loadState)
        return
    end
    if SceneProxy.Instance.currentScene.loaded ~= false then
        self.stateMachine:SwitchState(self.loadState)
        return
    end
    local lastNeedLoad = SceneProxy.Instance:GetLastNeedLoad()
    if lastNeedLoad then
        SceneProxy.Instance:RemoveNeedLoad(2)
    end
end

function FunctionGameState:AfterLoadScene()
    self.stateMachine:SwitchState(self.afterLoadedState)
end

function FunctionGameState:EnteredScene()
    self.stateMachine:SwitchState(self.enteredSceneState)
end
