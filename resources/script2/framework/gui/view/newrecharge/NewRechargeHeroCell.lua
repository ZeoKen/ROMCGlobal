-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/NewRecharge/NewRechargeHeroCell.txt

local BaseCell = autoImport("BaseCell")
NewRechargeHeroCell = class("NewRechargeHeroCell", BaseCell)
NewRechargeHeroCell_Event = {
    PreView = "NewRechargeHeroCell_Event_PreView",
    Buy = "NewRechargeHeroCell_Event_Buy",
    More = "NewRechargeHeroCell_Event_More",
    ClickItem1 = "NewRechargeHeroCell_Event_ClickItem1",
    ClickItem2 = "NewRechargeHeroCell_Event_ClickItem2",
    GetTimeOut = "NewRechargeHeroCell_Event_GetTimeOut",
    ToPack = "NewRechargeHeroCell_Event_ToPack"
}
if GameConfig.NewClassEquip then
    local typeBranchNameIdMap = GameConfig.NewClassEquip.typeBranchNameIdMap
end

function NewRechargeHeroCell:Init()
    self.heroTexture = self:FindComponent("herotexture", UITexture)
    self.classIcon = self:FindComponent("classicon", UISprite)
    self.classNameSprite = SpriteLabel.new(self:FindGO("classname"), 300, 40, 40, true)
    self.classDesc = self:FindComponent("classdesc", UILabel)
    self.u_leftTimeGO = self:FindGO("lefttimeicon")
    self.u_leftTime = self:FindComponent("lefttimeicon/lefttime", UILabel)
    self.rbgGO = self:FindGO("rbg")
    self.itemIcon1GO = self:FindGO("rbg/itemicon1")
    self.itemIcon1 = self.itemIcon1GO:GetComponent(UISprite)
    self.itemIcon2GO = self:FindGO("rbg/itemicon2")
    self.itemIcon2 = self.itemIcon2GO:GetComponent(UISprite)
    self.videoGO = self:FindGO("movietexture")
    self.videoPlayerNGUI = self.videoGO:GetComponent(VideoPlayerNGUI)
    self.playVideoBtn = self:FindGO("playBtn", self.videoGO)

    function self.videoPlayerNGUI.onStarted()
        self.playVideoBtn:SetActive(false)
    end

    function self.videoPlayerNGUI.onError()
        self.playVideoBtn:SetActive(false)
    end

    self:AddClickEvent(self.videoGO,
        function()
            self:PlayVideo(false)
        end)
    self:AddClickEvent(self.playVideoBtn,
        function()
            self:PlayVideo(true)
        end)
    self.previewButton = self:FindGO("previewbutton")
    self:AddClickEvent(self.previewButton,
        function(go)
            self:PassEvent(NewRechargeHeroCell_Event.PreView, self)
        end)
    self.buyedtip = self:FindGO("buyedtip")
    self.buyButton = self:FindGO("buybutton")
    self.priceLabel = self:FindComponent("buybutton/pricelabel", UILabel)
    self.priceIcon = self:FindComponent("buybutton/priceicon", UISprite)
    self.priceBg = self:FindGO("buybutton/pricebg")
    self.getLabel = self:FindGO("buybutton/getlabel")
    self.buyPrecondition = self:FindGO("precondition", self.buyButton)
    self.buyPreconditionLabelGO = self:FindGO("preconditlabel", self.buyPrecondition)
    self.buyPreconditionLabel = self.buyPreconditionLabelGO:GetComponent(UILabel)
    self.buyPreconditionBg = self:FindComponent("preconditbg", UISprite, self.buyPrecondition)

    function self.buyPreconditionLabel.onPostFill(widget)
        if 202 <= self.buyPreconditionLabel.width then
            self.buyPreconditionLabel.width = 199
            self.buyPreconditionLabel.overflowMethod = 3
            LuaGameObject.SetLocalPositionGO(self.buyPreconditionLabelGO, -101, -9, 0)
        end
        self.buyPreconditionBg.width = self.buyPreconditionLabel.width + 38
        self.buyPreconditionBg.height = self.buyPreconditionLabel.height + 35
    end

    self.buyButton_sp = self.buyButton:GetComponent(UISprite)
    self.buyButton_collider = self.buyButton:GetComponent(BoxCollider)
    self:AddClickEvent(self.buyButton,
        function(go)
            self:PassEvent(NewRechargeHeroCell_Event.Buy, self)
        end)
    self.morelabel = self:FindGO("rbg/morelabel")
    self:AddClickEvent(self.morelabel,
        function(go)
            self:PassEvent(NewRechargeHeroCell_Event.More, self)
        end)
    self:AddClickEvent(self.itemIcon1GO,
        function(go)
            self:PassEvent(NewRechargeHeroCell_Event.ClickItem1, self)
        end)
    self:AddClickEvent(self.itemIcon2GO,
        function(go)
            self:PassEvent(NewRechargeHeroCell_Event.ClickItem2, self)
        end)
    self.topackButton = self:FindGO("topackbutton")
    self:AddClickEvent(self.topackButton,
        function(go)
            self:PassEvent(NewRechargeHeroCell_Event.ToPack, self)
        end)
    self.topackButton_sp = self.topackButton:GetComponent(UIMultiSprite)
    self.topackButton_collider = self.topackButton:GetComponent(BoxCollider)
    self.topackButton_lb = self.topackButton:GetComponentInChildren(UILabel)
    self.lotteryShortCutBtn = self:FindGO("LotteryShortCut")
    self:AddClickEvent(self.lotteryShortCutBtn,
        function(go)
            FunctionLottery.Me():OpenNewLotteryByType(LotteryType.SpaceTime)
        end)
end

function NewRechargeHeroCell:SetBuyType(t)
    if t == 1 then
        self.priceLabel.gameObject:SetActive(true)
        self.priceIcon.gameObject:SetActive(true)
        self.priceBg:SetActive(true)
        self.getLabel:SetActive(false)
    else
        self.priceLabel.gameObject:SetActive(false)
        self.priceIcon.gameObject:SetActive(false)
        self.priceBg:SetActive(false)
        self.getLabel:SetActive(true)
    end
end

function NewRechargeHeroCell:ActiveBuyButton(b)
    if b then
        self.priceLabel.effectColor = LuaGeometry.GetTempColor(0.7725490196078432,
            0.5607843137254902, 0.011764705882352941, 1)
        self.priceIcon.color = LuaGeometry.GetTempColor(1, 1, 1, 1)
        self.buyButton_sp.color = LuaGeometry.GetTempColor(1, 1, 1, 1)
        self.buyButton_collider.enabled = true
    else
        self.priceLabel.effectColor = LuaGeometry.GetTempColor(0.615686274509804, 0.615686274509804,
            0.615686274509804, 1)
        self.priceIcon.color = LuaGeometry.GetTempColor(0.00392156862745098, 0.00784313725490196,
            0.011764705882352941, 1)
        self.buyButton_sp.color = LuaGeometry.GetTempColor(0.00392156862745098, 0.00784313725490196,
            0.011764705882352941, 1)
        self.buyButton_collider.enabled = false
    end
end

local TeamFunctionIcon = { [1] = "skill_icon_02", [2] = "skill_icon_03", [3] = "skill_icon_01" }

function NewRechargeHeroCell:SetData(data)
    self.data = data
    PictureManager.Instance:SetHeroTexture(data.heropic, self.heroTexture)
    self.heroTexture:MakePixelPerfect()
    if data.teamfunction then
        local functionIcon = TeamFunctionIcon[data.teamfunction] or "skill_icon_01"
        TimeTickManager.Me():CreateOnceDelayTick(100,
            function(owner, deltaTime)
                self.classNameSprite:SetText(data.classname
                    .. string.format("{uiicon=%s}", functionIcon))
                self:UpdateLeftTime(true)
            end,
            self, 526)
    else
        self.classNameSprite:SetText(data.classname)
        self:UpdateLeftTime(false)
    end
    self.classDesc.text = data.classdesc
    self.priceLabel.text = data.price
    self.previewButton:SetActive(data.preview)
    if data.isbuy then
        self.buyedtip:SetActive(true)
        self.buyButton:SetActive(false)
        self.buyPrecondition:SetActive(false)
    else
        self.buyedtip:SetActive(false)
        self.buyButton:SetActive(true)
        if self.data.addway or self.data.helpid then
            self:SetBuyType(2)
            self.buyPrecondition:SetActive(false)
        else
            self:SetBuyType(1)
            local canBuy, previewClass = ProfessionProxy.Instance:CheckHeroCanBuy(data.classid)
            self:ActiveBuyButton(canBuy)
            if canBuy or not previewClass then
                self.buyPrecondition:SetActive(false)
            else
                self.buyPrecondition:SetActive(true)
                local classConfig = Table_Class[data.classid]
                local originId = classConfig and classConfig.OriginId
                local targetOriginID = nil
                if not originId or not (2 <= #originId) then
                    targetOriginID = originId and originId[1]
                else
                    for i = 1, #originId do
                        local _config = Table_Class[ originId[i] ]
                        if _config
                            and _config.gender
                            and _config.gender == MyselfProxy.Instance:GetMySex() then
                            targetOriginID = originId[i]
                            break
                        end
                    end
                end
                if targetOriginID then
                    local rootBranchName = Table_Class[targetOriginID].NameZh
                    local targetAdvanceClass = nil
                    if not previewClass or not (2 <= #previewClass) then
                        targetAdvanceClass = previewClass and previewClass[1]
                    else
                        for i = 1, #previewClass do
                            local _config = Table_Class[ previewClass[i] ]
                            if _config
                                and _config.gender
                                and _config.gender == MyselfProxy.Instance:GetMySex() then
                                targetAdvanceClass = previewClass[i]
                            end
                        end
                    end
                    local previewClassName = Table_Class[targetAdvanceClass]
                        and Table_Class[targetAdvanceClass].NameZh
                    local classDepth = ProfessionProxy.Instance:GetDepthByClassId(targetAdvanceClass)
                    self.buyPreconditionLabel.text = string.format(ZhString.NewRechargeHeroCell_HeroAdvanceClass,
                        rootBranchName, ZhString["ProfessionPage_ClassDepth" .. classDepth],
                        previewClassName)
                    self.buyPreconditionLabel.overflowMethod = 2
                    self.buyPreconditionLabel:MakePixelPerfect()
                end
            end
        end
    end
    local branchid = data.branchId
    local packageInfo = NewRechargeProxy.Instance:GetHeroCombinePackInfo(branchid)
    if packageInfo then
        self.topackButton:SetActive(true)
        if packageInfo.allBought then
            self.topackButton_sp.CurrentState = 1
            self.topackButton_collider.enabled = true
            self.topackButton_lb.text = ZhString.HappyShop_SoldOut
            self.topackButton_lb.fontSize = 22
            self.topackButton_lb.effectColor = Color(0.4980392156862745, 0.4980392156862745,
                0.4980392156862745, 1)
        else
            self.topackButton_sp.CurrentState = 0
            self.topackButton_collider.enabled = true
            self.topackButton_lb.text = ZhString.NewRechargeHeroCell_Pack
            if BranchMgr.IsChina() then
                self.topackButton_lb.fontSize = 22
            else
                self.topackButton_lb.fontSize = 18
            end
            self.topackButton_lb.effectColor = Color(0.9450980392156862, 0.5725490196078431,
                0.10588235294117647, 1)
        end
    else
        self.topackButton:SetActive(false)
    end
    if branchid == 821 then
        local isLotteryOpen = LotteryProxy.Instance:CheckLotteryOpen(LotteryType.SpaceTime)
        if isLotteryOpen then
            self.lotteryShortCutBtn:SetActive(true)
        else
            self.lotteryShortCutBtn:SetActive(false)
        end
    else
        self.lotteryShortCutBtn:SetActive(false)
    end
    IconManager:SetNewProfessionIcon(data.classicon, self.classIcon)
    IconManager:SetItemIcon(data.costicon, self.priceIcon)
    if data.reward then
        self.rbgGO:SetActive(true)
        local reward = data.reward[1]
        local rid2 = data.reward[2]
        if reward then
            self.itemIcon1GO:SetActive(true)
            IconManager:SetItemIcon(Table_Item[reward].Icon, self.itemIcon1)
        else
            self.itemIcon1GO:SetActive(false)
        end
        if rid2 then
            self.itemIcon2GO:SetActive(true)
            IconManager:SetItemIcon(Table_Item[rid2].Icon, self.itemIcon2)
        else
            self.itemIcon2GO:SetActive(false)
        end
    else
        self.rbgGO:SetActive(false)
    end
    self.videoPath = self.data.video
    self:PlayBgm()
end

function NewRechargeHeroCell:RemoveTimeTick()
    TimeTickManager.Me():ClearTick(self)
end

function NewRechargeHeroCell:UpdateLeftTime(rePos)
    if self.m_tickTime then
        TimeTickManager.Me():ClearTick(self, 988)
        self.m_tickTime = nil
    end
    local leftTime, d, h, m, s = self.data:GetLeftTime()
    if not leftTime or not (0 < leftTime) then
        self.u_leftTimeGO.gameObject:SetActive(false)
    elseif leftTime <= 0 then
        self.u_leftTimeGO.gameObject:SetActive(false)
    else
        self.u_leftTimeGO.gameObject:SetActive(true)
        if rePos then
            local spGO = self.classNameSprite:GetSprite(0)
            local sx, sy, sz = LuaGameObject.InverseTransformPointByTransform(self.trans,
                spGO.transform, Space.World)
            LuaGameObject.SetLocalPositionGO(self.u_leftTimeGO, sx + 40, sy + 20.0, sz)
        else
            LuaGameObject.SetLocalPositionGO(self.u_leftTimeGO, 40, 217, 0)
        end
        if d ~= 0 or h ~= 0 then
            self.m_tickTime = TimeTickManager.Me():CreateTick(0, 60000, self.mUpdateLeftTime, self,
                988)
        else
            self.m_tickTime = TimeTickManager.Me():CreateTick(0, 1000, self.mUpdateLeftTime, self,
                988)
        end
    end
end

function NewRechargeHeroCell:mUpdateLeftTime()
    local leftTime, d, h, m, s = self.data:GetLeftTime()
    if not leftTime then
        TimeTickManager.Me():ClearTick(self, 988)
        self.m_tickTime = nil
        self:PassEvent(NewRechargeHeroCell_Event.GetTimeOut, self)
        return
    end
    if leftTime <= 0 then
        return
    end
    if 0 < d then
        self.u_leftTime.text = string.format(ZhString.NewRechargeHeroCell_LeftTime, d, h)
    elseif 0 < h then
        self.u_leftTime.text = string.format(ZhString.NewRechargeHeroCell_LeftTime_Hour, h, m)
    else
        self.u_leftTime.text = string.format(ZhString.NewRechargeHeroCell_LeftTime_Min, m, s)
    end
end

function NewRechargeHeroCell:PlayBgm()
    if self.data.bgm and self.data.bgm ~= "" then
        FunctionBGMCmd.Me():PlayUIBgm(self.data.bgm, 0)
    end
end

local function F_SafePlayVideo(videoPlayerNGUI)
    videoPlayerNGUI:Play()
    videoPlayerNGUI.volume = ((FunctionPerformanceSetting.Me())):GetBGMSetting()
end

local function F_SafePauseVideo(videoPlayerNGUI)
    videoPlayerNGUI:Pause()
end

local function F_SafeOpenVideo(videoPlayerNGUI, videoPath, pathAbsolute)
    local video = videoPath
    local video_Branched = FunctionVideoStorage.GetBranchedVideoName(videoPath)
    videoPath = VideoPanel.VideoPath .. video_Branched
    if FileHelper.ExistFile(videoPath) then
        videoPlayerNGUI:OpenVideo(videoPath, pathAbsolute)
        return
    end
    videoPath = VideoPanel.VideoPath .. video
    if FileHelper.ExistFile(videoPath) then
        videoPlayerNGUI:OpenVideo(videoPath, pathAbsolute)
        return
    end
    videoPath = Application.streamingAssetsPath .. "/Videos/" .. video_Branched
    if FileHelper.ExistFile(videoPath) then
        videoPlayerNGUI:OpenVideo(videoPath, pathAbsolute)
        return
    end
    videoPath = Application.streamingAssetsPath .. "/Videos/" .. video
    if FileHelper.ExistFile(videoPath) then
        videoPlayerNGUI:OpenVideo(videoPath, pathAbsolute)
        return
    end
    local url_b = XDCDNInfo.GetVideoServerURL() .. FunctionVideoStorage.GetVideoPath(video_Branched)
    local url = XDCDNInfo.GetVideoServerURL() .. FunctionVideoStorage.GetVideoPath(video)
    HTTPRequest.Head(url_b,
        function(x)
            if NetIngPersonalPhoto.Ins().netIngTerminated then
                return
            end
            do
                local unityWebRequest = x
                local responseCode = unityWebRequest.responseCode
                redlog("VideoPanel:Head responseCode:", responseCode)
                if responseCode == 200 then
                    videoPlayerNGUI:OpenVideo(url_b, pathAbsolute)
                else
                    videoPlayerNGUI:OpenVideo(url, pathAbsolute)
                end
            end
        end)
end

local function F_SafeCloseVideo(videoPlayerNGUI)
    videoPlayerNGUI:Close()
end

local function F_SafeVideo_loop(videoPlayerNGUI, b)
    videoPlayerNGUI.loop = b
end

function NewRechargeHeroCell:PlayVideo(b)
    if not self.nowVideoPath then
        return
    end
    if Slua.IsNull(self.videoGO) or not self.videoGO.activeSelf then
        return
    end
    local exeRet, errorMsg = nil
    if b then
        exeRet, errorMsg = xpcall(F_SafePlayVideo, debug.traceback, self.videoPlayerNGUI)
        if exeRet then
            self.playVideoBtn:SetActive(false)
        end
    else
        exeRet, errorMsg = xpcall(F_SafePauseVideo, debug.traceback, self.videoPlayerNGUI)
        if exeRet then
            self.playVideoBtn:SetActive(true)
        end
    end
    if not exeRet then
        LogUtility.Error(tostring(errorMsg))
    end
end

function NewRechargeHeroCell:OpenVideo(autoStart)
    if self.videoPath == self.nowVideoPath then
        return
    end
    if self.nowVideoPath then
        self:CloseVideo()
    end
    self.videoGO:SetActive(true)
    self.nowVideoPath = self.videoPath
    do
        local exeRet, errorMsg = nil
        exeRet, errorMsg = xpcall(F_SafeOpenVideo, debug.traceback, self.videoPlayerNGUI,
            self.nowVideoPath, true)
        if not exeRet then
            LogUtility.Error(tostring(errorMsg))
            self.playVideoBtn:SetActive(false)
        end
        exeRet, errorMsg = xpcall(F_SafeVideo_loop, debug.traceback, self.videoPlayerNGUI, true)
        if not exeRet then
            LogUtility.Error(tostring(errorMsg))
        end
        self.videoPlayerNGUI.autoStart = autoStart or false
    end
end

function NewRechargeHeroCell:CloseVideo()
    if Slua.IsNull(self.videoGO) then
        return
    end
    if self.nowVideoPath then
        self.nowVideoPath = nil
    end
    if Slua.IsNull(self.videoGO) or not self.videoGO.activeSelf then
        return
    end
    do
        local exeRet, errorMsg = xpcall(F_SafeCloseVideo, debug.traceback, self.videoPlayerNGUI)
        if not exeRet then
            LogUtility.Error(tostring(errorMsg))
        end
    end
end

function NewRechargeHeroCell:OnCellDestroy()
    self.buyPreconditionLabel.onPostFill = nil
    self:CloseVideo()
    self:RemoveTimeTick()
end
