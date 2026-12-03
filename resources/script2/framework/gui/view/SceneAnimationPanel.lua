-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/SceneAnimationPanel.txt

SceneAnimationPanel = class("SceneAnimationPanel", BaseView)
SceneAnimationPanel.ViewType = UIViewType.DialogLayer

function SceneAnimationPanel:Init()
    self:AddListener()
end

function SceneAnimationPanel:AddListener()
    self:AddListenEvt(ServiceEvent.PlayerMapChange, self.SceneLoadFinishHandler)
end

function SceneAnimationPanel:SceneLoadFinishHandler(note)
    if note.type == LoadSceneEvent.StartLoad then
        self:CloseSelf()
    end
end

function SceneAnimationPanel:OnEnter()
    SceneAnimationPanel.super.OnEnter(self)
    self.currentMapID = Game.MapManager:GetMapID()
    if not GameConfig.SceneAnimationMoveAvailable
        or not GameConfig.SceneAnimationMoveAvailable[self.currentMapID]
        or GameConfig.SceneAnimationMoveAvailable[self.currentMapID] ~= 1 then
        Game.Myself:Client_PauseIdleAI()
    end
end

function SceneAnimationPanel:OnExit()
    SceneAnimationPanel.super.OnExit(self)
    if not GameConfig.SceneAnimationMoveAvailable
        or not GameConfig.SceneAnimationMoveAvailable[self.currentMapID]
        or GameConfig.SceneAnimationMoveAvailable[self.currentMapID] ~= 1 then
        Game.Myself:Client_ResumeIdleAI()
    end
end
