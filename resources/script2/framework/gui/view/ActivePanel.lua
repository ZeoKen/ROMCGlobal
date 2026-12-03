-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ActivePanel.txt

ActivePanel = class("ActivePanel", ContainerView)
ActivePanel.ViewType = UIViewType.ChatroomLayer

function ActivePanel:Init()
    self:initView()
    self:addViewEventListener()
    self:addListEventListener()
end

function ActivePanel:initView()
    local Title = self:FindComponent("Title", UILabel)
    Title.text = ZhString.ActivePanel_Title
    self.accInput = self:FindComponent("AcInput", UIInput)
    UIUtil.LimitInputCharacter(self.accInput, 8,
        function(str)
            str = string.gsub(str, " ", "")
            local tmp = ""
            for w in string.gmatch(str, "%w") do
                tmp = tmp .. tostring(w)
            end
            return tmp
        end)
end

function ActivePanel:addViewEventListener()
    self:AddButtonEvent("cancel",
        function()
            self:CloseSelf()
            GameFacade.Instance:sendNotification(NewLoginEvent.EndSdkLogin)
        end)
    self:AddButtonEvent("confirm",
        function()
            local acc = self.accInput.value
            if not acc or acc == "" then
                MsgManager.ShowMsgByIDTable(1053)
            else
                self.accInputValue = acc
                FunctionLogin.Me():StartActive(self.accInputValue,
                    function(status, content)
                        self:activeCallback(status, content)
                    end)
            end
        end)
end

function ActivePanel:addListEventListener()

end

function ActivePanel:checkActiveBack(content)
    if not content or content == "" then
        return
    end
    local result = StringUtil.Json2Lua(content)
    if not result then
        return
    end
    if result.message == "ok" then
        return true
    end
    if result.status == 1 then
        return false
    else
        return
    end
end

function ActivePanel:activeCallback(status, content)
    LogUtility.InfoFormat("ActivePanel activeCallback status:{0},content:{1}", tostring(status),
        tostring(content))
    local result = self:checkActiveBack(content)
    if status == NetConfig.ResponseCodeOk then
        if result then
            MsgManager.ShowMsgByIDTable(1052)
            FunctionLogin.Me():startAuthAccessToken(function()

            end)
            self:CloseSelf()
        else
            GameFacade.Instance:sendNotification(UIEvent.ShowUI, { viewname = "ActiveErrorBord" })
            local msg = string.format(ZhString.Login_ActiveFailure, tostring(status),
                tostring(content), tostring(self.accInputValue))
        end
    else
        FunctionNetError.Me():ShowErrorById(11)
    end
end
