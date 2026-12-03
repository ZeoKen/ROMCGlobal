-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/CharactorPanel/ProfessionInfoPanel.txt

autoImport("ProfessionInfoView")
ProfessionInfoPanel = class("ProfessionInfoPanel", ProfessionInfoView)
ProfessionInfoPanel.ViewType = UIViewType.DialogLayer

function ProfessionInfoPanel:Init()
    ProfessionInfoPanel.super.Init(self)
    self:AddCloseButtonEvent()
end

function ProfessionInfoPanel:initData()
    ProfessionInfoPanel.super.initData(self)
    local questId = self.viewdata.questId
    local questData = QuestProxy.Instance:getQuestDataByIdAndType(questId)
    if not questData then
        return
    end
    local profession = questData.params.profession
    local pData = Table_Class[profession]
    self.currentPfn = pData
    if pData == nil then
        printRed("the profession id is invalid!!!!!")
        printRed(profession)
        return
    else
        return
    end
end

function ProfessionInfoPanel:AddCloseButtonEvent()
    local buttonobj = self:FindGO("CloseButton")
    self:Hide(buttonobj)
end
