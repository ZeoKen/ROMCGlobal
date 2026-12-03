-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/GuideData.txt

GuideData = class("GuideData")
autoImport("QuestData")

function GuideData:ctor()

end

function GuideData:SetByQuestData(questData)
    self.guideID = questData.params.guideID
    self.staticData = Table_GuideID[self.guideID]
    self.guideType = questData.params.type
    self.showGirl = questData.params.showgirl
    self.autoComplete = questData.params.autocomplete
    self.closeOnClick = questData.params.closeonclick
    self.hideOnClick = questData.params.hideonclick
    if self.questData then
        TableUtility.TableClear(self.questData)
    else
        self.questData = {}
    end
    Game._deepCopy(questData, self.questData)
    self.targetQuestID = self.questData.params.questID or self.questData.id
end

function GuideData:SetByClientData(clientData, guideKey)
    self.clientKey = guideKey
    self.guideID = clientData.params.id
    self.staticData = Table_GuideID[self.guideID]
    self.guideType = clientData.params.type
    self.showGirl = clientData.params.showgirl
    self.autoComplete = clientData.params.autoComplete
    self.closeOnClick = clientData.params.closeOnClick
    self.hideOnClick = clientData.params.hideOnClick
    self.closeuijump = clientData.closeuijump
end
