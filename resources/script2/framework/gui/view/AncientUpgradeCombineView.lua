-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/AncientUpgradeCombineView.txt

autoImport("EnchantCombineView")
AncientUpgradeCombineView = class("AncientUpgradeCombineView", EnchantCombineView)
AncientUpgradeCombineView.ViewType = UIViewType.NormalLayer

function AncientUpgradeCombineView:InitConfig()
    self.TabGOName = { "EnchantTab" }
    self.TabIconMap = { EnchantTab = "tab_icon_153" }
    self.TabName = { ZhString.AncientUpgrade_MainTab }
    self.TabViewList = { PanelConfig.AncientUpgradePanel }
end

function AncientUpgradeCombineView:InitView()
    AncientUpgradeCombineView.super.InitView(self)
    self:AddClickEvent(self.shopEnterBtn,
        function()
            self:JumpPanel(2)
        end)
end

function AncientUpgradeCombineView:JumpPanel(tabIndex)
    if tabIndex == 1 then
        self:SetStackViewIndex(1)
        local value = self
        local _JumpPanel = value._JumpPanel
        local str = "AncientUpgradePanel"
        local tbl = { npcdata = self.npcData, isCombine = true }
        tbl.OnClickChooseBordCell_data = self.viewdata.viewdata
            and self.viewdata.viewdata.OnClickChooseBordCell_data
        tbl.CombineView = self
        _JumpPanel(value, str, tbl)
    elseif tabIndex == 2 then

    end
end

function AncientUpgradeCombineView:OnExit()
    AncientUpgradeCombineView.super.OnExit(self)
    self:sendNotification(UIEvent.CloseUI,
        { className = "AncientUpgradePanel", needRollBack = false })
end
