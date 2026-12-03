-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/Tips/WarbandMemberTip.txt

autoImport("BaseTip")
autoImport("WarbandMemberInfoCell")
WarbandMemberTip = class("WarbandMemberTip", BaseTip)

function WarbandMemberTip:Init()
    local grid
    if WarbandMemberTip.ShowStaticPicture ~= nil then
        self:AddButtonEvent("CloseBtn",
            function(go)
                ((TipsView.Me())):HideCurrent()
            end)
        grid = self:FindComponent("Grid", UIGrid)
        self.memberCtl = UIGridListCtrl.new(grid, WarbandMemberInfoCell, "WarbandMemberInfoCell")
        return
    end
    local WarbandMemberTip2 = WarbandMemberTip
    local ShowStaticPicture = BackwardCompatibilityUtil.CompatibilityMode_V54
    if not ShowStaticPicture then
        WarbandMemberTip2.ShowStaticPicture = ShowStaticPicture
        self:AddButtonEvent("CloseBtn",
            function(go)
                ((TipsView.Me())):HideCurrent()
            end)
        grid = self:FindComponent("Grid", UIGrid)
        self.memberCtl = UIGridListCtrl.new(grid, WarbandMemberInfoCell, "WarbandMemberInfoCell")
        return
    end
    WarbandMemberTip2.ShowStaticPicture = ApplicationInfo.IsIphone7P_or_Worse()
        or ApplicationInfo.IsIpad6_or_Worse()
    self:AddButtonEvent("CloseBtn",
        function(go)
            ((TipsView.Me())):HideCurrent()
        end)
    grid = self:FindComponent("Grid", UIGrid)
    self.memberCtl = UIGridListCtrl.new(grid, WarbandMemberInfoCell, "WarbandMemberInfoCell")
end

function WarbandMemberTip:SetData(data)
    self.data = data
    self.memberCtl:ResetDatas(data or {})
end

function WarbandMemberTip:OnExit()
    self.memberCtl:RemoveAll()
    return WarbandMemberTip.super.OnExit(self)
end
