-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/RoguelikeStatisticsView.txt

autoImport("RaidStatisticsView")
RoguelikeStatisticsView = class("RoguelikeStatisticsView", RaidStatisticsView)
RoguelikeStatisticsView.ViewType = UIViewType.NormalLayer

function RoguelikeStatisticsView:AddListenEvts()
    self:AddListenEvt(ServiceEvent.RoguelikeCmdRoguelikeFightInfo, self.HandleRecvQueryInfo)
    self:AddListenEvt(PVEEvent.Roguelike_Shutdown, self.CloseSelf)
end

function RoguelikeStatisticsView:InitView()
    RoguelikeStatisticsView.super.InitView(self)
    self.raidMapTog.gameObject:SetActive(false)
end

function RoguelikeStatisticsView:OnEnter()
    RoguelikeStatisticsView.super.super.OnEnter(self)
    DungeonProxy.RequestRoguelikeStatistics()
end

function RoguelikeStatisticsView:HandleRecvQueryInfo()
    RoguelikeStatisticsView.super.HandleRecvQueryInfo(self)
    local str = DungeonProxy.GetGradeStr(DungeonProxy.Instance.roguelikeRaid.grade)
    self.recordFilterL.value = str
    self.recordFilterR.value = str
end

local recordFilter = {}

function RoguelikeStatisticsView:GetRecordFilter()
    TableUtility.TableClear(recordFilter)
    recordFilter[0] = ZhString.Roguelike_Total
    local roguelikeRaid = DungeonProxy.Instance.roguelikeRaid
    local statistics = DungeonProxy.Instance.roguelikeStatistics
    if not roguelikeRaid or not statistics then
        return
    end
    for i = roguelikeRaid.grade, roguelikeRaid.grade - 4, -1 do
        if 0 < i and statistics[i] then
            TableUtility.ArrayPushBack(recordFilter, DungeonProxy.GetGradeStr(i))
        end
    end
    return recordFilter
end

function RoguelikeStatisticsView:UpdatePlayerList(gridCtl, filter, recorddata)
    if not recorddata then
        return
    end
    local ins = DungeonProxy.Instance
    local grade = nil
    grade = recorddata == 0 and 0 or ins.roguelikeRaid.grade + 1 - recorddata
    local datas = ins:GetRoguelikeStatistics(grade, filter)
    local weights = ins:GetRoguelikeStatisticsWeight(grade)
    if not datas then
        return
    end
    self:SortByFilter(filter, datas)
    for i = 1, #datas do
        datas[i]:SetPercentage(weights, filter)
    end
    gridCtl:ResetDatas(datas)
end
