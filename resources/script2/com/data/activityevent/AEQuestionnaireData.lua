-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ActivityEvent/AEQuestionnaireData.txt

AEQuestionnaireData = class("AEQuestionnaireData")

function AEQuestionnaireData:ctor(data)
    self.id = data.id
    self.data = data.questionnaire
end

function AEQuestionnaireData:SetTime(data)
    self.beginTime = data.begintime
    self.endTime = data.endtime
end
