-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ReturnInviteBindSubView.txt

autoImport("ReturnInviteContainerView")
ReturnInviteBindSubView = class("ReturnInviteBindSubView", ReturnInviteContainerView)
ReturnInviteBindSubView.BIND_TIMEOUT = 5
local viewPath = ResourcePathHelper.UIView("ReturnInviteBindView")

local function GetButtonEnableColor()
    return LuaGeometry.GetTempColor(0.7686274509803922, 0.5254901960784314, 0, 1)
end

function ReturnInviteBindSubView:Init()
    self:LoadSubView()
    self:FindObjs()
    self:AddEvts()
    self:AddMapEvts()
end

function ReturnInviteBindSubView:LoadSubView()
    local obj = self:LoadPreferb_ByFullPath(viewPath, self.container, true)
    obj.name = "ReturnInviteBindSubView"
    self.gameObject = self:FindGO("ReturnInviteBindSubView")
end

function ReturnInviteBindSubView:FindObjs()
    self.input = self:FindGO("InviteCodeInput"):GetComponent(UIInput)
    self.bindBtn = self:FindGO("BindBtn")
    self:SetButtonEnable(self.bindBtn, true, GetButtonEnableColor())
    local bg = self:FindGO("bgTexture", self.gameObject)
    if bg then
        ReturnActivityProxy.Instance:ApplyInviteBg("BindBg", bg:GetComponent(UITexture),
            "10th_return_bg")
    end
end

function ReturnInviteBindSubView:AddEvts()
    self:AddClickEvent(self.bindBtn,
        function()
            self:OnClickBind()
        end)
end

function ReturnInviteBindSubView:AddMapEvts()
    self:AddListenEvt(ServiceEvent.ActivityCmdUserReturnBindCmd, self.OnRecvBind)
end

function ReturnInviteBindSubView:OnClickBind()
    if self.binding then
        return
    end
    local raw = self.input and self.input.value or ""
    local code = raw:match("^%s*(.-)%s*$") or ""
    if code == "" then
        MsgManager.FloatMsg(nil, ZhString.ReturnInvite_Bind_EmptyCode)
        return
    end
    self.binding = true
    self:SetButtonEnable(self.bindBtn, false)
    ReturnActivityProxy.Instance:CallInviteBind(code)
    TimeTickManager.Me():CreateOnceDelayTick(self.BIND_TIMEOUT * 1000,
        function()
            if not self.binding then
                return
            end
            self.binding = false
            if not self:ObjIsNil(self.bindBtn) then
                self:SetButtonEnable(self.bindBtn, true, GetButtonEnableColor())
            end
        end,
        self, 94)
end

function ReturnInviteBindSubView:OnRecvBind(note)
    self.binding = false
    if not self:ObjIsNil(self.bindBtn) then
        self:SetButtonEnable(self.bindBtn, true, GetButtonEnableColor())
    end
    local data = note and note.body
    if not data or not data.success then
        return
    end
    MsgManager.FloatMsg(nil, ZhString.ReturnInvite_Bind_Success)
    GameFacade.Instance:sendNotification(ReturnInviteEvent.BindSuccess)
end
