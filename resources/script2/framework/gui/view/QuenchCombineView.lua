-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/QuenchCombineView.txt

autoImport("CommonNewTabListCell")
autoImport("EnchantCombineView")
QuenchCombineView = class("QuenchCombineView", EnchantCombineView)
QuenchCombineView.ViewType = UIViewType.NormalLayer

function QuenchCombineView:InitConfig()
    self.TabGOName = { "EnchantTab" }
    self.TabIconMap = { EnchantTab = "anying_page_icon" }
    self.TabName = { ZhString.EquipQuench_Title }
    self.TabViewList = { PanelConfig.EquipQuenchView }
    self.TabType = { 1 }
end

function QuenchCombineView:InitView()
    QuenchCombineView.super.InitView(self)
    self.shopEnterBtn:SetActive(false)
end

function QuenchCombineView:JumpPanel(tabIndex)
    if tabIndex ~= 1 then
        return
    end
    self:SetStackViewIndex(1)
    local value = self
    local _JumpPanel = value._JumpPanel
    local str = "EquipQuenchView"
    local tbl = { npcdata = self.npcData, isCombine = true }
    tbl.OnClickChooseBordCell_data = self.viewdata.viewdata
        and self.viewdata.viewdata.OnClickChooseBordCell_data
    _JumpPanel(value, str, tbl)
end

function QuenchCombineView:OnExit()
    QuenchCombineView.super.OnExit(self)
    self:sendNotification(UIEvent.CloseUI, { className = "EquipQuenchView", needRollBack = false })
end
