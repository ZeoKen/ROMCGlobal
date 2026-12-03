-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Pvp/PvpCustomModeView.txt

autoImport("CustomModeView")
PvpCustomModeView = class("PvpCustomModeView", CustomModeView)

function PvpCustomModeView:LoadSubView()
    local viewPath = ResourcePathHelper.UIView("CustomModeView")
    self.objRoot = self:FindGO("PvpCustomModeView")
    local obj = self:LoadPreferb_ByFullPath(viewPath, self.objRoot, true)
    obj.name = "PvpCustomModeView"
    self.gameObject = obj
end

function PvpCustomModeView:Init()
    self.pvpType = PvpProxy.Type.FreeBattle
    self:LoadSubView()
    self:FindObjs()
    PvpCustomModeView.super.AddViewEvts(self)
    PvpCustomModeView.super.UpdateView(self)
end

function PvpCustomModeView:FindObjs()
    self.titleLabel = self:FindGO("Title"):GetComponent(UILabel)
    self.titleLabel.text = ZhString.TwelvePVP6V6Custom_TitleName
    PvpCustomModeView.super.FindObjs(self)
end

function CustomModeView:ClickButtonMatch()
    if not self.selectCell or self.disableClick then
        return
    end
    local pvpcheckvalid = PvpProxy.Instance:CheckPwsMatchValid(true, self.selectCell.id)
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
