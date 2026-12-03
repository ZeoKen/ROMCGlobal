-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ReturnInviteShareView.txt

autoImport("GeneralShareView")
ReturnInviteShareView = class("ReturnInviteShareView", GeneralShareView)
ReturnInviteShareView.ViewType = UIViewType.PopUpLayer
local screenShotWidth = -1
local screenShotHeight = 1080
local textureFormat = TextureFormat.RGB24
local texDepth = 24
local antiAliasing = ScreenShot.AntiAliasing.None
local shotName = "RO_InviteShareTemp"
ReturnInviteShareView.DefaultBg = "10th_share_bg"

function ReturnInviteShareView:GetBgTextureName(shareConfig)
    return shareConfig and shareConfig.ShareBg or ReturnInviteShareView.DefaultBg
end

function ReturnInviteShareView:Init()
    ReturnInviteShareView.super.Init(self)
end

function ReturnInviteShareView.FillCard(view, rootGO, inviteCode, shareConfig)
    local function find(name, parent)
        return view:FindGO(name, parent or rootGO)
    end

    local codeLabel = find("InviteCodeLabel")
    if codeLabel then
        local component = codeLabel:GetComponent(UILabel)
        component.text = inviteCode or ""
    end
    if shareConfig and shareConfig.ShareLogo then
        local rologo = find("ROLogo")
        if rologo then
            PictureManager.Instance:SetReturnInviteTexture(shareConfig.ShareLogo,
                rologo:GetComponent(UITexture))
        end
    end
    local qrcode = find("QRCode")
    local qrBg = find("QRCodeBg")
    if qrcode then
        local qrCodeName = ReturnActivityProxy.Instance:GetInviteShareQRCode()
        if qrCodeName then
            qrcode:SetActive(true)
            if qrBg then
                qrBg:SetActive(true)
            end
            PictureManager.Instance:SetReturnInviteTexture(qrCodeName,
                qrcode:GetComponent(UITexture))
        else
            qrcode:SetActive(false)
            if qrBg then
                qrBg:SetActive(false)
            end
        end
    end
    local groups = ReturnActivityProxy.Instance:GetInviteShareRewards()
    for i = 1, 2 do
        local groupGo = find("RewardGroup" .. i)
        if groupGo then
            local group = groups and groups[i]
            if group then
                groupGo:SetActive(true)
                local title = find("Title", groupGo)
                if title then
                    title:GetComponent(UILabel).text = group.title
                end
                ReturnInviteShareView.FillRewardCells(view, groupGo, group.items,
                    ReturnInviteShareView.RewardCellCount[i])
            else
                groupGo:SetActive(false)
            end
        end
    end
end

ReturnInviteShareView.RewardCellCount = { 2, 3 }

function ReturnInviteShareView.FillRewardCells(view, groupGo, items, count)
    local grid = view:FindGO("Grid", groupGo)
    if not grid then
        return
    end
    local cellPath = ResourcePathHelper.UICell("RewardGridCell")
    for i = 1, count do
        local cellGo = Game.AssetManager_UI:CreateAsset(cellPath, grid)
        if cellGo then
            local frame = view:FindGO("Frame", cellGo)
            if frame then
                frame:SetActive(false)
            end
            local item = items and items[i]
            if not item or not item.icon then
                cellGo:SetActive(false)
            else
                cellGo:SetActive(true)
                local icon = view:FindGO("Icon", cellGo)
                if icon then
                    IconManager:SetItemIcon(item.icon, icon:GetComponent(UISprite))
                end
                local num = view:FindGO("Num", cellGo)
                if num then
                    local component = num:GetComponent(UILabel)
                    component.text = item.num and 1 < item.num and "x" .. item.num or ""
                end
            end
        end
    end
    local uiGrid = grid:GetComponent(UIGrid)
    if uiGrid then
        uiGrid:Reposition()
    end
end

function ReturnInviteShareView:FindObj()
    local viewdata = self.viewdata and self.viewdata.viewdata
    local inviteCode = viewdata and viewdata.InviteCode
    if not inviteCode or inviteCode == "" then
        local data = ReturnActivityProxy.Instance.userReturnInviteData
        inviteCode = data and data.code
    end
    self.inviteCode = inviteCode
    self.shareConfig = ReturnActivityProxy.Instance:GetInviteShareConfig()
    self.screenShotHelper = self.gameObject:GetComponent(ScreenShotHelper)
    self.closeBtn = self:FindGO("CloseButton")
    self.copyBtn = self:FindGO("CopyBtn")
    self.bgTexture = self:FindGO("Bg"):GetComponent(UITexture)
    PictureManager.Instance:SetReturnInviteTexture(self:GetBgTextureName(self.shareConfig),
        self.bgTexture)
    PictureManager.ReFitFullScreen(self.bgTexture, 1)
    ReturnInviteShareView.FillCard(self, self.gameObject, self.inviteCode, self.shareConfig)
    local userName = self:FindGO("UserName")
    if userName then
        local component = userName:GetComponent(UILabel)
        component.text = Game.Myself.data.name or ""
    end
    local serverName = self:FindGO("ServerName")
    if serverName then
        local serverData = ((FunctionLogin.Me())):getCurServerData()
        local component = serverName:GetComponent(UILabel)
        component.text = serverData and serverData.name or ""
    end
    self.snsPlatform = {}
    local platformNames = { "QQ", "Wechat", "WechatMoments", "Sina", "Facebook", "Twitter", "line" }
    local platformKeys = {
        E_PlatformType.QQ, E_PlatformType.Wechat, E_PlatformType.WechatMoments, E_PlatformType.Sina,
        "fb", "twitter", "line"
    }
    for i = 1, #platformNames do
        local go = self:FindGO(platformNames[i])
        if go then
            local key = platformKeys[i]
            self.snsPlatform[ platformNames[i] ] = go
            self:AddClickEvent(go,
                function()
                    self:SharePicture(key, "", "")
                end)
        end
    end
    local sns = ReturnActivityProxy.Instance:GetInviteShareSnsPlatform()
    for _, go in pairs(self.snsPlatform) do
        go:SetActive(false)
    end
    if sns then
        for i = 1, #sns do
            local go = self.snsPlatform[ sns[i] ]
            if go then
                go:SetActive(true)
            end
        end
    end
    local snsAnchor = self:FindGO("Anchor_DownLeft")
    local snsGrid = snsAnchor and self:FindGO("Grid", snsAnchor)
    if snsGrid then
        ((snsGrid:GetComponent(UIGrid))):Reposition()
    end
end

function ReturnInviteShareView:AddEvt()
    self:AddClickEvent(self.closeBtn,
        function()
            self:CloseSelf()
        end)
    self:AddClickEvent(self.copyBtn,
        function()
            if self.inviteCode then
                ApplicationInfo.CopyToSystemClipboard(self.inviteCode)
                MsgManager.ShowMsgByID(40580)
            end
        end)
    self.chatBtn = self:FindGO("ChatBtn")
    if self.chatBtn then
        self:AddClickEvent(self.chatBtn,
            function()
                self:ShareToChat()
            end)
    end
end

function ReturnInviteShareView:ShareToChat()
    local sharedata = {}
    sharedata.type = ESHAREMSGTYPE.ESHARE_RETURN_INVITE_CODE
    ServiceChatCmdProxy.Instance:CallShareMsgCmd(sharedata)
    ReturnActivityProxy.Instance:CallInviteShare()
    MsgManager.ShowMsgByID(43187)
end

function ReturnInviteShareView:SharePicture(platform_type, content_title, content_body)
    local gmCm = NGUIUtil:GetCameraByLayername("Default")
    local ui = NGUIUtil:GetCameraByLayername("UI")
    self.closeBtn:SetActive(false)
    self.copyBtn:SetActive(false)
    if self.chatBtn then
        self.chatBtn:SetActive(false)
    end
    local platformVisible = {}
    for name, go in pairs(self.snsPlatform) do
        platformVisible[name] = go.activeSelf
        go:SetActive(false)
    end
    self.screenShotHelper:Setting(screenShotWidth, screenShotHeight, textureFormat, texDepth,
        antiAliasing)
    self.screenShotHelper:GetScreenShot(function(texture)
            self.closeBtn:SetActive(true)
            self.copyBtn:SetActive(true)
            if self.chatBtn then
                self.chatBtn:SetActive(true)
            end
            for name, go in pairs(self.snsPlatform) do
                if not self:ObjIsNil(go) then
                    go:SetActive(platformVisible[name] == true)
                end
            end
            if texture == nil then
                return
            end
            local picName = shotName .. tostring(os.time())
            local path = PathUtil.GetSavePath(PathConfig.TempShare) .. "/" .. picName
            ScreenShot.SaveJPG(texture, path, 100)
            path = path .. ".jpg"
            ReturnActivityProxy.Instance:CallInviteShare()
            if BranchMgr.IsChina() then
                SocialShare.Instance:ShareImage(path, content_title, content_body, platform_type,
                    function(succMsg)
                        ROFileUtils.FileDelete(path)
                    end,
                    function(failCode, failMsg)
                        ROFileUtils.FileDelete(path)
                        MsgManager.FloatMsg(nil, failMsg or "error")
                    end,
                    function()
                        ROFileUtils.FileDelete(path)
                    end)
            else
                local overseasManager = OverSeas_TW.OverSeasManager.GetInstance()
                if platform_type == "fb" then
                    overseasManager:ShareImg(path, content_title, OverseaHostHelper.Share_URL,
                        content_body,
                        function(msg)
                            ROFileUtils.FileDelete(path)
                            if msg == "1" then
                                MsgManager.FloatMsgTableParam(nil, ZhString.FaceBookShareSuccess)
                            else
                                MsgManager.FloatMsgTableParam(nil, ZhString.FaceBookShareFailed)
                            end
                        end)
                else
                    overseasManager:ShareImgWithChannel(path, content_title,
                        OverseaHostHelper.Share_URL, content_body, platform_type,
                        function(msg)
                            ROFileUtils.FileDelete(path)
                            if msg ~= "1" then
                                MsgManager.FloatMsgTableParam(nil, ZhString.LineNotInstalled)
                            end
                        end)
                end
            end
        end,
        gmCm, ui)
end
