-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ActivitySignInMapView.txt

autoImport("NewServerSignInMapView")
ActivitySignInMapView = class("ActivitySignInMapView", NewServerSignInMapView)
ActivitySignInMapView.ViewType = UIViewType.NormalLayer

function ActivitySignInMapView:InitData()
    self.proxyInstance = ActivitySignInProxy.Instance
    self.isFromCat = false
    self.activityCfg = self.proxyInstance:GetNowConfigData()
    if self.activityCfg then
        self.periodDayCount = self.activityCfg.SignInMax
        self.catPrefabName = self.activityCfg.CatModel
        self.mapBgTexName = self.activityCfg.Background
        self.cellPartName = "SignInCells" .. tostring(self.periodDayCount)
        return
    end
    LogUtility.Error("Cannot get config data for now while initializing ActivitySignInMapView!")
end

function ActivitySignInMapView:OnEnter()
    ActivitySignInMapView.super.OnEnter(self)
    self.tipButton:SetActive(false)
    self.flowEffectParent:SetActive(false)
    self.helpBtn:SetActive(true)
    self:TryOpenHelpViewById(2020, nil, self.helpBtn)
    local startDate, endDate = self.proxyInstance:GetNowConfigPeriodDateStrs()
    local gameObject = self.dateLabel.gameObject
    gameObject:SetActive(startDate ~= nil)
    if startDate then
        self.dateLabel.text = string.format(ZhString.ActivitySignIn_DateLabelFormat, startDate,
            endDate)
    end
end

function ActivitySignInMapView:HandleSignInNotify()
    self:UpdateShow(not self.proxyInstance.isTodaySigned)
end

function ActivitySignInMapView:SendMapViewCloseEvent()

end
