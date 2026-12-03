-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Info/ApplicationInfo.txt

ApplicationInfo = {}
local screenSize = NGUITools.screenSize
local systemMemorySize = SystemInfo.systemMemorySize
local targetFrameRate = Application.targetFrameRate

function ApplicationInfo.GetRunPlatform()
    return Application.platform
end

function ApplicationInfo.IsRunOnEditor()
    if ApplicationInfo.isEditor ~= nil then
        return ApplicationInfo.isEditor
    end
    local platform = ApplicationInfo.GetRunPlatform()
    ApplicationInfo.isEditor = platform == RuntimePlatform.OSXEditor
        or platform == RuntimePlatform.WindowsEditor
    return ApplicationInfo.isEditor
end

function ApplicationInfo.IsWindows()
    return ApplicationInfo.IsRunOnWindowns()
end

function ApplicationInfo.IsMobile()
    local runtimePlatform = ApplicationInfo.GetRunPlatform()
    return runtimePlatform == RuntimePlatform.Android
        or runtimePlatform == RuntimePlatform.IPhonePlayer
end

function ApplicationInfo.IsRunOnMSWindows()
    return Application.platform == RuntimePlatform.WindowsPlayer
end

function ApplicationInfo.IsPcWebPay()
    if not ApplicationInfo.IsRunOnWindowns() then
        return false
    end
    return (BranchMgr.IsTW() or BranchMgr.IsJapan() or BranchMgr.IsKorea()) and true or false
end

function ApplicationInfo.IsRunOnWindowns()
    local platform = ApplicationInfo.GetRunPlatform()
    if ApplicationInfo.TEST_WINDOWS_ON_EDITOR == nil then
        ApplicationInfo.TEST_WINDOWS_ON_EDITOR = PlayerPrefs.GetInt("ApplicationInfo.TEST_WINDOWS_ON_EDITOR",
                0)
            == 1
    end
    if ApplicationInfo.TEST_WINDOWS_ON_EDITOR then
        return platform == RuntimePlatform.WindowsPlayer or ApplicationInfo.IsRunOnEditor()
    else
        return platform == RuntimePlatform.WindowsPlayer
    end
end

function ApplicationInfo.EnableTestWindowsOnEditor(enable)
    if not ApplicationInfo.IsRunOnEditor() then
        return
    end
    if enable then
        ApplicationInfo.TEST_WINDOWS_ON_EDITOR = true
        PlayerPrefs.SetInt("ApplicationInfo.TEST_WINDOWS_ON_EDITOR", 1)
        PlayerPrefs.Save()
        if ApplicationInfo.IsRunOnWindowns() then
            LocalSaveProxy.Instance:ClearSetting()
            local Game2 = Game
            Game2.InputKey = InputKey and InputKey.Instance
            local Game3 = Game
            Game3.WindowSetting = WindowSetting and WindowSetting.Instance
            Game.HotKeyManager:Init()
            Game.HotKeyManager:Launch()
            UIManagerProxy.Instance:NeedEnableAndroidKey(false)
        end
    else
        ApplicationInfo.TEST_WINDOWS_ON_EDITOR = nil
        PlayerPrefs.SetInt("ApplicationInfo.TEST_WINDOWS_ON_EDITOR", 0)
        PlayerPrefs.Save()
        LocalSaveProxy.Instance:ClearSetting()
        Game.HotKeyManager:Shutdown()
        UIManagerProxy.Instance:NeedEnableAndroidKey(true,
            UIManagerProxy.GetDefaultNeedEnableAndroidKeyCallback())
    end
end

function ApplicationInfo.OpenPCRechargeUrl()
    if not ApplicationInfo.IsRunOnWindowns() then
        return
    end
    local url = GameConfig.NewRecharge.PCRechargeUrl
    if url then
        ApplicationInfo.OpenUrl(url)
    end
end

local isRunOnEmulator = nil

function ApplicationInfo.IsEmulator()
    if isRunOnEmulator == nil then
        isRunOnEmulator = ExternalInterfaces.IsEmulator()
        redlog("is emulator :" .. tostring(isRunOnEmulator))
    end
    return isRunOnEmulator
end

function ApplicationInfo.GetVersion()
    return Application.version
end

function ApplicationInfo.GetScreenSize()
    return screenSize
end

local isAndroidNotchScreen = nil

function ApplicationInfo.TrySetSafeAreaSides(l, t, r, b, ignoreAndroidNotchScreenCheck)
    if BackwardCompatibilityUtil.CompatibilityMode_V29 then
        return
    end
    if isAndroidNotchScreen == nil and ApplicationInfo.GetRunPlatform() == RuntimePlatform.Android then
        isAndroidNotchScreen = ExternalInterfaces.IsNotchScreen()
    end
    if ignoreAndroidNotchScreenCheck or isAndroidNotchScreen ~= false then
        SafeArea.on = true
        local ins = SafeArea.Instance
        ins.l = l
        ins.t = t
        ins.r = r
        ins.b = b
        return
    end
    SafeArea.on = false
    LogUtility.Warning("Not NotchScreen. SafeArea.on is set to false.")
end

function ApplicationInfo.OpenUrl(url)
    if type(url) == "string" and url:sub(0, 7) == "sysurl:" then
        Application.OpenURL(url:sub(8))
        return
    end
    if ApplicationInfo.IsWindows() or ApplicationInfo.IsRunOnEditor() then
        Application.OpenURL(url)
    else
        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
            { view = PanelConfig.WebViewPanel, viewdata = { directurl = url } })
    end
end

function ApplicationInfo.GetSystemLanguage()
    return ((OverSea.LangManager.Instance())):CurLangInt()
end

function ApplicationInfo.Quit()
    if BackwardCompatibilityUtil.CompatibilityMode_V69 then
        Application.Quit()
    else
        ApplicationHelper.Quit()
    end
end

function ApplicationInfo.CopyToSystemClipboard(contents)
    return ClipboardManager.CopyToClipBoard(contents) == 0
end

function ApplicationInfo.GetCopyBuffer()
    return ClipboardManager.GetCopyBuffer()
end

function ApplicationInfo.GetRunPlatformStr()
    local runtimePlatform = ApplicationInfo.GetRunPlatform()
    local phoneplat = "editor"
    if runtimePlatform == RuntimePlatform.Android then
        phoneplat = "Android"
    elseif runtimePlatform == RuntimePlatform.IPhonePlayer then
        phoneplat = "iOS"
    elseif runtimePlatform == RuntimePlatform.WindowsPlayer then
        phoneplat = "Windows"
    elseif runtimePlatform == RuntimePlatform.WindowsEditor then
        phoneplat = "Windows"
    elseif runtimePlatform == RuntimePlatform.OSXEditor then
        phoneplat = "OSX"
    end
    return phoneplat
end

function ApplicationInfo.NeedOpenVoiceRealtime()
    return false
end

function ApplicationInfo.NeedOpenVoiceSend()
    if ApplicationInfo.IsWindows() then
        return not GameConfig.SystemForbid.OpenVoiceSendForWindows
    else
        return not GameConfig.SystemForbid.OpenVoiceSend
    end
end

function ApplicationInfo.IsIOSVersionUnder(v)
    if type(v) ~= "number" then
        return false
    end
    if Application.platform ~= RuntimePlatform.IPhonePlayer then
        return false
    end
    local version = ExternalInterfaces.GetIOSVersion()
    if version == nil then
        return false
    end
    local version_s = string.split(version, ".")
    if version_s[1] then
        local result = tonumber(version_s[1])
        version = result or nil
    else
        version = nil
    end
    return not (not version or not (version <= v))
end

function ApplicationInfo.IsDebugModeForWindows()
    return true
end

function ApplicationInfo.GetSystemMemorySize()
    return systemMemorySize
end

function ApplicationInfo.SetTargetFrameRate(frameRate)
    if frameRate == 30 or frameRate == 60 or frameRate == 45 then
        targetFrameRate = frameRate
        RenderingManager.Instance:SetCustomFrameCount(frameRate)
        return
    else
        return
    end
end

function ApplicationInfo.GetTargetFrameRate()
    return targetFrameRate
end

function ApplicationInfo.GetDeviceModel()
    if not ApplicationInfo.deviceModel then
        ApplicationInfo.deviceModel = SystemInfo.deviceModel
    end
    return ApplicationInfo.deviceModel
end

function ApplicationInfo.GetAppleDeviceVersion(deviceName)
    local deviceModel = ApplicationInfo.GetDeviceModel()
    local startPos = string.find(deviceModel, deviceName)
    local endPos = string.find(deviceModel, ",")
    local num
    if startPos then
        local tonumber2 = tonumber
        local sub = string.sub
        local value = deviceModel
        local num2 = startPos + string.len(deviceName)
        num = tonumber2(sub(value, num2, endPos and endPos - 1 or string.len(deviceModel))) or -1
    else
        num = -1
    end
    return num
end

function ApplicationInfo.GetAppleDeviceSubVersion()
    if ApplicationInfo.appleDeviceSubVersion then
        return ApplicationInfo.appleDeviceSubVersion
    end
    do
        local deviceModel = ApplicationInfo.GetDeviceModel()
        local startPos = string.find(deviceModel, ",")
        local ApplicationInfo2 = ApplicationInfo
        ApplicationInfo2.appleDeviceSubVersion = startPos
            and tonumber(string.sub(deviceModel, startPos + 1, string.len(deviceModel)))
            or -1
    end
    return ApplicationInfo.appleDeviceSubVersion
end

function ApplicationInfo.GetIphoneDeviceVersion()
    if not ApplicationInfo.iphoneDeivceVersion then
        ApplicationInfo.iphoneDeivceVersion = ApplicationInfo.GetAppleDeviceVersion("iPhone")
    end
    return ApplicationInfo.iphoneDeivceVersion
end

function ApplicationInfo.GetIpadDeviceVersion()
    if not ApplicationInfo.ipadDeivceVersion then
        ApplicationInfo.ipadDeivceVersion = ApplicationInfo.GetAppleDeviceVersion("iPad")
    end
    return ApplicationInfo.ipadDeivceVersion
end

function ApplicationInfo.IsIphone7P_or_Worse()
    local diviceVersion = ApplicationInfo.GetIphoneDeviceVersion()
    return 0 <= diviceVersion and diviceVersion < 10
end

function ApplicationInfo.IsIpad6_or_Worse()
    local diviceVersion = ApplicationInfo.GetIpadDeviceVersion()
    local subVersion = ApplicationInfo.GetAppleDeviceSubVersion()
    if diviceVersion < 0 or subVersion < 0 then
        return false
    end
    return diviceVersion < 7 or diviceVersion == 7 and subVersion < 7
end

function ApplicationInfo.GetDeviceStats()
    local tbl4 = {}
    local tbl = { name = "deviceid", value = SystemInfo.deviceUniqueIdentifier }
    local tbl2 = { name = "branch", value = BranchMgr.GetBranchName() }
    local tbl3 = { name = "isSimulator" }
    tbl3.value = ApplicationInfo.IsEmulator() and "y" or "n"
    local tbl5 = { name = "model", value = SystemInfo.deviceModel }
    local tbl6 = { name = "gpuname", value = SystemInfo.graphicsDeviceName }
    local tbl7 = { name = "gputype", value = SystemInfo.graphicsDeviceType }
    local tbl8 = { name = "gpuvendor", value = SystemInfo.graphicsDeviceVendor }
    local tbl9 = { name = "gpushaderlevel", value = SystemInfo.graphicsShaderLevel }
    local tbl10 = { name = "maxtexsize", value = SystemInfo.maxTextureSize }
    local tbl11 = { name = "npot", value = SystemInfo.npotSupport }
    local tbl12 = { name = "proctype", value = SystemInfo.processorType }
    local tbl13 = { name = "rtcount", value = SystemInfo.supportedRenderTargetCount }
    local tbl14 = { name = "spttexarray" }
    tbl14.value = SystemInfo.supports2DArrayTextures and "y" or "n"
    local tbl15 = { name = "spt3drt" }
    tbl15.value = SystemInfo.supports3DRenderTextures and "y" or "n"
    local tbl16 = { name = "spt3dtex" }
    tbl16.value = SystemInfo.supports3DTextures and "y" or "n"
    local tbl17 = { name = "sptgeoshader" }
    tbl17.value = SystemInfo.supportsGeometryShaders and "y" or "n"
    local tbl18 = { name = "sptinstancing" }
    tbl18.value = SystemInfo.supportsInstancing and "y" or "n"
    local tbl19 = { name = "spttesselshader" }
    tbl19.value = SystemInfo.supportsTessellationShaders and "y" or "n"
    local tbl20 = { name = "sptcomputeshader" }
    tbl20.value = SystemInfo.supportsComputeShaders and "y" or "n"
    local tbl21 = { name = "sptstreamingmipmap" }
    tbl21.value = SystemInfo.supportsMipStreaming and "y" or "n"
    local tbl22 = { name = "sptastc44" }
    tbl22.value = SystemInfo.SupportsTextureFormat(TextureFormat.ASTC_4x4) and "y" or "n"
    local tbl23 = { name = "sptastc55" }
    tbl23.value = SystemInfo.SupportsTextureFormat(TextureFormat.ASTC_5x5) and "y" or "n"
    local tbl24 = { name = "sptrgbahalf" }
    tbl24.value = SystemInfo.SupportsTextureFormat(TextureFormat.RGBAHalf) and "y" or "n"
    local tbl25 = { name = "sptrgbafloat" }
    tbl25.value = SystemInfo.SupportsTextureFormat(TextureFormat.RGBAFloat) and "y" or "n"
    local tbl26 = { name = "sptetc2rgb" }
    tbl26.value = SystemInfo.SupportsTextureFormat(TextureFormat.ETC2_RGB) and "y" or "n"
    local tbl27 = { name = "sptetc2rgba8" }
    tbl27.value = SystemInfo.SupportsTextureFormat(TextureFormat.ETC2_RGBA8) and "y" or "n"
    local tbl28 = { name = "sptrfloat" }
    tbl28.value = SystemInfo.SupportsTextureFormat(TextureFormat.RFloat) and "y" or "n"
    local tbl29 = { name = "sptrtargbfloat" }
    tbl29.value = SystemInfo.SupportsRenderTextureFormat(RenderTextureFormat.ARGBFloat) and "y"
        or "n"
    local tbl30 = { name = "sptrtargbhalf" }
    tbl30.value = SystemInfo.SupportsRenderTextureFormat(RenderTextureFormat.ARGBHalf) and "y"
        or "n"
    local tbl31 = { name = "sprtrtargb64" }
    tbl31.value = SystemInfo.SupportsRenderTextureFormat(RenderTextureFormat.ARGB64) and "y" or "n"
    local tbl32 = { name = "sprtrtrfloat" }
    tbl32.value = SystemInfo.SupportsRenderTextureFormat(RenderTextureFormat.RFloat) and "y" or "n"
    tbl4[1] = tbl
    tbl4[2] = tbl2
    tbl4[3] = tbl3
    tbl4[4] = tbl5
    tbl4[5] = tbl6
    tbl4[6] = tbl7
    tbl4[7] = tbl8
    tbl4[8] = tbl9
    tbl4[9] = tbl10
    tbl4[10] = tbl11
    tbl4[11] = tbl12
    tbl4[12] = tbl13
    tbl4[13] = tbl14
    tbl4[14] = tbl15
    tbl4[15] = tbl16
    tbl4[16] = tbl17
    tbl4[17] = tbl18
    tbl4[18] = tbl19
    tbl4[19] = tbl20
    tbl4[20] = tbl21
    tbl4[21] = tbl22
    tbl4[22] = tbl23
    tbl4[23] = tbl24
    tbl4[24] = tbl25
    tbl4[25] = tbl26
    tbl4[26] = tbl27
    tbl4[27] = tbl28
    tbl4[28] = tbl29
    tbl4[29] = tbl30
    tbl4[30] = tbl31
    tbl4[31] = tbl32
    return tbl4
end
