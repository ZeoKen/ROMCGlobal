-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/Tips/TutorFindTip.txt

autoImport("BaseTip")
TutorFindTip = class("TutorFindTip", BaseTip)
local ImportCell = "SocialBaseCell"
local StudentTipColor = Color(1.0, 0.9372549019607843, 0.6352941176470588, 1)
local TutorTipColor = Color(0.8156862745098039, 0.9098039215686274, 0.9921568627450981, 1)
local StudentTipLabelColor = Color(0.7019607843137254, 0.4196078431372549, 0.1411764705882353, 1)
local TutorTipLabelColor = Color(0.12156862745098039, 0.4549019607843137, 0.7490196078431373, 1)

function TutorFindTip:OnEnter()
    TutorFindTip.super.OnEnter(self)
    self.gameObject:SetActive(true)
end

function TutorFindTip:Init()
    if _G[ImportCell] == nil then
        autoImport(ImportCell)
    end
    self:FindObjs()
    self:AddEvts()
    self:InitShow()
end

function TutorFindTip:FindObjs()
    self.closecomp = self.gameObject:GetComponent(CloseWhenClickOtherPlace)
    self.title = self:FindGO("Title"):GetComponent(UILabel)
    self.guildIcon = self:FindGO("GuildIcon"):GetComponent(UISprite)
    self.guildName = self:FindGO("GuildName"):GetComponent(UILabel)
    self.emptyGuild = self:FindGO("EmptyGuild"):GetComponent(UILabel)
    self.tip = self:FindGO("Tip"):GetComponent(UISprite)
    self.tipLabel = self:FindGO("Label", self.tip.gameObject):GetComponent(UILabel)
    self.confirmBtn = self:FindGO("ConfirmBtn")
    self.confirmLabel = self:FindGO("Label", self.confirmBtn):GetComponent(UILabel)
end

function TutorFindTip:AddEvts()
    function self.closecomp.callBack(go)
        self:CloseSelf()
    end

    self:AddClickEvent(self.confirmBtn,
        function()
            self:Confirm()
        end)
end

function TutorFindTip:InitShow()
    local cell = self:FindGO("Cell")
    self.socialCell = SocialBaseCell.new(cell)
    self.socialData = SocialData.CreateAsTable()
end

function TutorFindTip:SetData(data)
    TutorFindTip.super.SetData(self, data)
    if not data then
        return
    end
    do
        local chatData = data.data
        self.charguid = chatData:GetId()
        self.tutorType = tonumber(data.url)
        self.socialData:SetDataByChatMessageData(self.charguid, chatData)
        self.socialCell:SetData(self.socialData)
        if self.socialData.guildname == "" then
            self:SetGuild(false)
        else
            self:SetGuild(true)
            self.guildName.text = self.socialData.guildname
            local guildportrait = tonumber(self.socialData.guildportrait) or 1
            if Table_Guild_Icon[guildportrait] then
                local Icon = Table_Guild_Icon[guildportrait].Icon
                guildportrait = Icon or ""
            else
                guildportrait = ""
            end
            IconManager:SetGuildIcon(guildportrait, self.guildIcon)
        end
        if self.tutorType == TutorType.Tutor then
            self.title.text = ZhString.Tutor_Chat_FindTutor
            self.tip.color = TutorTipColor
            self.tipLabel.color = TutorTipLabelColor
            self.tipLabel.text = ZhString.Tutor_FindingTutor
            self.confirmLabel.text = ZhString.FunctionPlayerTip_Tutor_Student
        elseif self.tutorType == TutorType.Student then
            self.title.text = ZhString.Tutor_Chat_FindStudent
            self.tip.color = StudentTipColor
            self.tipLabel.color = StudentTipLabelColor
            self.tipLabel.text = ZhString.Tutor_FindingStudent
            self.confirmLabel.text = ZhString.FunctionPlayerTip_Tutor_Tutor
        end
    end
end

function TutorFindTip:SetGuild(isActive)
    self.emptyGuild.gameObject:SetActive(not isActive)
    self.guildIcon.gameObject:SetActive(isActive)
    self.guildName.gameObject:SetActive(isActive)
end

function TutorFindTip:Confirm()
    if self.tutorType == nil then
        return
    end
    if self.charguid == Game.Myself.data.id then
        MsgManager.ShowMsgByID(3233)
        return
    end
    if self.tutorType == TutorType.Tutor then
        TutorProxy.Instance:CallAddTutor(self.charguid)
    elseif self.tutorType == TutorType.Student then
        TutorProxy.Instance:CallAddStudent(self.charguid)
    end
    self:CloseSelf()
end

function TutorFindTip:DestroySelf()
    GameObject.Destroy(self.gameObject)
end

function TutorFindTip:CloseSelf()
    ((TipsView.Me())):HideCurrent()
end
