-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/Tips/PetScoreTip.txt

autoImport("BaseTip")
PetScoreTip = class("PetScoreTip", BaseView)
autoImport("TipLabelCell")
autoImport("ProfessionSkillCell")
local PET_SKILL_COL_COUNT = 5
local PET_SKILL_DIVIDER_DEFAULT_Y = 9
local PET_SKILL_ROW_HEIGHT = 92

function PetScoreTip:ctor(parent)
    self.resID = ResourcePathHelper.UITip("PetScoreTip")
    self.gameObject = Game.AssetManager_UI:CreateAsset(self.resID, parent)
    self.gameObject.transform.localPosition = LuaGeometry.GetTempVector3()
    self:Init()
end

function PetScoreTip:adjustPanelDepth(startDepth)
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

function PetScoreTip:Init()
    self.monstername = self:FindComponent("MonsterName", UILabel)
    self.scrollView = self:FindComponent("ScrollView", UIScrollView)
    self.modeltexture = self:FindComponent("ModelTexture", UITexture)
    self.adventureValue = self:FindComponent("adventureValue", UILabel)
    self.table = self:FindComponent("AttriTable", UITable)
    self.attriCtl = UIGridListCtrl.new(self.table, AdventureTipLabelCell, "AdventureTipLabelCell")
    local modelBg = self:FindGO("ModelBg")
    self:AddDragEvent(modelBg,
        function(go, delta)
            if self.model then
                self.model:RotateDelta(-delta.x)
            end
        end)
    local bottomGO = self:FindGO("Bottom")
    self.bottomGrid = bottomGO:GetComponent(UIGrid)
    self.chatacterBtn = self:FindGO("ChatacterBtn", bottomGO)
    local btnText = self:FindComponent("Label", UILabel, self.chatacterBtn)
    btnText.text = ZhString.ItemTip_BuyGetItem
    self:AddClickEvent(self.chatacterBtn,
        function(go)
            if self.data and self.data.staticData then
                self:OnCatchItemGetWayClicked()
            end
        end)
    self:Hide(self.chatacterBtn)
    self:initLockBord()
    self.gotoCatchBtn = self:FindGO("GotoBtn")
    self.gotoLabel = self:FindComponent("Label", UILabel, self.gotoCatchBtn)
    self.gotoLabel.text = ZhString.ItemTip_GotoCatchPet
    self:AddClickEvent(self.gotoCatchBtn,
        function()
            self:GotoCatchPet()
        end)
    self:Hide(self.gotoCatchBtn)
    self.getWayBtn = self:FindGO("GetWayBtn")
    self.getWayLabel = self:FindComponent("Label", UILabel, self.getWayBtn)
    self:AddClickEvent(self.getWayBtn,
        function()
            self:OnEggGetWayClicked()
        end)
    self:Hide(self.getWayBtn)
    local skillGrid = self:FindComponent("PetSkillTable", UITable)
    self.gridList = UIGridListCtrl.new(skillGrid, ProfessionSkillCell, "ProfessionSkillCell")
    self.gridList:AddEventListener(MouseEvent.MouseClick, self.clickHandler, self)
    self.petSkillDivider = self:FindGO("Sprite", self.scrollView.gameObject)
    self.MonstPro = self:FindComponent("MonstPro", UISprite)
    self.MonstRace = self:FindComponent("MonstRace", UISprite)
end

function PetScoreTip:GotoCatchPet()
    local sData = self.data.staticData
    if not sData then
        return
    end
    local catchData = PetProxy.Instance:GetCaptureDataByPetID(sData.id)
    local npcId = catchData and catchData.id
    if not npcId then
        return
    end
    local oriMonster = Table_MonsterOrigin[npcId]
    if not oriMonster then
        return
    end
    local toMapId, toPos = nil
    local searchedMaps = {}
    for _, v in ipairs(oriMonster) do
        local mapId = v.mapID
        if not searchedMaps[mapId] then
            if MapTeleportUtil.CanTargetTransferTo(mapId) then
                toMapId = mapId
                toPos = v.pos
                break
            end
            searchedMaps[mapId] = 1
        end
    end
    if toMapId then
        FuncShortCutFunc.Me():MoveToPos({ Event = { mapid = toMapId, pos = toPos } })
        GameFacade.Instance:sendNotification(AdventurePanel.ClosePanel)
        return
    end
    MsgManager.ShowMsgByID(98)
end

function PetScoreTip:initLockBord()
    local obj = self:FindGO("LockBord")
    self.lockBord = self:FindGO("LockBordHolder")
    if not obj then
        obj = Game.AssetManager_UI:CreateAsset(ResourcePathHelper.UIView("LockBord"), self.lockBord)
        obj.name = "LockBord"
    end
    obj.transform.localPosition = LuaGeometry.GetTempVector3()
    obj.transform.localScale = LuaGeometry.GetTempVector3(1, 1, 1)
    self.sprLock = self:FindComponent("Sprite (1)", UISprite, obj)
    self.lockTipLabel = self:FindComponent("LockTipLabel", UILabel)

    function self.lockTipLabel.onChange()
        if self.sprLock then
            self.sprLock:ResetAndUpdateAnchors()
        end
    end

    local LockTitle = self:FindComponent("LockTitle", UILabel)
    LockTitle.text = ZhString.MonsterTip_LockTitle
    self.modelBottombg = self:FindGO("modelBottombg")
    self.getPathBtn = self:FindGO("getPathBtn")
    self.BottomCt = self:FindGO("BottomCt")
    self:Show(self.getPathBtn)
    self.dropContainer = self:FindGO("DropContainer")
    self:AddClickEvent(self.getPathBtn,
        function(go)
            self:OnEggGetWayClicked()
        end)
end

function PetScoreTip:ShouldShowGetWayBtn()
    local petId = self.data and self.data.staticData and self.data.staticData.id
    if not petId then
        return false
    end
    local egg = Table_Pet[petId]
    local eggId = egg and egg.EggID
    if not eggId then
        return false
    end
    local getWayData = GainWayTipProxy.Instance:GetDataByStaticID(eggId)
    return not (not getWayData or not (0 < #getWayData.datas))
end

function PetScoreTip:ShouldShowCatchItemBtn()
    local petId = self.data and self.data.staticData and self.data.staticData.id
    if not petId then
        return false
    end
    local catchItemData = PetProxy.Instance:GetCaptureDataByPetID(petId)
    local itemId = catchItemData and catchItemData.GiftItemID
    return itemId and true or false
end

function PetScoreTip:OnCatchItemGetWayClicked()
    local petId = self.data and self.data.staticData and self.data.staticData.id
    if not petId then
        return
    end
    do
        local catchItemData = PetProxy.Instance:GetCaptureDataByPetID(petId)
        local itemId = catchItemData and catchItemData.GiftItemID
        if itemId then
            self:ShowGainWayTip(itemId)
        end
    end
end

function PetScoreTip:OnEggGetWayClicked()
    if not self.data or not self.data.staticData then
        return
    end
    do
        local egg = Table_Pet[self.data.staticData.id]
        local eggId = 0
        if egg then
            eggId = egg.EggID
        end
        self:ShowGainWayTip(eggId)
    end
end

function PetScoreTip:CloseGainWayTip()
    if self.gainwayCtl and not self:ObjIsNil(self.gainwayCtl.gameObject) then
        self.gainwayCtl:OnExit()
        self.gainwayCtl = nil
    end
end

function PetScoreTip:ShowGainWayTip(itemId)
    if not self.gainwayCtl or self:ObjIsNil(self.gainwayCtl.gameObject) then
        self.gainwayCtl = GainWayTip.new(self.dropContainer)
        self.gainwayCtl:SetData(itemId)
    else
        self.gainwayCtl:OnExit()
        self.gainwayCtl = nil
    end
end

function PetScoreTip:clickHandler(target)
    local skillId = target.data
    local skillItem = SkillItemData.new(skillId)
    local tip = TipManager.Instance:ShowPetSkillTip(skillItem)
    if tip then
        tip.gameObject.transform.localPosition = LuaGeometry.GetTempVector3(175, 0)
    end
end

function PetScoreTip:SetData(monsterData)
    self.data = monsterData
    self:initData()
    self:SetLockState()
    self:adjustPanelDepth(4)
    self:UpdatePetSkill()
    self:Show3DModel()
    self:UpdateAttriContext()
    self.bottomGrid:Reposition()
end

function PetScoreTip:initData()
    local sdata = self.data.staticData
    if sdata then
        if sdata.Nature then
            local result = IconManager:SetUIIcon(sdata.Nature, self.MonstPro)
            if result then
                self:Show(self.MonstPro.gameObject)
            else
                self:Hide(self.MonstPro.gameObject)
            end
        else
            self:Hide(self.MonstPro.gameObject)
        end
        self:Hide(self.MonstRace.gameObject)
    end
    if self:ShouldShowCatchItemBtn() then
        self:Show(self.chatacterBtn)
        self:Hide(self.gotoCatchBtn)
        self:Hide(self.getWayBtn)
    else
        self:Hide(self.chatacterBtn)
        self:Hide(self.gotoCatchBtn)
        self:Hide(self.getWayBtn)
    end
end

function PetScoreTip:SetLockState()
    self.isUnlock = false
    if self.data then
        self.isUnlock = self.data.status ~= SceneManual_pb.EMANUALSTATUS_DISPLAY
        self.lockTipLabel.text = self.data.staticData.NameZh
        if self.sprLock then
            self.sprLock:ResetAndUpdateAnchors()
        end
        local sdata = self.data and self.data.staticData
        if sdata then
            self.monstername.text = sdata.NameZh
        end
    end
    if self.isUnlock then
        self:Show(self.modelBottombg)
        self:Hide(self.BottomCt)
    else
        self:Show(self.BottomCt)
        self:Hide(self.modelBottombg)
    end
end

function PetScoreTip:Show3DModel()
    local data = self.data
    local monsterData = data and data.staticData
    if monsterData then
        UIModelUtil.Instance:ResetTexture(self.modeltexture)
        UIModelUtil.Instance:SetMonsterModelTexture(self.modeltexture, monsterData.id, nil, nil,
            function(obj)
                self.model = obj
                local showPos = monsterData.LoadShowPose
                if showPos and #showPos == 3 then
                    self.model:SetPosition(LuaGeometry.GetTempVector3(showPos[1], showPos[2],
                        showPos[3]))
                end
                self.model:SetEulerAngleY(monsterData.LoadShowRotate or 0)
                local size = monsterData.LoadShowSize or 1
                self.model:SetScale(size)
            end)
    end
    return false
end

local function GetPetScoreTipSkillId(skillTb)
    if not skillTb or not skillTb[1] then
        return nil
    else
        return skillTb[1]
    end
end

function PetScoreTip:UpdatePetSkillDivider(skillCount)
    if not self.petSkillDivider then
        return
    end
    local rowCount = math.max(math.ceil((skillCount or 0) / PET_SKILL_COL_COUNT), 1)
    local y = PET_SKILL_DIVIDER_DEFAULT_Y - (rowCount - 1) * PET_SKILL_ROW_HEIGHT
    self.petSkillDivider.transform.localPosition = LuaGeometry.GetTempVector3(0, y, 0)
end

function PetScoreTip:UpdatePetSkill()
    local contextData = {}
    local data = self.data
    local sdata = self.data.staticData
    if not data or not sdata then
        self.gridList:ResetDatas(contextData)
        self:UpdatePetSkillDivider(#contextData)
        return
    end
    do
        local sdata2 = self.data.staticData
        local petData = Table_Pet[sdata2.id]
        if not petData then
            self.gridList:ResetDatas(contextData)
            self:UpdatePetSkillDivider(#contextData)
            return
        end
        local sortedIndex = {
            "Skill_1", "ContractSkill", "Skill_3", "Skill_4", "Skill_2", "Skill_5"
        }
        for i = 1, #sortedIndex do
            local skillKey = sortedIndex[i]
            local skillTb = petData[skillKey]
            local skillId = GetPetScoreTipSkillId(skillTb)
            if skillId then
                local data2 = {}
                data2[1] = nil
                data2[2] = skillId
                contextData[#contextData + 1] = data2
            end
        end
        self.gridList:ResetDatas(contextData)
        self:UpdatePetSkillDivider(#contextData)
    end
end

function PetScoreTip:UpdateAttriContext()
    self.attriCtl:ResetDatas()
    local transform = self.gridList.layoutCtrl.transform
    local bound = NGUIMath.CalculateRelativeWidgetBounds(transform, false)
    local pos = transform.localPosition
    local y = pos.y - bound.size.y - 50
    if bound.size.y == 0 then
        y = pos.y - bound.size.y
    end
    self.attriCtl.layoutCtrl.transform.localPosition = LuaGeometry.GetTempVector3(0, y)
    local contextDatas = {}
    local detailProp = self:GetItemDetail()
    if detailProp then
        table.insert(contextDatas, detailProp)
    end
    self.attriCtl:ResetDatas(contextDatas)
end

function PetScoreTip:GetItemUnlock()
    local data = self.data
    local sdata = self.data.staticData
    if not data or not sdata then
        return
    end
    local transform = self.gridList.layoutCtrl.transform
    local bound = NGUIMath.CalculateRelativeWidgetBounds(transform, false)
    local pos = transform.localPosition
    local y = pos.y - bound.size.y - 50
    if bound.size.y == 0 then
        y = pos.y - bound.size.y
    end
    self.attriCtl.layoutCtrl.transform.localPosition = LuaGeometry.GetTempVector3(0, y)
    if not sdata.AdventureValue or not (0 < sdata.AdventureValue) then
        return
    end
    local temp = {}
    if self.isUnlock then
        temp.label = string.format("%s%s{uiicon=Adventure_icon_05} %sx%s",
            AdventureDataProxy.getUnlockCondition(self.data, true), ZhString.FunctionDialogEvent_And,
            ZhString.AdventureRewardPanel_AdventureExp, self.data.staticData.AdventureValue)
        temp.tiplabel = ZhString.MonsterTip_LockReward
    else
        temp.label = string.format("[c][808080ff]%s%s{uiicon=Adventure_icon_05} %sx%s[-][/c]",
            AdventureDataProxy.getUnlockCondition(self.data, true), ZhString.FunctionDialogEvent_And,
            ZhString.AdventureRewardPanel_AdventureExp, self.data.staticData.AdventureValue)
        temp.tiplabel = "[c][808080ff]" .. ZhString.MonsterTip_LockReward .. "[-][/c]"
    end
    temp.hideline = true
    return temp
end

function PetScoreTip:GetItemDetail()
    local temp = {}
    temp.label = {}
    temp.hideline = true
    temp.tiplabel = ZhString.MonsterTip_LockProperyReward
    temp.labelType = AdventureDataProxy.LabelType.Status
    local sdata = self.data.staticData
    if sdata.AdventureValue and 0 < sdata.AdventureValue then
        local value = {
            text = string.format("%s%s{uiicon=Adventure_icon_05} %sx%s",
                AdventureDataProxy.getUnlockCondition(self.data, true),
                ZhString.FunctionDialogEvent_And, ZhString.AdventureRewardPanel_AdventureExp,
                self.data.staticData.AdventureValue)
        }
        value.unlock = self.isUnlock or false
        table.insert(temp.label, value)
    end
    local sData = Table_Monster[self.data.staticId]
    local unlockCondition = AdventureDataProxy.getUnlockCondition(self.data, true)
    local intoPackageRewardStr = AdventureDataProxy.Instance:getUnlockRewardStr(sData)
    local propertyUnlock = string.format(ZhString.ItemTip_CombineRewardTip, self.data:GetName())
    if not intoPackageRewardStr or intoPackageRewardStr == "" then
        return temp
    end
    propertyUnlock = propertyUnlock .. ZhString.FunctionDialogEvent_And .. intoPackageRewardStr
    local value = { text = propertyUnlock }
    value.unlock = self.isUnlock or false
    table.insert(temp.label, value)
    return temp
end

function PetScoreTip:OnExit()
    self.attriCtl:ResetDatas()
    self.gridList:ResetDatas()
    self:CloseGainWayTip()
    UIModelUtil.Instance:ResetTexture(self.modeltexture)
    Game.GOLuaPoolManager:AddToUIPool(self.resID, self.gameObject)
    PetScoreTip.super.OnExit(self)
end
