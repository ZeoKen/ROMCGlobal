-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ActivityIntegrationView_10th.txt

autoImport("ActivityIntegrationView")
autoImport("ActivityIntegrationTabCell_10th")
autoImport("ActivityIntegration10thPreviewSubView")
autoImport("ActivityIntegrationShopSubView_10th")
ActivityIntegrationView_10th = class("ActivityIntegrationView_10th", ActivityIntegrationView)
ActivityIntegrationView_10th.ViewType = UIViewType.NormalLayer
local TabLineBaseHeight = 47.8
local TabLineSpacing = 119.4

function ActivityIntegrationView_10th:GetTabCellClass()
    return ActivityIntegrationTabCell_10th
end

function ActivityIntegrationView_10th:GetTabRedTipOffset()
    return { -10, -30 }
end

function ActivityIntegrationView_10th:GetTabCellPrefab()
    return "ActivityIntegrationTabCell_10th"
end

function ActivityIntegrationView_10th:UpdateTabLine(count)
    if not count then
        count = 0
    end
    if not self.tabLine then
        return
    end
    if count <= 0 then
        self.tabLine.height = 0
        return
    end
    self.tabLine.height = TabLineBaseHeight + (count - 1) * TabLineSpacing
end

function ActivityIntegrationView_10th:FindObjs()
    ActivityIntegrationView_10th.super.FindObjs(self)
    local mainTitleGO = self:FindGO("MainTitle")
    if mainTitleGO then
        local mainTitle = mainTitleGO:GetComponent(UILabel)
        if mainTitle then
            mainTitle.text = "周年庆"
        end
    end
    local helpBtn = self:FindGO("HelpBtn")
    if helpBtn then
        helpBtn:SetActive(false)
    end
end

function ActivityIntegrationView_10th:AppendSubViews()
    self.subViews[4] = function()
        if not self.shopView10th then
            self.shopView10th = self:AddSubView("ActivityIntegrationShopSubView_10th",
                ActivityIntegrationShopSubView_10th)
            self.shopView10th.parentView = self
        end
        return self.shopView10th
    end
    self.subViews[16] = function()
        if not self.preview10thView then
            self.preview10thView = self:AddSubView("ActivityIntegration10thPreviewSubView",
                ActivityIntegration10thPreviewSubView)
            self.preview10thView.parentView = self
        end
        return self.preview10thView
    end
end
