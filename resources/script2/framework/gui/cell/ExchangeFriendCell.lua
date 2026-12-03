-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ExchangeFriendCell.txt

autoImport("HeadIconCell")
local baseCell = autoImport("BaseCell")
ExchangeFriendCell = class("ExchangeFriendCell", baseCell)

function ExchangeFriendCell:Init()
    self:FindObjs()
    self:AddButtonEvt()
end

function ExchangeFriendCell:FindObjs()
    local headContainer = self:FindGO("HeadContainer")
    self.headIcon = HeadIconCell.new()
    self.headIcon:CreateSelf(headContainer)
    self.headIcon.gameObject:AddComponent(UIDragScrollView)
    self.headIcon:SetScale(0.6)
    self.headIcon:SetMinDepth(1)
    self.Profession = self:FindGO("ProfessIcon"):GetComponent(UISprite)
    self.professIconBG = self:FindGO("CareerBg"):GetComponent(UISprite)
    self.Level = self:FindGO("Level"):GetComponent(UILabel)
    self.Mask = self:FindGO("Mask")
    self.GenderIcon = self:FindGO("GenderIcon"):GetComponent(UIMultiSprite)
    self.FriendName = self:FindGO("FriendName"):GetComponent(UILabel)
    self.ID = self:FindGO("ID"):GetComponent(UILabel)
    self.expressBtn = self:FindGO("ExpressBtn")
    self.server = self:FindGO("Server"):GetComponent(UILabel)
    self.serverGO = self.server.gameObject
end

function ExchangeFriendCell:AddButtonEvt()
    self:AddClickEvent(self.expressBtn,
        function()
            if self.data then
                self:sendNotification(ShopMallEvent.ExchangeSelectFriend, self.data.guid)
            end
        end)
end

function ExchangeFriendCell:SetData(data)
    self.data = data
    self.gameObject:SetActive(data ~= nil)
    if data == nil then
        return
    end
    do
        local config = Table_Class[data.profession]
        if config then
            IconManager:SetNewProfessionIcon(config.icon, self.Profession)
            local iconColor = ColorUtil["CareerIconBg" .. config.Type]
            if iconColor == nil then
                iconColor = ColorUtil.CareerIconBg0
            end
            self.professIconBG.color = iconColor
        end
        self.Level.text = "Lv." .. data.level
        local headData = Table_HeadImage[data.portrait]
        if not data.portrait or data.portrait == 0 or not headData or not headData.Picture then
            self.headIcon:SetData(data)
        else
            self.headIcon:SetSimpleIcon(headData.Picture, headData.Frame)
            self.headIcon:SetPortraitFrame(data.portraitframe)
        end
        if data.gender == ProtoCommon_pb.EGENDER_MALE then
            self.GenderIcon.CurrentState = 0
        elseif data.gender == ProtoCommon_pb.EGENDER_FEMALE then
            self.GenderIcon.CurrentState = 1
        end
        self.GenderIcon:MakePixelPerfect()
        self.FriendName.text = data.name
        self.ID.text = "ID " .. data:GetUIId()
        local presentMode = FriendProxy.Instance:GetPresentMode()
        if presentMode == FriendProxy.PresentMode.Exchange then
            if data.offlinetime == 0 then
                self:_refreshUI(false)
            else
                self:_refreshUI(true)
            end
        else
            self:_refreshUI(false)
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
end

function ExchangeFriendCell:_refreshUI(flag)
    self.Mask:SetActive(flag)
    self.headIcon:SetActive(not flag, true)
    self.expressBtn:SetActive(not flag)
end
