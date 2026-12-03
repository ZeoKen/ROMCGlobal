-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/LoopActIntegrationView_10th.txt

autoImport("LoopActIntegrationView")
autoImport("ActivityIntegrationTabCell_10th")
autoImport("LoopAct10thPreviewSubView")
autoImport("ActivityIntegrationShopSubView_10th")
LoopActIntegrationView_10th = class("LoopActIntegrationView_10th", LoopActIntegrationView)
LoopActIntegrationView_10th.ViewType = UIViewType.NormalLayer
local TabLineBaseHeight = 47.8
local TabLineSpacing = 119.4

function LoopActIntegrationView_10th:GetTabCellClass()
    return ActivityIntegrationTabCell_10th
end

function LoopActIntegrationView_10th:GetTabRedTipOffset()
    return { -10, -30 }
end

function LoopActIntegrationView_10th:GetTabCellPrefab()
    return "ActivityIntegrationTabCell_10th"
end

function LoopActIntegrationView_10th:UpdateTabLine(count)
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

function LoopActIntegrationView_10th:FindObjs()
    LoopActIntegrationView_10th.super.FindObjs(self)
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

function LoopActIntegrationView_10th:CustomizeSubViewLoaders()
    self.subViews[4] = function(viewdata)
        if not self.shopView10th then
            self.shopView10th = self:AddSubView("ActivityIntegrationShopSubView_10th",
                ActivityIntegrationShopSubView_10th, nil, viewdata)
            self.shopView10th.parentView = self
            self.shopView10th.gameObject:SetActive(false)
        end
        return self.shopView10th
    end

    function self.subViews.timetable(viewdata)
        if self.preview10thView then
            return self.preview10thView
        end
        self.preview10thView = self:AddSubView("LoopAct10thPreviewSubView",
            LoopAct10thPreviewSubView, self.subViewContainer, viewdata)
        self.preview10thView.parentView = self
        if self.preview10thView.gameObject then
            self.preview10thView.gameObject:SetActive(false)
        end
        return self.preview10thView
    end
end
