-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/GuidePanel.txt

GuidePanel = class("GuidePanel", BaseView)
GuidePanel.ViewType = UIViewType.GOGuideLayer

function GuidePanel:Init()
    self:initView()
    self:addViewListener()
    self:initData()
end

function GuidePanel:initView()
    self.des = self:FindGO("des"):GetComponent(UILabel)
end

function GuidePanel:addViewListener()
    self:AddButtonEvent("ConfirmBtn",
        function()
            self:ConfirmBtnClick()
        end)
    self:AddListenEvt(XDEUIEvent.CloseGuidePanel, self.ConfirmBtnClick)
end

function GuidePanel:initData()
    if self.viewdata.viewdata then
        self.questData = self.viewdata.viewdata.questData
        self.des.text = self.questData.params.text
    else
        printRed("questData is nil")
    end
    self.isSuccess = false
end

function GuidePanel:OnExit()
    GuidePanel.super.OnExit(self)
    if self.isSuccess then
        return
    end
    if not self.questData or not self.questData.staticData.FailJump then
        printRed("quest faild questData or FailJump is nil")
    else
        QuestProxy.Instance:notifyQuestState(self.questData.scope, self.questData.id,
            self.questData.staticData.FailJump)
    end
end

function GuidePanel:ConfirmBtnClick()
    if not self.questData or not self.questData.staticData then
        printRed("questData or FailJump is nil")
    else
        local questData = self.questData
        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
            questData.staticData.FinishJump)
        self.isSuccess = true
        self:CloseSelf()
    end
end
