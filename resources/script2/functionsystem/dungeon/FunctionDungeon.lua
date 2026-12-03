-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/Dungeon/FunctionDungeon.txt

FunctionDungen = class("FunctionDungen")
FunctionDungen.LaunchEvt = "FunctionDungen_LaunchEvt"
FunctionDungen.ShutdownEvt = "FunctionDungen_ShutdownEvt"
FunctionDungen.EndlessTowerType = 4
FunctionDungen.LaboratoryType = 5
FunctionDungen.ChangeJobType = 6
FunctionDungen.DojoType = 9
FunctionDungen.EDAnimType = 11
FunctionDungen.YoyoType = 21
FunctionDungen.DesertWolfType = 22
FunctionDungen.GorgeousMetalType = 23

function FunctionDungen.Me()
    if nil == FunctionDungen.me then
        FunctionDungen.me = FunctionDungen.new()
    end
    return FunctionDungen.me
end

function FunctionDungen:ctor()
    self.typeHandler = {}
    self.typeHandler[FunctionDungen.ChangeJobType] = self.HandlerChangeJob
    self.typeHandler[FunctionDungen.EDAnimType] = self.HandleEDAnim
    self:Reset()
end

function FunctionDungen:Reset()
    self.bossID = nil
    self.raidData = nil
    self.running = false
end

function FunctionDungen:Launch(raidID)
    if self.running then
        return
    end
    self.running = true
    self.raidData = Table_MapRaid[raidID]
    self.bossID = self.raidData.Boss
    local eventManager = EventManager.Me()
    eventManager:AddEventListener(SceneCreatureEvent.DeathBegin, self.OnCreatureDeathBegin, self)
    GameFacade.Instance:sendNotification(FunctionDungen.LaunchEvt)
end

function FunctionDungen:Shutdown()
    if self.running then
        self:Reset()
        local eventManager = EventManager.Me()
        eventManager:RemoveEventListener(SceneCreatureEvent.DeathBegin, self.OnCreatureDeathBegin,
            self)
        GameFacade.Instance:sendNotification(FunctionDungen.ShutdownEvt)
        return
    else
        return
    end
end

function FunctionDungen:OnCreatureDeathBegin(event)
    local role = event.data
    local creature = SceneCreatureProxy.FindCreature(role.data.ID)
    if nil == creature or self.bossID ~= creature.staticId then
        return
    end
    if self.bossID then
        GameFacade.Instance:sendNotification(UIEvent.ShowUI, { viewname = "BattleResultView" })
    else
        printRed("This Map Not Config The Boss!!")
    end
end

function FunctionDungen:HandleSceneLoaded()
    if not self.running or not self.raidData then
        return
    end
    do
        local call = self.typeHandler[self.raidData.Type]
        if call ~= nil then
            call(self)
        end
    end
end

function FunctionDungen:HandlerChangeJob()
    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
        { view = PanelConfig.ChangeJobView, force = true })
end

function FunctionDungen:HandleEDAnim()
    GameFacade.Instance:sendNotification(UIEvent.JumpPanel, { view = PanelConfig.EDView })
end

function FunctionDungen:DungenBattleSuccess(data)
    local fubenType = data.type
    local vdata = { viewname = "BattleResultView" }
    if fubenType == FuBenCmd_pb.ERAIDTYPE_LABORATORY then
        local curve = data.param1
        local todayScore = data.param2
        local currentScore = data.param3
        local p_multiple = data.param4
        local resultData = {
            getScore = math.max(0, currentScore - todayScore),
            multiple = p_multiple,
            curve = curve,
            todayScore = todayScore,
            currentScore = currentScore
        }
        local baselv = Game.Myself.data.userdata:Get(UDEnum.ROLELEVEL)
        local garden = GameConfig.Laboratory.garden
        local robConfig = GameConfig.Laboratory.rob
        resultData.garden = math.ceil(resultData.getScore / (garden[1] + baselv * garden[2]))
        resultData.rob = math.ceil(resultData.getScore / (robConfig[1] + baselv * robConfig[2]))

        function vdata.callback()
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                { view = PanelConfig.InstituteResultPopUp, viewdata = { resultData = resultData } })
        end

        GameFacade.Instance:sendNotification(UIEvent.ShowUI, vdata)
    elseif fubenType == FuBenCmd_pb.ERAIDTYPE_RAIDTEMP3 then
        GameFacade.Instance:sendNotification(UIEvent.ShowUI, vdata)
    end
end

function FunctionDungen:ShowDungenInfo(step, progress, score)
    if self.dungenInfoData then
        TableUtility.TableClear(self.dungenInfoData)
    else
        self.dungenInfoData = {}
    end
    self.dungenInfoData.type = QuestDataType.QuestDataType_INVADE
    QuestProxy.Instance:AddTraceCell(self.dungenInfoData)
end

function FunctionDungen:UpdateDungenInfo(step, progress, score)
    if self.dungenInfoData then

    end
    QuestProxy.Instance:AddTraceCell(self.dungenInfoData)
end

function FunctionDungen:RemoveDungenInfo()
    QuestProxy.Instance:RemoveTraceCell(self.dungenInfoData)
end
