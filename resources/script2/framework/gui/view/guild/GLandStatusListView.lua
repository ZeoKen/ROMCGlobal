-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Guild/GLandStatusListView.txt

local E_Trace = { TransferInvalid = 0, InLobby = 1, TransferValid = 2 }
GLandStatusListView = class("GLandStatusListView", ContainerView)
GLandStatusListView.ViewType = UIViewType.PopUpLayer
autoImport("GLandStatusCombineView")
GLandStatusListView.BrotherView = GLandStatusCombineView
autoImport("GLandStatusListCell")
autoImport("PopupCombineCell")

local function _GetRealGroupId(id)
    local baseNum = GuildProxy.CurrentServerGroupIDBase
    if baseNum * 10000 <= id then
        return math.floor(id / 10000)
    end
    if baseNum * 1000 <= id then
        return math.floor(id / 1000)
    end
    if baseNum * 100 <= id then
        return math.floor(id / 100)
    end
    if baseNum * 10 <= id then
        return math.floor(id / 10)
    else
        return
    end
end

function GLandStatusListView:Init()
    self:MapEvent()
    self:InitUI()
end

function GLandStatusListView:InitUI()
    self.title = self:FindComponent("Title", UILabel)
    self.title.text = ZhString.GLandStatusListView_Title
    self.grid = self:FindComponent("AllCityGrid", UIGrid)
    self.listCtl = UIGridListCtrl.new(self.grid, GLandStatusListCell, "GLandStatusListCell")
    self.listCtl:AddEventListener(GLandStatusList_CellEvent_Trace, self.DoTrace, self)
    self.allTabObj = self:FindGO("AllTab")
    self.recommendTabObj = self:FindGO("RecommendTab")
    self.recommendGrid = self:FindComponent("RecommendCityGrid", UIGrid)
    self.recommendListCtl = UIGridListCtrl.new(self.recommendGrid, GLandStatusListCell,
        "GLandStatusListCell")
    self.recommendListCtl:AddEventListener(GLandStatusList_CellEvent_FriendState, self.DoTraceFriend,
        self)
    self.recommendListCtl:AddEventListener(GLandStatusList_CellEvent_Trace, self.DoTrace, self)
    self.cityTable = self:FindComponent("CityTable", UITable)
    self.recommendTabLab = self:FindComponent("RecommendTabLab", UILabel)
    self.recommendTabLab.text = ZhString.GLandStatusListView_Recommend
    self.allTabLab = self:FindComponent("AllTabLab", UILabel)
    self.allTabLab.text = ZhString.GLandStatusListView_All
    self.popUp = self:FindGO("PopUp")
    self.popUpCtl = PopupCombineCell.new(self.popUp, PopupCombineCellType.GVGLand)
    self.popUpCtl:AddEventListener(MouseEvent.MouseClick, self.OnClickFilter, self)
    local fiterConfig = GvgProxy.Instance:GetGLandGroupZoneFilter()
    if next(fiterConfig) then
        self.popUpCtl:SetData(fiterConfig)
    else
        GvgProxy.Instance:DoQueryGvgZoneGroup()
    end
    if not GvgProxy.Instance:GetGvgOpenFireState() then
        return
    end
    do
        local updateComp = self.gameObject:GetComponent(UpdateDelegate)
            or self.gameObject:AddComponent(UpdateDelegate)
        updateComp.enabled = true
        self.updateComp = updateComp

        function self.updateComp.listener(go)
            self:OnUpdate(go)
        end
    end
end

function GLandStatusListView:OnExit()
    GLandStatusListView.super.OnExit(self)
    if not Game.GameObjectUtil:ObjectIsNULL(self.updateComp) then
        self.updateComp.listener = nil
    end
    ServiceGuildCmdProxy.Instance:CallQueryGCityShowInfoGuildCmd(nil, nil,
        GuildCmd_pb.ECITYINFOQUERYTYPE_UI_CLOSE)
end

function GLandStatusListView:OnUpdate()
    if not GvgProxy.Instance:GetGvgOpenFireState()
        and not Game.GameObjectUtil:ObjectIsNULL(self.updateComp) then
        self.updateComp.enabled = false
        self:InitQueryGCity()
    end
end

function GLandStatusListView:UpdateByGvgZone()
    local fiterConfig = GvgProxy.Instance:GetGLandGroupZoneFilter()
    self.popUpCtl:SetData(fiterConfig)
    self:InitQueryGCity()
end

function GLandStatusListView:OnClickFilter()
    if self.groupid == self.popUpCtl.goal then
        return
    end
    self.groupid = self.popUpCtl.goal
    self:DoQuery()
end

function GLandStatusListView:DoTraceFriend(cell)
    local traceResult = self:DoTrace(cell, true)
    if traceResult == E_Trace.TransferValid then
        GvgProxy.Instance:NeedMoveToCity(true, cell.data.IsMyCity and cell.data:IsMyCity())
    elseif traceResult == E_Trace.InLobby then
        Game.MapManager:TryMoveToGvGCity(cell.data.IsMyCity and cell.data:IsMyCity())
    end
end

local posV3 = LuaVector3(0, 0, 0)

function GLandStatusListView:DoTrace(cell, friend_state)
    local interval_time = GameConfig.GvgNewConfig.transport_interval or 5
    local cur_time = ServerTime.CurServerTime() / 1000
    if self.sendtime and cur_time - self.sendtime < interval_time then
        MsgManager.ShowMsgByID(2247)
        return E_Trace.TransferInvalid
    end
    local curRaidID = Game.MapManager:GetRaidID()
    if not Game.MapManager:IsInGVG() and curRaidID ~= 0 then
        MsgManager.ShowMsgByIDTable(2240)
        return E_Trace.TransferInvalid
    end
    local cityid = cell.data_cityid
    local staticCity = GvgProxy.GetStrongHoldStaticData(cityid)
    if staticCity and staticCity.RaidId == curRaidID then
        MsgManager.ShowMsgByIDTable(2245)
        return E_Trace.TransferInvalid
    end
    local city2RaidId = staticCity and staticCity.LobbyRaidID or 0
    local groupid = cell.data_groupid
    if curRaidID ~= city2RaidId or not GvgProxy.Instance:CheckIsCurMapGvgGroupID(groupid) then
        self.sendtime = cur_time
        GvgProxy.Instance:Debug("[NewGVG] CallGvgReqEnterCityGuildCmd groupid|cityid ", groupid,
            cityid)
        ServiceGuildCmdProxy.Instance:CallGvgReqEnterCityGuildCmd(groupid, cityid)
        redlog("CallGvgReqEnterCityGuildCmd", groupid, cityid)
        return E_Trace.TransferValid
    end
    if not friend_state then
        MsgManager.ShowMsgByIDTable(2245)
    end
    return E_Trace.InLobby
end

function GLandStatusListView:MapEvent()
    self:AddListenEvt(ServiceEvent.GuildCmdQueryGCityShowInfoGuildCmd, self.UpdateInfo)
    self:AddListenEvt(ServiceEvent.PlayerMapChange, self.CloseSelf)
    self:AddListenEvt(ServiceEvent.GuildCmdQueryGvgZoneGroupGuildCCmd, self.UpdateByGvgZone)
    self:AddListenEvt(ServiceEvent.GuildCmdGvgRoadblockModifyGuildCmd, self.OnRoadBlockModified)
    self:AddListenEvt(GVGEvent.GVG_TraceToCity, self.CloseSelf)
end

function GLandStatusListView:UpdateInfo(note)
    local data = note.body
    local groupid = data.groupid
    local landInfos = GvgProxy.Instance:Get_GLandStatusInfos(groupid)
    for _, city in pairs(landInfos) do
        city:SetTop(false)
    end
    self.listCtl:ResetDatas(landInfos, true)
    local recommendList = {}
    if not GvgProxy.Instance:CheckInSettleTime() then
        for _, city in pairs(landInfos) do
            if city:IsRecommendCity() then
                city:SetTop(true)
                recommendList[#recommendList + 1] = city
            end
        end
        table.sort(recommendList,
            function(a, b)
                return a.sort_type < b.sort_type
            end)
    end
    if 0 < #recommendList then
        self:Show(self.recommendTabObj)
        self:Show(self.recommendGrid.gameObject)
        self:Show(self.allTabObj)
        self.recommendListCtl:ResetDatas(recommendList)
    else
        self:Hide(self.recommendTabObj)
        self:Hide(self.recommendGrid.gameObject)
        self:Hide(self.allTabObj)
    end
    self.cityTable:Reposition()
end

function GLandStatusListView:OnEnter()
    GLandStatusListView.super.OnEnter(self)
    self:InitQueryGCity()
end

function GLandStatusListView:InitQueryGCity()
    self.groupid = self.popUpCtl.goal
    self:DoQuery()
end

function GLandStatusListView:DoQuery()
    if self.groupid then
        local groupid = _GetRealGroupId(self.groupid)
        GvgProxy.Instance:Debug("[NewGVG] CallQueryGCityShowInfoGuildCmd :", groupid)
        ServiceGuildCmdProxy.Instance:CallQueryGCityShowInfoGuildCmd(nil, groupid,
            GuildCmd_pb.ECITYINFOQUERYTYPE_UI_OPEN)
        return
    else
        return
    end
end

function GLandStatusListView:OnRoadBlockModified(note)
    if note.body and note.body.ret then
        self:InitQueryGCity()
    end
end
