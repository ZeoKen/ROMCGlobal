-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Pvp/MultiPvpCustomModeView.txt

autoImport("CustomModeView")
MultiPvpCustomModeView = class("MultiPvpCustomModeView", CustomModeView)

function MultiPvpCustomModeView:LoadSubView()
    local viewPath = ResourcePathHelper.UIView("CustomModeView")
    self.objRoot = self:FindGO("MultiPvpCustomModeView")
    local obj = self:LoadPreferb_ByFullPath(viewPath, self.objRoot, true)
    obj.name = "MultiPvpCustomModeView"
    self.gameObject = obj
end

function MultiPvpCustomModeView:Init()
    self.pvpType = PvpProxy.Type.TwelvePVPRelax
    self:LoadSubView()
    self:FindObjs()
    MultiPvpCustomModeView.super.AddViewEvts(self)
    MultiPvpCustomModeView.super.UpdateView(self)
end

function MultiPvpCustomModeView:FindObjs()
    self.titleLabel = self:FindGO("Title"):GetComponent(UILabel)
    self.titleLabel.text = ZhString.TwelvePVPCustom_TitleName
    MultiPvpCustomModeView.super.FindObjs(self)
end

function MultiPvpCustomModeView:ClickButtonMatch()
    local pvpcheckvalid = PvpProxy.Instance:CheckMatchValid()
    local valid = TeamProxy.Instance:CheckMatchValid(Table_MatchRaid[self.pwsConfig.matchid])
        and pvpcheckvalid
    if not valid then
        return
    end
    local memberlst
    if not TeamProxy.Instance:IHaveTeam() or not (#memberlst < GameConfig.Team.maxmember) then
        self:CallMatch()
        return
    end
    MsgManager.ConfirmMsgByID(25904,
        function()
            self:CallMatch()
        end,
        nil)
end
