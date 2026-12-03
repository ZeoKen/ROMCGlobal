-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GameStates/GameLoadSceneState.txt

autoImport("LState")
GameLoadSceneState = class("GameLoadSceneState", LState)

function GameLoadSceneState:Enter()
    if GameLoadSceneState.super.Enter(self) then
        printOrange("GameLoadSceneState Enter")
        local sceneData = SceneProxy.Instance:GetFirstNeedLoad()
        self:HandlePreLoad(sceneData)
        self:HandleLoad(sceneData)
    end
end

function GameLoadSceneState:Exit()
    printOrange("GameLoadSceneState Exit")
    self:ReInit()
end

function GameLoadSceneState:HandlePreLoad(sceneData)
    if not sceneData then
        return
    end
    local data = sceneData
    local mapInfo = SceneProxy.Instance:GetMapInfo(data.mapID)
    self:SetRaidID(data.dmapID, data.preview, mapInfo)
    if SceneProxy.Instance:IsCurrentScene(data) ~= true then
        FunctionCheck.Me():SetSyncMove(FunctionCheck.CannotSyncMoveReason.LoadingScene, false);
        ((FunctionMapEnd.Me())):Reset()
        MyselfProxy.Instance:ResetMyBornPos(data.pos.x, data.pos.y, data.pos.z)
        return
    end
    if SceneProxy.Instance.currentScene.loaded == true then
        self:ClearScene()
        FunctionChangeScene.Me():NotifyServerSceneLoaded(data.mapID)
        GameFacade.Instance:sendNotification(LoadSceneEvent.FinishLoad)
        MyselfProxy.Instance:ResetMyPos(data.pos.x, data.pos.y, data.pos.z);
        ((FunctionGameState.Me())):EnteredScene()
        return
    else
        return
    end
end

function GameLoadSceneState:HandleLoad(sceneData)
    if sceneData then
        self:StartLoad()
    else
        ((FunctionGameState.Me())):EnteredScene()
    end
end

function GameLoadSceneState:StartLoad()
    if SceneProxy.Instance:CanLoad() then
        ((FunctionBGMCmd.Me())):ResetDefault()
        self:ClearScene(true)
        SceneProxy.Instance:StartLoadFirst()
    end
end

function GameLoadSceneState:SetRaidID(raidID, playSceneAnim, mapInfo)

end

function GameLoadSceneState:ClearScene(loadOtherScene)
    if loadOtherScene then
        GameFacade.Instance:sendNotification(SceneUserEvent.SceneRemoveRoles,
            { MyselfProxy.Instance.myself });
        ((FunctionCameraEffect.Me())):Shutdown();
        ((FunctionCameraAdditiveEffect.Me())):Shutdown();
        ((FunctionMapEnd.Me())):BeginIgnoreAreaTrigger()
    end
    SceneObjectProxy.ClearAll()
end
