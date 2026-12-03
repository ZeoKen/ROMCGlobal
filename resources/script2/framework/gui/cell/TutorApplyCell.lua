-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/TutorApplyCell.txt

autoImport("SocialBaseCell")
local baseCell = autoImport("BaseCell")
TutorApplyCell = class("TutorApplyCell", SocialBaseCell)

function TutorApplyCell:Init()
    self:FindObjs()
    self:AddButtonEvt()
end

function TutorApplyCell:FindObjs()
    TutorApplyCell.super.FindObjs(self)
    self.info = self:FindGO("Info"):GetComponent(UILabel)
    self.server = self:FindGO("Server"):GetComponent(UILabel)
    self.serverGO = self.server.gameObject
end

function TutorApplyCell:AddButtonEvt()
    TutorApplyCell.super.InitShow(self)
    local addBtn = self:FindGO("AddBtn")
    self:AddClickEvent(addBtn,
        function()
            self:Add()
        end)
    local ignoreBtn = self:FindGO("IgnoreBtn")
    self:AddClickEvent(ignoreBtn,
        function()
            self:Ignore()
        end)
end

function TutorApplyCell:SetData(data)
    TutorApplyCell.super.SetData(self, data)
    if not data then
        return
    end
    if data:IsTutorApply() then
        self.info.text = ZhString.Tutor_TutorApply
    else
        self.info.text = ZhString.Tutor_StudentApply
    end
    if not data.serverid
        or data.serverid == 0
        or data.serverid == MyselfProxy.Instance:GetServerId() then
        self.serverGO:SetActive(false)
    else
        self.serverGO:SetActive(true)
        self.server.text = data.serverid
    end
end

function TutorApplyCell:Add()
    if not self.data then
        return
    end
    do
        local tempArray = ReusableTable.CreateArray()
        tempArray[1] = self.data.guid
        local relation = nil
        if self.data:IsTutorApply() then
            relation = SocialManager.PbRelation.Tutor
        else
            relation = SocialManager.PbRelation.Student
        end
        ServiceSessionSocialityProxy.Instance:CallAddRelation(tempArray, relation)
        ReusableTable.DestroyArray(tempArray)
    end
end

function TutorApplyCell:Ignore()
    if not self.data then
        return
    end
    do
        local relation = nil
        if self.data:IsTutorApply() then
            relation = SocialManager.PbRelation.TutorApply
        else
            relation = SocialManager.PbRelation.StudentApply
        end
        ServiceSessionSocialityProxy.Instance:CallRemoveRelation(self.data.guid, relation)
    end
end
