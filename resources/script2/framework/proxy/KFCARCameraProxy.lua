-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/KFCARCameraProxy.txt

KFCARCameraProxy = class("KFCARCameraProxy", pm.Proxy)
KFCARCameraProxy.Instance = nil
KFCARCameraProxy.NAME = "KFCARCameraProxy"

function KFCARCameraProxy:DebugLog(msg)
    if self:SelfTest() then
        LogUtility.Info("-------KFCARCameraProxy-----------:::" .. msg)
    end
end

function KFCARCameraProxy:SelfTest()
    return false
end

function KFCARCameraProxy:ctor(proxyName, data)
    self.proxyName = proxyName or KFCARCameraProxy.NAME
    if KFCARCameraProxy.Instance == nil then
        KFCARCameraProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
    self:AddEvts()
end

function KFCARCameraProxy:Init()

end

function KFCARCameraProxy:AddEvts()
    EventManager.Me():AddEventListener(PermissionEvent.RequestSuccess,
        self.RequestPermissionOnJumpPanel, self)
end

function KFCARCameraProxy:StartGPS()

end

function KFCARCameraProxy:CheckDateValidByBranch()
    local StartDate, FinishDate = nil
    if EnvChannel.IsReleaseBranch() then
        StartDate = GameConfig.KfcArPhoto.start_time_release
        FinishDate = GameConfig.KfcArPhoto.end_time_release
    else
        StartDate = GameConfig.KfcArPhoto.start_time_TF
        FinishDate = GameConfig.KfcArPhoto.end_time_TF
    end
    if not StartDate or not FinishDate then
        helplog("策划没配活动时间")
        return false
    end
    if (not GameConfig.KfcArPhoto or not StartDate or not FinishDate)
        and not KFCARCameraProxy.Instance:SelfTest() then
        helplog("策划没配活动时间")
        return false
    end
    return (KFCARCameraProxy.Instance:CheckDateValid(StartDate, FinishDate)
        or KFCARCameraProxy.Instance:SelfTest())
        and true
        or false
end

function KFCARCameraProxy:CheckDateValid(StartDate, FinishDate)
    if self:StringIsNullOrEmpty(StartDate) or self:StringIsNullOrEmpty(FinishDate) then
        helplog("活动时间没配 请策划检查")
        return false
    end
    if StringUtil.IsEmpty(StartDate) or StringUtil.IsEmpty(FinishDate) then
        return true
    end
    local customStartData = self:GetSelfCustomDate(StartDate)
    local customFinishData = self:GetSelfCustomDate(FinishDate)
    local curServerTime = ServerTime.CurServerTime()
    if not customStartData or not customFinishData or not curServerTime then
        return true
    end
    return not (curServerTime / 1000 < customStartData or customFinishData < curServerTime / 1000)
end

function KFCARCameraProxy:GetSelfCustomDate(validDate)
    local p = "(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)"
    local year, month, day, hour, min, sec = validDate:match(p)
    if day == nil then
        helplog("策划瞎写")
        return
    end
    local startDate = os.time({
        day = day,
        month = month,
        year = year,
        hour = hour,
        min = min,
        sec = sec
    })
    return startDate
end

function KFCARCameraProxy:StringIsNullOrEmpty(text)
    return text == nil or text == ""
end

function KFCARCameraProxy:GetDistance(lat1, lng1, lat2, lng2)
    local a, b, R = nil
    R = 6378137
    lat1 = lat1 * math.pi / 180.0
    lat2 = lat2 * math.pi / 180.0
    a = lat1 - lat2
    b = (lng1 - lng2) * math.pi / 180.0
    local d, sa2, sb2 = nil
    sa2 = math.sin(a / 2.0)
    sb2 = math.sin(b / 2.0)
    d = 2 * R * math.asin(math.sqrt(sa2 * sa2 + math.cos(lat1) * math.cos(lat2) * sb2 * sb2))
    return d
end

function KFCARCameraProxy:ClickQQ(path, content_title, content_body)
    local platform = E_PlatformType.QQ
    if not SocialShare.Instance:IsClientValid(platform) then
        MsgManager.ShowMsgByIDTable(562)
    end
end

function KFCARCameraProxy:ClickWechat(path, content_title, content_body)
    local platform = E_PlatformType.Wechat
    if not SocialShare.Instance:IsClientValid(platform) then
        MsgManager.ShowMsgByIDTable(561)
    end
end

function KFCARCameraProxy:ClickWechatMoments(path, content_title, content_body)
    local platform = E_PlatformType.WechatMoments
    if not SocialShare.Instance:IsClientValid(platform) then
        MsgManager.ShowMsgByIDTable(561)
    end
end

function KFCARCameraProxy:ClickSina(path)
    local platform = E_PlatformType.Sina
    if not SocialShare.Instance:IsClientValid(platform) then
        MsgManager.ShowMsgByIDTable(563)
    end
end

function KFCARCameraProxy:ClickPlatform()

end

function KFCARCameraProxy:SharePicture(path, platform_type, content_title, content_body)
    helplog("StarView SharePicture", platform_type)
    local ui = NGUIUtil:GetCameraByLayername("UI")
    self:changeUIState(true)
    self.screenShotHelper:Setting(self.screenShotWidth, self.screenShotHeight, self.textureFormat,
        self.texDepth, self.antiAliasing)
    self.screenShotHelper:GetScreenShot(function(texture)
            self:changeUIState(false)
            self:startSharePicture(texture, platform_type, content_title, content_body)
        end,
        ui)
    SocialShare.Instance:ShareImage(path, content_title, content_body, platform_type,
        function(succMsg)
            helplog("StarView Share success")
            ROFileUtils.FileDelete(path)
            if platform_type == E_PlatformType.Sina then
                MsgManager.ShowMsgByIDTable(566)
            end
        end,
        function(failCode, failMsg)
            helplog("StarView Share failure")
            ROFileUtils.FileDelete(path)
            local errorMessage = failMsg or "error"
            if failCode ~= nil then
                errorMessage = failCode .. ", " .. errorMessage
            end
            MsgManager.ShowMsg("", errorMessage, 0)
        end,
        function()
            helplog("StarView Share cancel")
            ROFileUtils.FileDelete(path)
        end)
end

function KFCARCameraProxy:CheckPhone(var)
    local b = tonumber(var)
    helplog(b)
    if b == nil then
        print("is not number")
        return false
    end
    helplog("var==========" .. var)
    return #var == 11
end

function KFCARCameraProxy:RequestPermissionOnJumpPanel(requestCode)
    if self.requestCode ~= requestCode then
        return
    end
    if self.cameraPermissionObtained then
        self.locationPermissionObtained = true
    else
        self.cameraPermissionObtained = true
        self.requestCode = ((FunctionPermission.Me())):RequestFineLocationPermission()
        if self.requestCode == 0 then
            self.locationPermissionObtained = true
        end
    end
    if self.cameraPermissionObtained and self.locationPermissionObtained then
        self:OriJumpPanel()
    end
end

function KFCARCameraProxy:JumpPanel()
    self.cameraPermissionObtained = false
    self.locationPermissionObtained = false
    self.requestCode = ((FunctionPermission.Me())):RequestCameraPermission()
    if self.requestCode == 0 then
        self.cameraPermissionObtained = true
        self.requestCode = ((FunctionPermission.Me())):RequestFineLocationPermission()
        if self.requestCode == 0 then
            self.locationPermissionObtained = true
        end
    end
    if self.cameraPermissionObtained and self.locationPermissionObtained then
        self:OriJumpPanel()
    end
end

function KFCARCameraProxy:OriJumpPanel()
    if not self:CheckGPSisEnabledByUser() and not self:SelfTest() then
        self:ShowGPSMsg()
        return
    end
    if self.c1 == nil then
        self.c1 = coroutine.create(function()
            Input.location:Stop()
            Input.location:Start(0.1, 0.1)
            local maxWait = 20
            while true do
                local b1 = self:CheckGPSisEnabledByUser() or self:SelfTest()
                local b2 = self:CheckGPSLocationServiceStatus() or self:SelfTest()
                local b3 = self:CheckCameraPermission() or self:SelfTest()
                if b1 and b2 then
                    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                        { view = PanelConfig.KFCARCameraPanel, viewdata = nil })
                    self.c1 = nil
                    return
                end
                if b3 == false then
                    Input.location:Stop()
                    self.c1 = nil
                    return
                end
                helplog("maxWait" .. maxWait)
                maxWait = maxWait - 1
                if maxWait < 0 then
                    break
                end
                Yield(WaitForSeconds(1))
            end
            Input.location:Stop()
            self:ShowGPSMsg()
            self.c1 = nil
        end)
        coroutine.resume(self.c1)
        return
    else
        return
    end
end

function KFCARCameraProxy:CheckGPSisEnabledByUser()
    return Input.location.isEnabledByUser and true or false
end

function KFCARCameraProxy:CheckGPSLocationServiceStatus()
    if Input.location.status == LocationServiceStatus.Stopped then
        return false
    end
    if Input.location.status == LocationServiceStatus.Initializing then
        return false
    end
    if Input.location.status == LocationServiceStatus.Running then
        return true
    end
    if Input.location.status == LocationServiceStatus.Failed then
        return false
    else
        return false
    end
end

function KFCARCameraProxy:CheckCameraPermission()
    Yield(Application.RequestUserAuthorization(UserAuthorization.WebCam))
    if not Application.HasUserAuthorization(UserAuthorization.WebCam) then
        helplog("camera deny3")
        self:ShowCameraMsg()
        return false
    end
    local devices = UnityEngine.WebCamTexture.devices
    if devices == nil then
        self:ShowCameraMsg()
        return false
    end
    helplog("#devices" .. #devices)
    if #devices == 0 then
        self:ShowCameraMsg()
        return false
    else
        return true
    end
end

function KFCARCameraProxy:ShowCameraMsg()
    helplog("camera deny4")
    MsgManager.ConfirmMsgByID(28018)
end

function KFCARCameraProxy:ShowGPSMsg()
    helplog("camera deny5")
    MsgManager.ConfirmMsgByID(28014)
end

return KFCARCameraProxy
