-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GameStates/GameAfterLoadSceneState.txt

autoImport("LState")
GameAfterLoadSceneState = class("GameAfterLoadSceneState", LState)

function GameAfterLoadSceneState:Enter()
    if not GameAfterLoadSceneState.super.Enter(self) then
        return
    end
    printOrange("GameAfterLoadSceneState Enter")
    do
        local data = SceneProxy.Instance:GetFirstNeedLoad()
        if not data then
            return
        end
        local sceneQueue = SceneProxy.Instance:FinishLoadScene(data)
        if sceneQueue == nil or #sceneQueue == 0 then
            self:TotalFinishLoad(data)
        else
            GameFacade.Instance:sendNotification(LoadingSceneView.ServerReceiveLoaded)
        end
    end
end

function GameAfterLoadSceneState:Exit()
    printOrange("GameAfterLoadSceneState Exit")
    self:ReInit()
end

function GameAfterLoadSceneState:TotalFinishLoad(sceneInfo)
    printRed(string.format("send change map: %d", sceneInfo.mapID))
    if Scene.Instance then
        Scene.Instance.ID = sceneInfo.mapID
    end
    printRed(string.format("TotalFinishLoad raid: %s", tostring(sceneInfo.dmapID)))
    if nil == sceneInfo.dmapID or not (0 < sceneInfo.dmapID) then
        FunctionChangeScene.Me():NotifyServerSceneLoaded(sceneInfo.mapID)
        GameFacade.Instance:sendNotification(UIEvent.ShowUI, { viewname = "MainView" })
        GameFacade.Instance:sendNotification(LoadSceneEvent.FinishLoad);
        ((FunctionDungen.Me())):HandleSceneLoaded();
        ((FunctionMapEnd.Me())):TempSetDurationToTimeLine()
        ServiceHandlerOnLoadedProxy.Instance:Call();
        ((FunctionGameState.Me())):EnteredScene()
        return
    end
    do
        local rotationOffsetY = Table_MapRaid[sceneInfo.dmapID].CameraAdj
        printRed(string.format("TotalFinishLoad rotationOffsetY: %s", tostring(rotationOffsetY)))
        if nil == rotationOffsetY or 0 == rotationOffsetY then
            FunctionChangeScene.Me():NotifyServerSceneLoaded(sceneInfo.mapID)
            GameFacade.Instance:sendNotification(UIEvent.ShowUI, { viewname = "MainView" })
            GameFacade.Instance:sendNotification(LoadSceneEvent.FinishLoad);
            ((FunctionDungen.Me())):HandleSceneLoaded();
            ((FunctionMapEnd.Me())):TempSetDurationToTimeLine()
            ServiceHandlerOnLoadedProxy.Instance:Call();
            ((FunctionGameState.Me())):EnteredScene()
            return
        end
        local cameraController = CameraController.Instance
        if nil ~= cameraController then
            cameraController.cameraRotationEulerOffset = Vector3(0, rotationOffsetY, 0)
            cameraController:ApplyCurrentInfo()
        end
        FunctionChangeScene.Me():NotifyServerSceneLoaded(sceneInfo.mapID)
        GameFacade.Instance:sendNotification(UIEvent.ShowUI, { viewname = "MainView" })
        GameFacade.Instance:sendNotification(LoadSceneEvent.FinishLoad);
        ((FunctionDungen.Me())):HandleSceneLoaded();
        ((FunctionMapEnd.Me())):TempSetDurationToTimeLine()
        ServiceHandlerOnLoadedProxy.Instance:Call();
        ((FunctionGameState.Me())):EnteredScene()
    end
end
