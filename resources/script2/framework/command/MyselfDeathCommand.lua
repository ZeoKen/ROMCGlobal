-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/command/MyselfDeathCommand.txt

MyselfDeathCommand = class("MyselfDeathCommand", pm.SimpleCommand)

function MyselfDeathCommand:execute(note)
    helplog("MyselfDeathCommand execute")
    if note.name ~= MyselfEvent.DeathEnd or not Game.Myself:IsDead() then
        return
    end
    GameFacade.Instance:sendNotification(UIEvent.CloseUI, { view = PanelConfig.DialogMaskView });
    ((FunctionCameraEffect.Me())):EndDialogViewEffect()
    GameFacade.Instance:sendNotification(MainViewEvent.ShowOrHide, true)
    do
        local deathCount = 0
        local isPvpMap = SceneProxy.Instance:IsPvPScene()
        if isPvpMap then
            deathCount = MyselfProxy.Instance:getVarValueByType(Var_pb.EVARTYPE_PVP_DEAD_COUNT)
        else
            deathCount = MyselfProxy.Instance:getVarValueByType(Var_pb.EVARTYPE_RELIVE)
        end
        if deathCount == 1 and isPvpMap then
            ServiceNUserProxy.Instance:CallRelive(SceneUser2_pb.ERELIVETYPE_RETURN)
            return
        end
        if not DungeonProxy.CanShowDeathPopView() then
            Game.HandUpManager:EndHandUp()
            return
        end
        if Game.MapManager:IsPVPMode_GVGDetailed() then
            self:sendNotification(UIEvent.ShowUI, { viewname = "GvgDeathPopView" })
        else
            self:sendNotification(UIEvent.ShowUI, { viewname = "DeathPopView" })
        end
        Game.HandUpManager:EndHandUp()
    end
end
