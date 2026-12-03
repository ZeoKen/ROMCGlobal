-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ActivityIntegrationTabCell_10th.txt

autoImport("ActivityIntegrationTabCell")
ActivityIntegrationTabCell_10th = class("ActivityIntegrationTabCell_10th",
    ActivityIntegrationTabCell)

function ActivityIntegrationTabCell_10th:FindObjs()
    ActivityIntegrationTabCell_10th.super.FindObjs(self)
    self.chooseSymbol = self:FindGO("ChooseSymbol")
    if self.chooseSymbol then
        self.chooseSymbol:SetActive(false)
        self.chooseTitle = self:FindComponent("ChooseTitle", UILabel, self.chooseSymbol)
    end
end

function ActivityIntegrationTabCell_10th:SetData(data)
    ActivityIntegrationTabCell_10th.super.SetData(self, data)
    if self.chooseTitle and self.titleLabel then
        self.chooseTitle.text = self.titleLabel.text
    end
end

function ActivityIntegrationTabCell_10th:SetSelect(isTrue)
    if self.chooseSymbol then
        self.chooseSymbol:SetActive(isTrue and true or false)
    end
    if self.timeLabel then
        self.timeLabel.effectStyle = UILabel.Effect.None
    end
    if not self.descLabel then
        return
    end
    self.descLabel.effectStyle = isTrue and UILabel.Effect.Outline8 or UILabel.Effect.None
end
