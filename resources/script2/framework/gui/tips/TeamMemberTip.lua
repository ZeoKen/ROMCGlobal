-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/Tips/TeamMemberTip.txt

autoImport("BaseTip")
autoImport("TeamMemberTipCell")
TeamMemberTip = class("TeamMemberTip", BaseTip)

function TeamMemberTip:Init()
    local grid
    if TeamMemberTip.ShowStaticPicture ~= nil then
        self:AddButtonEvent("CloseBtn",
            function(go)
                ((TipsView.Me())):HideCurrent()
            end)
        grid = self:FindComponent("Grid", UIGrid)
        self.memberCtl = UIGridListCtrl.new(grid, TeamMemberTipCell, "TeamMemberTipCell")
        self.teamNameLabel = self:FindComponent("TeamName", UILabel)
        return
    end
    local TeamMemberTip2 = TeamMemberTip
    local ShowStaticPicture = BackwardCompatibilityUtil.CompatibilityMode_V54
    if not ShowStaticPicture then
        TeamMemberTip2.ShowStaticPicture = ShowStaticPicture
        self:AddButtonEvent("CloseBtn",
            function(go)
                ((TipsView.Me())):HideCurrent()
            end)
        grid = self:FindComponent("Grid", UIGrid)
        self.memberCtl = UIGridListCtrl.new(grid, TeamMemberTipCell, "TeamMemberTipCell")
        self.teamNameLabel = self:FindComponent("TeamName", UILabel)
        return
    end
    TeamMemberTip2.ShowStaticPicture = ApplicationInfo.IsIphone7P_or_Worse()
        or ApplicationInfo.IsIpad6_or_Worse()
    self:AddButtonEvent("CloseBtn",
        function(go)
            ((TipsView.Me())):HideCurrent()
        end)
    grid = self:FindComponent("Grid", UIGrid)
    self.memberCtl = UIGridListCtrl.new(grid, TeamMemberTipCell, "TeamMemberTipCell")
    self.teamNameLabel = self:FindComponent("TeamName", UILabel)
end

function TeamMemberTip:SetData(data)
    self.data = data
    if data then
        self.teamNameLabel.text = data.teamName or ""
    end
    self.memberCtl:ResetDatas(data and data.memberData or {})
end

function TeamMemberTip:OnExit()
    self.memberCtl:RemoveAll()
    return TeamMemberTip.super.OnExit(self)
end
