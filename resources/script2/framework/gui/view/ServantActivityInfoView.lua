-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ServantActivityInfoView.txt

autoImport("ServantActivityInfoCell")
autoImport("DotCell")
ServantActivityInfoView = class("ServantActivityInfoView", ContainerView)
ServantActivityInfoView.ViewType = UIViewType.PopUpLayer

function ServantActivityInfoView:Init()
    self:FindObj()
    self:AddEvts()
    self:AddUIEvt()
    self:InitShow()
end

function ServantActivityInfoView:InitShow()
    self.dayData = self.viewdata.viewdata
    if self.dayData then
        self.allTable = self:FindComponent("Wrap", UITable)
        self.commingTable = self:FindComponent("CommingWrap", UITable)
        self.commingCellCtl = UIGridListCtrl.new(self.commingTable, ServantActivityInfoCell,
            "ServantActivityInfoCell")
        self.commingCellCtl:AddEventListener(MouseEvent.MouseClick, self.HandleClickCell, self)
        self.commingCellCtl:AddEventListener(ServantActivityInfoCellEvent.ClickBtn,
            self.HandleClickCellBtn, self)
        self.goingTable = self:FindComponent("GoingWrap", UITable)
        self.goingCellCtl = UIGridListCtrl.new(self.goingTable, ServantActivityInfoCell,
            "ServantActivityInfoCell")
        self.goingCellCtl:AddEventListener(MouseEvent.MouseClick, self.HandleClickCell, self)
        self.goingCellCtl:AddEventListener(ServantActivityInfoCellEvent.ClickBtn,
            self.HandleClickCellBtn, self)
        self.textureIndex = 1
        self:RefreshUI()
        self:SelectFirst()

        function self.commingTable.onReposition()
            self.allTable.repositionNow = true
        end

        function self.goingTable.onReposition()
            self.allTable.repositionNow = true
        end

        self.timeTick = TimeTickManager.Me():CreateTick(60000, 60000, self.RefreshUI, self)
        return
    else
        return
    end
end

function ServantActivityInfoView:HandleClickCellBtn(cellctl)
    local data = cellctl.data
    if not data then
        return
    end
    local status = data:GetStatus()
    if CalendarActivityData.STATUS.GO == status then
        if data.isConsoleData then
            if data.traceType == 1 then
                FuncShortCutFunc.Me():JumpPanel(data.traceData)
            elseif data.traceType == 2 then
                FuncShortCutFunc.Me():MoveToPos(data.traceData)
            end
        else
            FuncShortCutFunc.Me():CallByID(data.staticData.GotoMode)
        end
        self:CloseSelf()
        return
    end
    do
        local myServantID = MyselfProxy.Instance:GetMyServantID()
        if nil == myServantID or 0 == myServantID then
            MsgManager.ShowMsgByID(38011)
            return
        end
        local timestamp = data.isConsoleData and data.startStamp or data:GetStartTimeStamp(5)
        local id = data.staticData.id
        local now = UnityUnscaledTime
        if nil ~= self.delayTime and not (1 <= now - self.delayTime) then
            MsgManager.ShowMsgByID(49)
            return
        end
        self.delayTime = now
        local canbook = CalendarActivityData.STATUS.CANBOOK == status
        if canbook then
            local acts = ServantCalendarProxy.Instance:GetBookingDataByDate(timestamp)
            if acts then
                for i = 1, #acts do
                    local starttime = self.dayData:FindStartStamp(acts[i])
                    if starttime == data.startStamp then
                        MsgManager.ShowMsgByID(34020)
                        return
                    end
                end
            end
        end
        local t = data.isConsoleData and SceneUser2_pb.ERESERVATIONTYPE_CONSOLE
            or SceneUser2_pb.ERESERVATIONTYPE_CONFIG
        ServiceNUserProxy.Instance:CallServantReqReservationUserCmd(id, timestamp, canbook, t)
    end
end

function ServantActivityInfoView:AddEvts()
    self:AddListenEvt(ServiceEvent.PlayerMapChange, self.HandleEvt)
    self:AddListenEvt(ServiceEvent.NUserServantReservationUserCmd, self.RefreshUI)
    self:AddListenEvt(LotteryEvent.MagicPictureComplete, self.HandlePicture)
end

function ServantActivityInfoView:HandleEvt()
    self:CloseSelf()
end

function ServantActivityInfoView:RefreshUI()
    self.dateLab.text = self.dayData:GetUIDisplayDate()
    local acData = self.dayData:GetActiveData()
    if not (0 < #acData) then
        self:Hide(self.uipos)
        self:Show(self.emptyPos)
        return
    end
    self:Show(self.uipos)
    self:Hide(self.emptyPos)
    local goingData = self.dayData:GetOnGoingActData()
    self.goingCellCtl:ResetDatas(goingData)
    local gameObject = self.goingBtn.gameObject
    gameObject:SetActive(0 < #goingData)
    local gameObject2 = self.goingTable.gameObject
    gameObject2:SetActive(0 < #goingData)
    self.goingTable:Reposition()
    local commingData = self.dayData:GetCommingActData()
    self.commingCellCtl:ResetDatas(commingData)
    local gameObject3 = self.comingBtn.gameObject
    gameObject3:SetActive(0 < #commingData)
    local gameObject4 = self.commingTable.gameObject
    gameObject4:SetActive(0 < #commingData)
    self.commingTable:Reposition()
    local bookData = self.dayData:GetBookActData()
    self.bookLab.text = string.format(ZhString.Servant_Calendar_BookDesc, #goingData, #bookData)
    self.sc:ResetPosition()
end

function ServantActivityInfoView:FindObj()
    self.dateLab = self:FindComponent("DateLab", UILabel)
    self.bookLab = self:FindComponent("BookDescLab", UILabel)
    self.nextBtn = self:FindGO("NextBtn")
    self.previousBtn = self:FindGO("PreviousBtn")
    self.infotable = self:FindComponent("Infotable", UITable)
    self.infoScrollView = self:FindComponent("InfoScrollView", UIScrollView)
    self.sc = self:FindComponent("ScrollView", UIScrollView)
    self.nameLab = self:FindComponent("NameLab", UILabel)
    self.fixed_startTime = self:FindComponent("StartTime", UILabel)
    self.fixed_startTime.text = ZhString.Servant_Calendar_StartTime
    self.fixed_Reward = self:FindComponent("Reward", UILabel)
    self.fixed_Reward.text = ZhString.Servant_Calendar_Reward
    self.fixed_Location = self:FindComponent("Location", UILabel)
    self.fixed_Location.text = ZhString.Servant_Calendar_Location
    self.fixed_Desc = self:FindComponent("Desc", UILabel)
    self.fixed_Desc.text = ZhString.Servant_Calendar_Desc
    self.startTimeLab = self:FindComponent("StartTimeLab", UILabel)
    self.rewardPos = self:FindGO("Reward")
    self.rewardLab = self:FindComponent("RewardLab", UILabel)
    self.locationLab = self:FindComponent("LocationLab", UILabel)
    self.descLab = self:FindComponent("DescLab", UILabel)
    self.goingBtn = self:FindComponent("GoingPos", UILabel)
    self.comingBtn = self:FindComponent("CommingPos", UILabel)
    self.goingBtn.text = ZhString.Servant_Calendar_OnGoing
    self.comingBtn.text = ZhString.Servant_Calendar_OnComming
    self.uipos = self:FindGO("Pos")
    self.emptyPos = self:FindGO("EmptyPos")
    self.emptyLab = self:FindComponent("EmptyLab", UILabel)
    self.emptyLab.text = ZhString.Servant_Calendar_EmptyActivity
    self.dotgrid = self:FindGO("DotGrid"):GetComponent(UIGrid)
    self.dotCtl = UIGridListCtrl.new(self.dotgrid, DotCell, "ChatDotCell")
    self.rightBtn = self:FindGO("RightBtn")
    self.leftBtn = self:FindGO("LeftBtn")
    self.textureBtn = self:FindGO("TextureBtn")
    self.curTexture = self:FindGO("CurTexture"):GetComponent(UITexture)
end

function ServantActivityInfoView:SetTexture()
    local textures = self.textureArray
    if _EmptyTable == textures or #textures <= 0 then
        self.dotgrid.gameObject:SetActive(false)
        self.curTexture.gameObject:SetActive(false)
        return
    end
    self.dotgrid.gameObject:SetActive(true)
    self.curTexture.gameObject:SetActive(true)
    PictureManager.Instance:SetUI(textures[self.textureIndex].texture, self.curTexture)
    self.nameLab.text = textures[self.textureIndex].desc
    self.dotCtl:ResetDatas(textures)
    local dot = self:GetSelectDotCell()
    if dot then
        dot:SetChoose(false)
    end
    dot = self.dotCtl:GetCells()[self.textureIndex]
    dot:SetChoose(true)
end

function ServantActivityInfoView:AddUIEvt()
    self:AddClickEvent(self.nextBtn,
        function(go)
            self:OnClickTomorrow()
        end)
    self:AddClickEvent(self.rightBtn,
        function(go)
            self.textureIndex = self.textureIndex + 1
            if self.textureIndex > #self.textureArray then
                self.textureIndex = 1
            end
            self:SetTexture()
        end)
    self:AddClickEvent(self.leftBtn,
        function(go)
            self.textureIndex = self.textureIndex - 1
            if self.textureIndex == 0 then
                self.textureIndex = #self.textureArray
            end
            self:SetTexture()
        end)
    self:AddClickEvent(self.previousBtn,
        function(go)
            self:OnClickYesterday()
        end)
    self:AddClickEvent(self.goingBtn.gameObject,
        function(go)
            self.goingTable.gameObject:SetActive(not self.goingTable.gameObject.activeSelf)
            self.goingTable:Reposition()
            self.allTable:Reposition()
        end)
    self:AddClickEvent(self.comingBtn.gameObject,
        function(go)
            self.commingTable.gameObject:SetActive(not self.commingTable.gameObject.activeSelf)
            self.commingTable:Reposition()
            self.allTable:Reposition()
        end)
end

function ServantActivityInfoView:ClickCell(cellCtl)
    local data = cellCtl.data
    if data then
        return
    else
        return
    end
end

function ServantActivityInfoView:SelectFirst()
    local first = {}
    local goingcells = self.goingCellCtl:GetCells()
    local commingcells = self.commingCellCtl:GetCells()
    if 0 < #goingcells then
        first = goingcells[1]
    elseif 0 < #commingcells then
        first = commingcells[1]
    end
    if first then
        self:HandleClickCell(first)
    end
end

function ServantActivityInfoView:SetChooseActive(id)
    local cells = self.goingCellCtl:GetCells()
    for i = 1, #cells do
        cells[i]:SetChoose(id)
    end
    local cells2 = self.commingCellCtl:GetCells()
    for i = 1, #cells2 do
        cells2[i]:SetChoose(id)
    end
end

local FORMAT = "%s-%s"

function ServantActivityInfoView:HandleClickCell(cell)
    local acData = cell.data
    if not acData then
        return
    end
    local staticData = acData.staticData
    self.locationLab.text = staticData.Location
    self.descLab.text = staticData.Desc
    self.startTimeLab.text = string.format(FORMAT, staticData.StartTime, staticData.EndTime)
    if acData.isConsoleData then
        self.nameLab.text = acData:GetActName()
        self.rewardPos.transform:SetParent(self.infoScrollView.gameObject.transform)
        self:Hide(self.rewardPos)
        self:Hide(self.textureBtn)
        self:Hide(self.dotgrid)
        if acData.photourl then
            local bytes = LotteryProxy.Instance:DownloadMagicPicFromUrl(acData.photourl.url)
            if self.picUrl ~= acData.photourl.url then
                self.picUrl = acData.photourl.url
            end
            if bytes then
                self:UpdatePicture(bytes)
            else
                self.curTexture.mainTexture = nil
            end
        end
    else
        self:Show(self.rewardPos)
        self.rewardPos.transform:SetParent(self.infotable.gameObject.transform)
        self.rewardLab.text = staticData.Reward
        self:Show(self.textureBtn)
        self:Show(self.dotgrid)
        self.textureArray = staticData.TextureName
        self.textureIndex = 1
        self:SetTexture()
    end
    self:SetChooseActive(staticData.id)
    self.infotable:Reposition()
    self.infoScrollView:ResetPosition()
end

function ServantActivityInfoView:HandlePicture(note)
    local data = note.body
    if data and self.picUrl == data.picUrl then
        self:UpdatePicture(data.bytes)
    end
end

function ServantActivityInfoView:UpdatePicture(bytes)
    local texture = Texture2D(0, 0, TextureFormat.RGB24, false)
    local ret = ImageConversion.LoadImage(texture, bytes)
    if ret then
        self.curTexture.mainTexture = texture
    end
end

function ServantActivityInfoView:OnExit()
    if self.timeTick then
        TimeTickManager.Me():ClearTick(self)
        self.timeTick = nil
    end
end

function ServantActivityInfoView:OnClickTomorrow()
    local dayData = ServantCalendarProxy.Instance:GetNearlyData(self.dayData.year,
        self.dayData.month, self.dayData.day, true)
    if dayData then
        self.dayData = dayData
        self:RefreshUI()
        self:SelectFirst()
        return
    end
    MsgManager.ShowMsgByID(34001)
end

function ServantActivityInfoView:OnClickYesterday()
    local dayData = ServantCalendarProxy.Instance:GetNearlyData(self.dayData.year,
        self.dayData.month, self.dayData.day, false)
    if dayData:IsExpired() then
        MsgManager.ShowMsgByID(34002)
        return
    end
    if dayData then
        self.dayData = dayData
        self:RefreshUI()
        self:SelectFirst()
        return
    end
    MsgManager.ShowMsgByID(34000)
end

function ServantActivityInfoView:GetSelectDotCell()
    local cells = self.dotCtl:GetCells()
    if not cells then
        return nil
    end
    do
        local cell = nil
        for i = 1, #cells do
            cell = cells[i]
            if cell:GetChoose() then
                return cell
            end
        end
    end
    return nil
end
