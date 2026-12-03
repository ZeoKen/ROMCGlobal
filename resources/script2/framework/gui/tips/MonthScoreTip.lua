-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/Tips/MonthScoreTip.txt

autoImport("BaseTip")
MonthScoreTip = class("MonthScoreTip", BaseView)
autoImport("AdvTipRewardCell")
autoImport("TipLabelCell")
autoImport("UIModelShowConfig")
autoImport("AdvTipRewardCell")
autoImport("AdventureAppendCell")
autoImport("AdventureBaseAttrCell")
autoImport("AdventureDropCell")
autoImport("ItemData")

function MonthScoreTip:ctor(parent)
    self.resID = ResourcePathHelper.UITip("MonthScoreTip")
    self.gameObject = Game.AssetManager_UI:CreateAsset(self.resID, parent)
    self.gameObject.transform.localPosition = LuaGeometry.GetTempVector3()
    self:Init()
end

function MonthScoreTip:adjustPanelDepth(startDepth)
    local upPanel = Game.GameObjectUtil:FindCompInParents(self.gameObject, UIPanel)
    local panels = self:FindComponents(UIPanel)
    local minDepth = nil
    for i = 1, #panels do
        if minDepth == nil then
            minDepth = panels[i].depth
        else
            minDepth = math.min(panels[i].depth, minDepth)
        end
    end
    if not startDepth then
        startDepth = 1
    end
    for i = 1, #panels do
        panels[i].depth = panels[i].depth + startDepth + upPanel.depth - minDepth
    end
end

function MonthScoreTip:Init()
    self.monstername = self:FindComponent("MonsterName", UILabel)
    self.scrollView = self:FindComponent("ScrollView", UIScrollView)
    self.unlockBord = self:FindGO("UnLockBord")
    self.locksymbol = self:FindGO("Lock")
    self.table = self:FindComponent("AttriTable", UITable)
    self.attriCtl = UIGridListCtrl.new(self.table, AdventureTipLabelCell, "AdventureTipLabelCell")
    self.adventureValue = self:FindComponent("adventureValue", UILabel)
    local ModelTextureObj = self:FindGO("ModelTexture")
    self.ModelTexture = self:FindComponent("ModelTexture", UITexture)
    self:AddClickEvent(ModelTextureObj,
        function(obj)
            if self.data.monthCardInfo then
                local viewData = {
                    viewname = "MonthCardDetailPanel",
                    monthCardData = self.data.monthCardInfo
                }
                GameFacade.Instance:sendNotification(UIEvent.ShowUI, viewData)
            end
        end)
    local appTb = self:FindComponent("AppendTable", UITable)
    self.appCtl = UIGridListCtrl.new(appTb, AdventureAppendCell, "AdventureAppendCell")
    self:initLockBord()
    self.epLabel = self:FindComponent("epLabel", UILabel)
    self.epModelTexture = self:FindComponent("EpModelTexture", UITexture)
    self.epCt = self:FindGO("epCt")
    self.lockCt = self:FindGO("lockCt")
    self:AddClickEvent(self.epModelTexture.gameObject,
        function(obj)
            local viewData = { viewname = "EpCardDetailPanel", monthCardData = self.data }
            GameFacade.Instance:sendNotification(UIEvent.ShowUI, viewData)
        end)
    self:AddListenEvt(LotteryEvent.MagicPictureComplete, self.HandlePicture)
    self.dropContainer = self:FindGO("DropContainer")
    self.getWayBtn = self:FindGO("GetWayBtn")
    self:Hide(self.getWayBtn)
    self:AddClickEvent(self.getWayBtn,
        function(go)
            local sId = self.data and self.data.staticData.id
            if sId then
                self:ShowGainWayTip(sId)
            end
        end)
end

function MonthScoreTip:UpdateGetWayBtn()
    local forceState = nil
    if forceState == nil then
        local sId = self.data and self.data.staticData.id
        forceState = false
        if sId then
            local getWayData = GainWayTipProxy.Instance:GetDataByStaticID(sId)
            if getWayData and 0 < #getWayData.datas then
                forceState = true
            end
        end
    end
    if not self:ObjIsNil(self.getWayBtn) then
        self.getWayBtn:SetActive(forceState)
    end
end

function MonthScoreTip:CloseGainWayTip()
    if self.gainwayCtl and not self:ObjIsNil(self.gainwayCtl.gameObject) then
        self.gainwayCtl:OnExit()
        self.gainwayCtl = nil
    end
end

function MonthScoreTip:ShowGainWayTip(itemId)
    if not self.gainwayCtl or self:ObjIsNil(self.gainwayCtl.gameObject) then
        self.gainwayCtl = GainWayTip.new(self.dropContainer)
        self.gainwayCtl:SetData(itemId)
    else
        self.gainwayCtl:OnExit()
        self.gainwayCtl = nil
    end
end

function MonthScoreTip:adjustLockRewardPos()
    local UnlockReward = self:FindGO("UnlockReward")
    local bound = NGUIMath.CalculateRelativeWidgetBounds(self.table.transform)
    local pos = self.table.transform.localPosition
    local y = pos.y - bound.size.y - 20
    UnlockReward.transform.localPosition = LuaGeometry.GetTempVector3(pos.x, y, pos.z)
end

function MonthScoreTip:initLockBord()
    self.lockTipLabel = self:FindComponent("LockTipLabel", UILabel)
    local LockReward = self:FindComponent("LockReward", UILabel)
    LockReward.fontSize = 20
    LockReward.text = ZhString.MonsterTip_LockReward
    self.fixedAttrLabel = self:FindComponent("fixedAttrLabel", UILabel)
    local fixLabelCt = self:FindComponent("fixLabelCt", UILabel)
    fixLabelCt.text = ZhString.MonsterTip_FixAttrCt
    self.FixAttrCt = self:FindGO("FixAttrCt")
    self:Hide(self.FixAttrCt)
    local grid = self:FindComponent("LockInfoGrid", UIGrid)
    self.advRewardCtl = UIGridListCtrl.new(grid, AdvTipRewardCell, "AdvTipRewardCell")
end

function MonthScoreTip:SetData(monsterData)
    self.data = monsterData
    self:SetLockState()
    self:UpdateAttriText()
    self:UpdateAppendData()
    self:adjustPanelDepth(4)
    self:adjustLockRewardPos()
    self:adjustLockView()
    self:UpdateGetWayBtn()
end

function MonthScoreTip:adjustLockView()
    local sbg = self:FindComponent("SpriteBg", UISprite)
    sbg.width = 450
    sbg.height = 300
    local pos = sbg.gameObject.transform.localPosition
    sbg.gameObject.transform.localPosition = LuaGeometry.GetTempVector3(pos.x, 151.85, pos.y)
end

function MonthScoreTip:SetLockState()
    self.isUnlock = false
    if not self.data then
        self.lockCt.gameObject:SetActive(not self.isUnlock)
        return
    end
    if self.data.monthCardInfo then
        self:Show(self.ModelTexture)
        self:Hide(self.epCt)
        if not self.data.monthCardInfo or StringUtil.IsEmpty(self.data.monthCardInfo.Picture) then
            if self.data.monthCardURl then
                local bytes = LotteryProxy.Instance:DownloadMagicPicFromUrl(self.data.monthCardURl)
                if bytes then
                    self:UpdatePicture(bytes)
                else
                    self.ModelTexture.mainTexture = nil
                end
            end
        else
            PictureManager.Instance:SetMonthCardUI(self.data.monthCardInfo.Picture,
                self.ModelTexture)
            self.monthCardPictureName = self.data.monthCardInfo.Picture
        end
    elseif not GameConfig.EpCardTexture or not GameConfig.EpCardTexture[self.data.staticId] then
        PictureManager.Instance:SetMonthCardUI("", self.ModelTexture)
        self.monthCardPictureName = ""
    else
        self:Show(self.epCt)
        self.epLabel.text = self.data:GetName()
        self:Hide(self.ModelTexture)
        PictureManager.Instance:SetEPCardUI(GameConfig.EpCardTexture[self.data.staticId],
            self.epModelTexture)
        self.epCardPictureName = GameConfig.EpCardTexture[self.data.staticId]
    end
    self.isUnlock = self.data.status ~= SceneManual_pb.EMANUALSTATUS_DISPLAY
    if self.data.AdventureValue and 0 < self.data.AdventureValue and not self.isUnlock then
        self.adventureValue.text = tostring(self.data.AdventureValue)
    end
    do
        local unlockCondition = AdventureDataProxy.getUnlockCondition(self.data)
        self.lockTipLabel.text = unlockCondition
        self:UpdateAdvReward()
        self.lockCt.gameObject:SetActive(not self.isUnlock)
    end
end

function MonthScoreTip:UpdatePicture(bytes)
    local texture = Texture2D(0, 0, TextureFormat.RGB24, false)
    local ret = ImageConversion.LoadImage(texture, bytes)
    if ret then
        self.ModelTexture.mainTexture = texture
    end
end

function MonthScoreTip:HandlePicture(note)
    local data = note.body
    if data and self.data and self.data.monthCardUrl == data.picUrl then
        self:UpdatePicture(data.bytes)
    end
end

function MonthScoreTip:UpdateAdvReward()
    local AdventureReward = self.data.staticData.AdventureReward
    local advRDatas = {}
    if self.data.staticData.AdventureValue and 0 < self.data.staticData.AdventureValue then
        local temp = {}
        temp.type = "AdventureValue"
        temp.value = self.data.staticData.AdventureValue
        temp.showName = true
        table.insert(advRDatas, temp)
    end
    if type(AdventureReward) == "table" then
        if AdventureReward.AdvPoints then
            local temp = {}
            temp.type = "AdvPoints"
            temp.value = AdventureReward.AdvPoints
            table.insert(advRDatas, temp)
        end
        if type(AdventureReward.buffid) == "table" then
            if 0 < #AdventureReward.buffid then
                self:Show(self.FixAttrCt)
            end
            local str = ""
            for i = 1, #AdventureReward.buffid do
                local value = AdventureReward.buffid[i]
                str = str .. (ItemUtil.getBufferDescByIdNotConfigDes(value) or "")
            end
            self.fixedAttrLabel.text = str
        end
        if AdventureReward.item then
            for i = 1, #AdventureReward.item do
                local temp = {}
                temp.type = "item"
                temp.value = AdventureReward.item[i]
                table.insert(advRDatas, temp)
            end
        end
    else
        self:Hide(self.FixAttrCt)
    end
    local rewards = AdventureDataProxy.Instance:getAppendRewardByTargetId(self.data.staticId,
        "selfie")
    if rewards and 0 < #rewards then
        local temp = {}
        temp.type = "item"
        local items = ItemUtil.GetRewardItemIdsByTeamId(rewards[1])
        local value = {}
        value[1] = items[1].id
        value[2] = items[1].num
        temp.value = value
        table.insert(advRDatas, temp)
    end
    local UnlockReward = self:FindGO("UnlockReward")
    self:Show(UnlockReward)
    self.advRewardCtl:ResetDatas(advRDatas)
end

function MonthScoreTip:UpdateAttriText()
    local contextData = {}
    local data = self.data
    local sdata = self.data.staticData
    if not data or not sdata then
        self.attriCtl:ResetDatas(contextData)
        return
    end
    do
        local desc = {}
        desc.label = GameConfig.ItemQualityDesc[sdata.Quality]
        desc.hideline = true
        desc.tiplabel = ZhString.MonthTip_QualityRate
        table.insert(contextData, desc)
        local desc2 = {}
        local descStr = sdata.Desc
        if StringUtil.AdaptItemIdClickUrl(descStr) then
            descStr = StringUtil.AdaptItemIdClickUrl(descStr)
        end
        desc2.label = descStr
        desc2.hideline = true

        function desc2.clickurlcallback(url)
            if string.sub(url, 1, 6) == "itemid" then
                local itemId = tonumber(string.sub(url, 8))
                self:OnItemUrlClicked(itemId)
                return
            else
                return
            end
        end

        table.insert(contextData, desc2)
        self.attriCtl:ResetDatas(contextData)
    end
end

function MonthScoreTip:OnItemUrlClicked(id)
    if not self.itemClickUrlTipData then
        self.itemClickUrlTipData = {}
    end
    if self.itemClickUrlTipData.itemdata then
        self.itemClickUrlTipData.itemdata:ResetData("MonthScoreItemTip", id)
    else
        self.itemClickUrlTipData.itemdata = ItemData.new("MonthScoreItemTip", id)
    end
    if not self.clickItemUrlTipOffset then
        self.clickItemUrlTipOffset = { 420, -220 }
    end
    self:ShowItemTip(self.itemClickUrlTipData, self.epModelTexture, NGUIUtil.AnchorSide.Right,
        self.clickItemUrlTipOffset)
end

function MonthScoreTip:UpdateAppendData()
    if not self.isUnlock then
        return
    end
    do
        local trans = self.attriCtl.layoutCtrl.transform
        local bound = NGUIMath.CalculateRelativeWidgetBounds(trans, true)
        local pos = trans.localPosition
        pos = Vector3(pos.x, pos.y - bound.size.y, pos.z - 20)
        trans = self.appCtl.layoutCtrl.transform
        trans.localPosition = pos
        local appends = self.data:getNoRewardAppend()
        if 0 < #appends then
            self.appCtl:ResetDatas(appends)
        end
    end
end

function MonthScoreTip:OnEnable()

end

function MonthScoreTip:OnExit()
    self.attriCtl:ResetDatas()
    self.appCtl:ResetDatas()
    self.advRewardCtl:ResetDatas()
    Game.GOLuaPoolManager:AddToUIPool(self.resID, self.gameObject)
    if self.monthCardPictureName then
        PictureManager.Instance:UnLoadMonthCard(self.monthCardPictureName, self.ModelTexture)
    end
    if self.epCardPictureName then
        PictureManager.Instance:UnLoadEPCard(self.epCardPictureName, self.epModelTexture)
    end
    self:CloseGainWayTip()
    MonthScoreTip.super.OnExit(self)
end
