-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/Tips/GvgFinalFightTip.txt

GvgFinalFightTip = class("GvgFinalFightTip", CoreView)
autoImport("GvgFinalMapRankCell")
autoImport("GvgFinalSectionCell")
GvgFinalFightTip.totalCaptureLen = 260
local GvgFinalFightTip2 = GvgFinalFightTip
local EGvgTowerType = {}
local EGVGTOWERTYPE_CORE = FuBenCmd_pb.EGVGTOWERTYPE_CORE
local tbl = { name = "核心占领度" }
tbl.totalValue = GameConfig.GvgDroiyan == nil and 1800
    or GameConfig.GvgDroiyan.RobPlatform_RobValue
    or 1800
EGvgTowerType[EGVGTOWERTYPE_CORE] = tbl
local EGVGTOWERTYPE_WEST = FuBenCmd_pb.EGVGTOWERTYPE_WEST
local tbl2 = { name = "西部晶塔占领度" }
tbl2.totalValue = GameConfig.GvgDroiyan == nil and 1800
    or GameConfig.GvgDroiyan.RobPlatform_RobValue
    or 1800
EGvgTowerType[EGVGTOWERTYPE_WEST] = tbl2
local EGVGTOWERTYPE_EAST = FuBenCmd_pb.EGVGTOWERTYPE_EAST
local tbl3 = { name = "东部晶塔占领度" }
tbl3.totalValue = GameConfig.GvgDroiyan == nil and 1800
    or GameConfig.GvgDroiyan.RobPlatform_RobValue
    or 1800
EGvgTowerType[EGVGTOWERTYPE_EAST] = tbl3
GvgFinalFightTip2.EGvgTowerType = EGvgTowerType
GvgFinalFightTip.GuildIndex = {
    [1] = { color = "gvg_bg_red", colorName = "Red" },
    [2] = { color = "gvg_bg_blue", colorName = "Blue" },
    [3] = { color = "gvg_bg_purple", colorName = "Purple" },
    [4] = { color = "gvg_bg_green", colorName = "Green" }
}

function GvgFinalFightTip:ctor(go)
    GvgFinalFightTip.super.ctor(self, go)
    self:Init()
end

function GvgFinalFightTip:Init()
    self:initView()
end

function GvgFinalFightTip:initView()
    self.topRankCt = self:FindComponent("topRankCt", UITable)
    self.topRankCt = UIGridListCtrl.new(self.topRankCt, GvgFinalMapRankCell, "GvgFinalMapRankCell")
    self.sectionInfos = self:FindComponent("sectionInfoCt", UIGrid)
    self.sectionInfos = UIGridListCtrl.new(self.sectionInfos, GvgFinalSectionCell,
        "GvgFinalSectionCell")
    local Title = self:FindComponent("Title", UILabel)
    Title.text = ZhString.GvgFinalFightTip_Title
    local metalNumLabel = self:FindComponent("metalNumLabel", UILabel)
    metalNumLabel.text = ZhString.MainviewGvgFinalPage_Title
    self.timeLabel = self:FindComponent("timeLabel", UILabel)
    local timeDes = self:FindComponent("timeDes", UILabel)
    timeDes.text = ZhString.GvgFinalFightTip_TimeDes
end

function GvgFinalFightTip:initData()
    local secDiff = SuperGvgProxy.Instance:GetFinalFightTimeDiff()
    if secDiff < 0 then
        self.hasWarStart = true
    else
        self.hasWarStart = false
    end
    self.warStartCoundDown = secDiff
    self.warStartedTime = -secDiff
    local infos = SuperGvgProxy.Instance:GetGuildInfos()
    self.topRankCt:ResetDatas(infos)
    local towers = SuperGvgProxy.Instance:GetTowers()
    self.sectionInfos:ResetDatas(towers)
    if self.tickMg then
        self.tickMg:ClearTick(self)
    else
        self.tickMg = TimeTickManager.Me()
    end
    self.tickMg:CreateTick(0, 1000, self.updateCountTime, self)
end

function GvgFinalFightTip:OnShow()
    if self.isQurryedTowerInfo ~= nil and self.isQurryedTowerInfo then
        EventManager.Me():AddEventListener(ServiceEvent.FuBenCmdGvgCrystalUpdateFubenCmd,
            self.UpdateCrystal, self)
        EventManager.Me():AddEventListener(ServiceEvent.FuBenCmdGvgTowerUpdateFubenCmd,
            self.UpdateTowers, self)
        self:initData()
        return
    end
    for k, v in pairs(GvgFinalFightTip.EGvgTowerType) do
        SuperGvgProxy.Instance:Active_QueryTowerInfo(k, true)
    end
    self.isQurryedTowerInfo = true
    EventManager.Me():AddEventListener(ServiceEvent.FuBenCmdGvgCrystalUpdateFubenCmd,
        self.UpdateCrystal, self)
    EventManager.Me():AddEventListener(ServiceEvent.FuBenCmdGvgTowerUpdateFubenCmd,
        self.UpdateTowers, self)
    self:initData()
end

function GvgFinalFightTip:OnHide()
    if self.callback then
        self.callback(self.callbackParam)
    end
    if self.tickMg then
        self.tickMg:ClearTick(self)
        self.tickMg = nil
    end
    if not self.isQurryedTowerInfo then
        EventManager.Me():RemoveEventListener(ServiceEvent.FuBenCmdGvgCrystalUpdateFubenCmd,
            self.UpdateCrystal, self)
        EventManager.Me():RemoveEventListener(ServiceEvent.FuBenCmdGvgTowerUpdateFubenCmd,
            self.UpdateTowers, self)
        return
    end
    for k, v in pairs(GvgFinalFightTip.EGvgTowerType) do
        SuperGvgProxy.Instance:Active_QueryTowerInfo(k, false)
    end
    self.isQurryedTowerInfo = false
    EventManager.Me():RemoveEventListener(ServiceEvent.FuBenCmdGvgCrystalUpdateFubenCmd,
        self.UpdateCrystal, self)
    EventManager.Me():RemoveEventListener(ServiceEvent.FuBenCmdGvgTowerUpdateFubenCmd,
        self.UpdateTowers, self)
end

function GvgFinalFightTip:SetData()

end

function GvgFinalFightTip:updateCountTime()
    local leftTime = 0
    if self.hasWarStart then
        self.warStartedTime = self.warStartedTime + 1
        leftTime = self.warStartedTime
    else
        self.warStartCoundDown = self.warStartCoundDown - 1
        leftTime = self.warStartCoundDown
        if self.warStartCoundDown == 0 then
            self.hasWarStart = true
            self.warStartedTime = 0
        end
    end
    local m = math.floor(leftTime / 60)
    local s = leftTime - m * 60
    local time = string.format(ZhString.MainViewGvgPage_LeftTime, m, s)
    if self.timeLabel then
        self.timeLabel.text = time
    end
end

function GvgFinalFightTip:CloseSelf()

end

function GvgFinalFightTip:DestroySelf()
    if not Slua.IsNull(self.gameObject) then
        GameObject.Destroy(self.gameObject)
    end
end

function GvgFinalFightTip:UpdateCrystal()
    local infos = SuperGvgProxy.Instance:GetGuildInfos()
    self.topRankCt:ResetDatas(infos)
end

function GvgFinalFightTip:UpdateTowers()
    local towers = SuperGvgProxy.Instance:GetTowers()
    self.sectionInfos:ResetDatas(towers)
end
