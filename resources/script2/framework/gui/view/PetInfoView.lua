-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/PetInfoView.txt

PetInfoView = class("PetInfoView", BaseView)
PetInfoView.ViewType = UIViewType.NormalLayer
PetInfoView.PfbPath = "View/PetDressingBord"
autoImport("PetResetSkillItemCell")
autoImport("PetInfoLabelCell")
autoImport("PetDressingBord")
local PETEQUIPICON = "pet_equip_3"
local MulitiGiftIcon = "pet_icon_present"
local changeName_config = {
    spriteName = { "com_btn_13s", "com_btn_14" },
    effectColor = {
        Color(0.4235294117647059, 0.4235294117647059, 0.4235294117647059, 1),
        Color(0.18823529411764706, 0.2549019607843137, 0.5764705882352941, 1)
    }
}
PetInfoView.EventTip = {
    adventure = ZhString.PetInfoView_Unlock_Adventure,
    body = ZhString.PetInfoView_Unlock_Fashion,
    equip = ZhString.PetInfoView_Unlock_Equip
}
local DefaultContractResetSkillSlots = {
    [12394] = { 1, 3, 4 },
    [12395] = { 1 },
    [12396] = { 3 },
    [12397] = { 4 },
    [12369] = { 2, 5 }
}

local function GetMyFightingPetEggGuid(petid)
    local petBagData = BagProxy.Instance and BagProxy.Instance.petBagData
    local items = petBagData and petBagData.wholeTab and petBagData.wholeTab:GetItems()
    if not items then
        return
    end
    for i = 1, #items do
        local egg = items[i].petEggInfo
        if egg and egg.petid == petid and egg:IsFightingByMyself() then
            return items[i].id
        end
    end
end

function PetInfoView:Init()
    self:InitView()
    self:MapEvent()
end

function PetInfoView:InitView()
    local headGO = self:FindGO("PlayerHeadCell")
    self.headIconCell = PlayerFaceCell.new(headGO)
    self.headData = HeadImageData.new()
    self.namelab = self:FindComponent("Name", UILabel)
    self.mood_symbol = self:FindComponent("Symbol", UISprite, self:FindGO("Mood"))
    self.friendly_valuelab = self:FindComponent("Value", UILabel, self:FindGO("Friendly"))
    self.level_valuelab = self:FindComponent("Value", UILabel, self:FindGO("Level"))
    self.friendly_slider = self:FindComponent("Friend_ExpSlider", UISlider)
    self.level_slider = self:FindComponent("Level_ExpSlider", UISlider)
    self.skillTipStick = self:FindComponent("SkillTipStick", UIWidget)
    self.feedPetStick = self:FindComponent("FeedPetStick", UIWidget)
    local table = self:FindComponent("AttriTable", UITable)
    self.attriCtl = UIGridListCtrl.new(table, PetInfoLabelCell, "PetInfoLabelCell")
    self.attriCtl:AddEventListener(MouseEvent.MouseClick, self.ClickSkill, self)
    self.touchButton = self:FindGO("TouchButton")
    self:AddClickEvent(self.touchButton,
        function(go)
            self:DoTouch()
        end)
    self.giftButton = self:FindGO("GiftButton")
    self:AddClickEvent(self.giftButton,
        function(go)
            self:DoGift()
        end)
    self.giftSprite = self.giftButton:GetComponent(UISprite)
    self.gift_num = self:FindComponent("Num", UILabel, self.giftButton)
    self.playButton = self:FindGO("PlayButton")
    self.playButton_Symbol = self.playButton:GetComponent(UISprite)
    self.playButton_Collider = self.playButton:GetComponent(BoxCollider)
    self.playButton_Lock = self:FindGO("LockTip", self.playButton)
    self:AddClickEvent(self.playButton,
        function(go)
            self:DoPlay()
        end)
    self.restButton = self:FindGO("RestButton")
    local restBtnLabel = self:FindGO("Label", self.restButton):GetComponent(UILabel)
    restBtnLabel.text = ZhString.PetMakeNamePopUp_PutInBag
    self:AddClickEvent(self.restButton,
        function(go)
            self:DoRest()
        end)
    self.resetSkillButton = self:FindGO("RestSkillButton")
    self:AddClickEvent(self.resetSkillButton,
        function(go)
            self:DoResetSkill()
        end)
    self.changeNameButton = self:FindComponent("ChangeNameButton", UISprite, headGO)
    self.changeNameButtonLab = self:FindComponent("Label", UILabel, self.changeNameButton.gameObject)
    if FunctionPerformanceSetting.CheckInputForbidden() then
        self:Hide(self.changeNameButton)
    end
    self:AddClickEvent(self.changeNameButton.gameObject,
        function(go)
            if FunctionUnLockFunc.Me():ForbidInput(ProtoCommon_pb.EFUNCPARAM_RENAME_PET) then
                return
            end
            if not self.petInfoData
                or not FunctionPet.Me():IsChangeNameForbidden(self.petInfoData.petid) then
                self:DoChangeName()
                return
            end
            local msgid = GameConfig.Pet.forbiddenChangeNameSysMsgId
            if msgid then
                MsgManager.ShowMsgByID(msgid)
            end
        end)
    self.petEquip1 = self:FindGO("PetEquipItem1")
    self.petEquip1Cell = ItemCell.new(self.petEquip1)
    self.petEquip1_add = self:FindGO("Add", self.petEquip1)
    self.petEquip1_add_Symbol = self.petEquip1_add:GetComponent(UISprite)
    IconManager:SetUIIcon(PETEQUIPICON, self.petEquip1_add_Symbol)
    self.petEquip1_bg = self.petEquip1:GetComponent(UIWidget)
    self:AddClickEvent(self.petEquip1,
        function(go)
            self:DoAddPetEquipItem1()
        end)
    self.petBody = self:FindGO("PetBody")
    self.petBody_lock = self:FindGO("Lock", self.petBody)
    self.petBody_locktip = self:FindComponent("LockTip", UILabel, self.petBody_lock)
    self.petBody_Collider = self.petBody:GetComponent(BoxCollider)
    self.petBody_bg = self:FindComponent("Background", UISprite, self.petBody)
    self.petBody_Icon = self:FindComponent("Icon_Sprite", UISprite, self.petBody)
    self:AddClickEvent(self.petBody,
        function(go)
            self:DoAddPetBody()
        end)
    self.skillResetBord = self:FindGO("SkillResetBord")
    local resetSkillGrid = self:FindComponent("ResetSkillGrid", UIGrid)
    self.skillResetCtl = UIGridListCtrl.new(resetSkillGrid, PetResetSkillItemCell,
        "PetResetSkillItemCell")
    self.skillResetCtl:AddEventListener(MouseEvent.MouseClick, self.ClickResetSkillItem, self)
    self.closeComp = self.skillResetBord:GetComponent(CloseWhenClickOtherPlace)

    function self.closeComp.callBack(go)
        self.skillResetBord_Show = false
    end

    self.dressingBord = self:FindGO("PetDressing")
    self.previewObj = self:FindGO("Preview")
end

function PetInfoView:ClickSkill(skillCell)
    local skillData = skillCell.data
    local sid = skillData
    if type(skillData) == "table" and skillData.skillId then
        sid = skillData.skillId
    end
    if type(sid) ~= "number" then
        return
    end
    do
        local tipData = SkillItemData.new(sid)
        if type(skillData) == "table" then
            tipData.petSkillData = skillData
        end
        if TipsView.me and TipsView.me:IsCurrentTip(PetSkillTip) then
            TipsView.me:HideCurrent()
        end
        TipManager.Instance:ShowPetSkillTip(tipData, self.skillTipStick, NGUIUtil.AnchorSide.TopLeft,
            { -185, 0 })
    end
end

function PetInfoView:ClickResetSkillItem(cell)
    local data = cell.data
    if data == nil then
        return
    end
    do
        local itemName = data.staticData.NameZh
        if data.id == "Reset_Grey" then
            MsgManager.ShowMsgByIDTable(9012, { itemName })
        else
            local confirmId = 9011
            if self.petInfoData and self.petInfoData:HasContractSkill() then
                local map = GameConfig.Pet.contract_reset_skill_confirm_msg
                if map then
                    local item = map[data.staticData.id]
                    confirmId = item or 9011
                end
            end

            local function DoResetSkill()
                self.lastResetSkillItemId = data.staticData.id
                FunctionPet.Me():DoResetSkill(data.staticData.id)
            end

            local dont = LocalSaveProxy.Instance:GetDontShowAgain(confirmId)
            if dont == nil then
                MsgManager.DontAgainConfirmMsgByID(confirmId,
                    function()
                        DoResetSkill()
                    end,
                    nil, nil, itemName)
            else
                DoResetSkill()
            end
        end
        self.skillResetBord:SetActive(false)
    end
end

local tempParam = {}

function PetInfoView:DoTouch()
    tempParam.petid = self.petInfoData.petid
    FunctionPlayerTip.Pet_Touch(tempParam)
end

function PetInfoView:DoGift()
    if Table_PetCompose[self.petInfoData.petid] then
        local data = { petinfoData = self.petInfoData }
        TipManager.Instance:ShowFeedPetTip(data, self.feedPetStick, NGUIUtil.AnchorSide.Center,
            { 0, 0 })
        return
    end
    tempParam.petid = self.petInfoData.petid
    FunctionPlayerTip.Pet_GiveGift(tempParam)
end

function PetInfoView:DoPlay()
    if self.ishand then
        FunctionPlayerTip.Pet_CancelHug({ petid = self.petInfoData.petid })
    else
        FunctionPlayerTip.Pet_Hug({ petid = self.petInfoData.petid })
    end
end

function PetInfoView:DoRest()
    local eggGuid = GetMyFightingPetEggGuid(self.petInfoData.petid)
    ServiceScenePetProxy.Instance:CallEggRestorePetCmd(nil, eggGuid)
    self:CloseSelf()
end

function PetInfoView:DoChangeName()
    self:sendNotification(UIEvent.JumpPanel,
        {
            view = PanelConfig.PetMakeNamePopUp,
            viewdata = { etype = 2, petid = self.petInfoData.petid }
        })
end

function PetInfoView.SortResetSkillItems(a, b)
    local aGrey = a.id == "Reset_Grey"
    local bGrey = b.id == "Reset_Grey"
    if aGrey ~= bGrey then
        return not aGrey
    end
    local aStaticId = a.staticData and a.staticData.id or 0
    local bStaticId = b.staticData and b.staticData.id or 0
    if aStaticId == bStaticId then
        return tostring(a.id) < tostring(b.id)
    else
        return aStaticId < bStaticId
    end
end

function PetInfoView:DoResetSkill()
    if self.petInfoData:IsSkillPerfect() then
        MsgManager.ShowMsgByIDTable(9010)
        return
    end
    if self.resetSkillItems == nil then
        self.resetSkillItems = {}
    else
        TableUtility.ArrayClear(self.resetSkillItems)
    end
    local resetSkill_Config = nil
    if not self.petInfoData or not self.petInfoData:HasContractSkill() then
        resetSkill_Config = GameConfig.Pet.reset_skill
    else
        local contract_pet_reset_skills_item = GameConfig.Pet.contract_pet_reset_skills_item
        resetSkill_Config = contract_pet_reset_skills_item or {}
    end
    for j = 1, #resetSkill_Config do
        local itemid = resetSkill_Config[j]
        local item = BagProxy.Instance:GetItemByStaticID(itemid)
        if item == nil then
            local itemData = ItemData.new("Reset_Grey", itemid)
            itemData.num = 1
            table.insert(self.resetSkillItems, itemData)
        else
            local itemData = ItemData.new(item.id, itemid)
            itemData.num = 1
            table.insert(self.resetSkillItems, itemData)
        end
    end
    table.sort(self.resetSkillItems, PetInfoView.SortResetSkillItems)
    self.skillResetCtl:ResetDatas(self.resetSkillItems)
    self.skillResetBord:SetActive(true)
end

local function petEquipsSort(a, b)
    if a.id == "NoGet" or b.id == "NoGet" then
        return a.id ~= "NoGet"
    else
        return a.staticData.id < b.staticData.id
    end
end

function PetInfoView:DoAddPetEquipItem1()
    if nil == self.petDressingBord then
        self:LoadPreferb(self.PfbPath, self.dressingBord, true)
        self.petDressingBord = PetDressingBord.new(self.dressingBord, self.petInfoData)
    end
    self.petDressingBord:ShowBord()
end

function PetInfoView:GetPetEquips(createNoGet)
    local itemids = self.petInfoData:GetCanEquipItemIds()
    local equips = {}
    if not itemids then
        return equips
    end
    for i = 1, #itemids do
        local items = BagProxy.Instance:GetItemsByStaticID(itemids[i])
        if items then
            for j = 1, #items do
                table.insert(equips, items[j])
            end
        elseif createNoGet then
            local itemData = ItemData.new("NoGet", itemids[i])
            table.insert(equips, itemData)
        end
    end
    return equips
end

function PetInfoView.DoUnloadPetEquip(param)
    local item = param[1]
    local itemdata = param[2]
    ServiceScenePetProxy.Instance:CallEquipOperPetCmd(ScenePet_pb.EPETEQUIPOPER_OFF,
        item.petInfoData.petid, itemdata.id)
    TipManager.Instance:CloseTip()
end

function PetInfoView:DoAddPetBody()
    local petid = self.petInfoData.petid
    local nowbody = self.petInfoData.body
    if nowbody == self.petInfoData.petid then
        nowbody = 0
    end
    local nowfriendlv = self.petInfoData.friendlv
    local bodyDatas = {}
    local defaultBodyData = {}
    defaultBodyData[1] = petid
    defaultBodyData[2] = 0
    defaultBodyData[3] = nowbody
    defaultBodyData[4] = false
    table.insert(bodyDatas, defaultBodyData)
    local showBodyIds = {}
    local bodyEvents = self.petInfoData:GetUnLockBodyEvents()
    if bodyEvents then
        for k, v in pairs(bodyEvents) do
            local alreadyIn = false
            for i = 1, #bodyDatas do
                if bodyDatas[2] == v[2] then
                    alreadyIn = true
                    break
                end
            end
            if not alreadyIn then
                local bodyData = {}
                bodyData[1] = petid
                bodyData[2] = v[2]
                bodyData[3] = nowbody
                bodyData[4] = nowfriendlv < v[0]
                bodyData[5] = string.format(ZhString.PetInfoView_UnlockBody, v[0])
                table.insert(bodyDatas, bodyData)
            end
        end
    end
    local bodys = self.petInfoData:GetUnLockBodys()
    if bodys then
        for i = 1, #bodys do
            local alreadyIn = false
            for k, data in pairs(bodyDatas) do
                if data[2] == bodys[i] then
                    alreadyIn = true
                    break
                end
            end
            if not alreadyIn then
                local bodyData = {}
                bodyData[1] = petid
                bodyData[2] = bodys[i]
                bodyData[3] = nowbody
                bodyData[4] = false
                table.insert(bodyDatas, bodyData)
            end
        end
    end
    if #bodyDatas == 1 then
        local bodyData = {}
        bodyData[1] = 0
        table.insert(bodyDatas, bodyData)
    end
    local fashionChooseTip = TipManager.Instance:ShowPetFashionChooseTip(bodyDatas, self.petBody_bg,
        NGUIUtil.AnchorSide.TopLeft, { 215, 130 })
    fashionChooseTip:SetClickEvent(self.ChoosePetBody, self)
    fashionChooseTip:AddIgnoreBounds(self.petBody)
end

function PetInfoView:CheckEquipValid(data)
    if not data then
        return true, ZhString.PetInfoView_CanEquip
    end
    if self.petInfoData then
        local isvalid, unlocklv = self.petInfoData:CheckEquipIsUnlock(data.staticData.id)
        if not isvalid then
            return false, string.format(ZhString.PetInfoView_EquipUnlockTip, unlocklv)
        end
    end
    if data.id == "NoGet" then
        return false, ZhString.PetInfoView_NoGet
    end
    local myPro = MyselfProxy.Instance:GetMyProfession()
    if not data.equipInfo or not data.equipInfo:CanUseByProfess(myPro) then
        return true, ZhString.PetInfoView_CanEquip
    else
        return true, ZhString.PetInfoView_AttriNoEffect
    end
end

function PetInfoView:ChoosePetEquip(data)
    if data then
        ServiceScenePetProxy.Instance:CallEquipOperPetCmd(ScenePet_pb.EPETEQUIPOPER_ON,
            self.petInfoData.petid, data.id)
    end
    TipManager.Instance:CloseTip()
end

function PetInfoView:ChoosePetBody(data)
    local item = data[1]
    local bodyid = data[2]
    if item == 0 then
        return
    end
    if bodyid ~= self.petInfoData.body then
        ServiceScenePetProxy.Instance:CallEquipOperPetCmd(ScenePet_pb.EPETEQUIPOPER_BODY, item,
            tostring(bodyid))
        TipManager.Instance:CloseTip()
    end
end

local MoodSymbolMap = {
    [0] = "pet_icon_02",
    [1] = "pet_icon_01",
    [2] = "pet_icon_03",
    [3] = "pet_icon_04"
}

function PetInfoView:UpdatePetBriefInfo()
    if not self.petInfoData then
        return
    end
    self.headData:TransByPetInfoData(self.petInfoData)
    self.headIconCell:SetData(self.headData)
    self.namelab.text = self.petInfoData:GetName()
    self.friendly_valuelab.text = "Lv " .. self.petInfoData.friendlv
    self.level_valuelab.text = "Lv " .. self.petInfoData.lv
    self.friendly_slider.value = self.petInfoData:GetMyPetFriendPct()
    do
        local moodlevel = self.petInfoData:GetMoodLevel()
        self.mood_symbol.spriteName = MoodSymbolMap[moodlevel]
        local expslider_value = 0
        local nowlvConfig = Table_PetBaseLevel[self.petInfoData.lv + 1]
        if nowlvConfig then
            self.level_slider.value = self.petInfoData.exp / nowlvConfig.NeedExp_2
        else
            self.level_slider.value = 1
        end
        self:UpdateHandSymbol()
        self:UpdateAtrtri()
        self:UpdateChangeNameBtn()
    end
end

function PetInfoView:UpdateChangeNameBtn()
    if FunctionPerformanceSetting.CheckInputForbidden() then
        return
    end
    local forbidden = FunctionPet.Me():IsChangeNameForbidden(self.petInfoData.petid)
    local configIndex = forbidden and 1 or 2
    self.changeNameButton.spriteName = changeName_config.spriteName[configIndex]
    self.changeNameButtonLab.effectColor = changeName_config.effectColor[configIndex]
end

function PetInfoView:UpdateHandSymbol()
    local handFollowerId = Game.Myself:Client_GetHandInHandFollower()
    self.ishand = handFollowerId ~= 0 and handFollowerId == self.petInfoData.guid
    local scenePet = PetProxy.Instance:GetMySceneNpet(petid)
    self.behold = scenePet and scenePet.data:GetFeature_BeHold() or false
    if self.ishand then
        if self.behold then
            self.playButton_Symbol.spriteName = "pet_icon_putdown"
        else
            self.playButton_Symbol.spriteName = "pet_icon_hand2"
        end
    elseif self.behold then
        self.playButton_Symbol.spriteName = "pet_icon_hug"
    else
        self.playButton_Symbol.spriteName = "pet_icon_hand"
    end
    if self.petInfoData:CanHug() then
        self.playButton_Collider.enabled = true
        self.playButton_Lock:SetActive(false)
        self.playButton_Symbol.color = ColorUtil.NGUIWhite
    else
        self.playButton_Collider.enabled = false
        self.playButton_Lock:SetActive(true)
        self.playButton_Symbol.color = ColorUtil.NGUIShaderGray
    end
end

function PetInfoView:UpdatePetBody()
    local unlockBodys = self.petInfoData:GetUnLockBodys()
    self.petBody_lock:SetActive(false)
    self.petBody_Collider.enabled = true
    self.petBody_bg.color = ColorUtil.NGUIWhite
    self.petBody_Icon.color = ColorUtil.NGUIWhite
    self.petBody_Icon.gameObject:SetActive(true)
    IconManager:SetFaceIcon(self.petInfoData:GetHeadIcon(), self.petBody_Icon)
end

function PetInfoView:GetCurNpet()
    if self.petInfoData == nil then
        return
    else
        return PetProxy.Instance:GetMySceneNpet(self.petInfoData.petid)
    end
end

local PetShowAttris1 = { "Atk", "MAtk", "Def", "MDef" }
local PetShowAttris2 = { "Str", "Int", "Vit", "Agi", "Dex", "Luk" }

function PetInfoView:UpdateAtrtri()
    local npet = self:GetCurNpet()
    if npet == nil then
        self:CloseSelf()
        return
    end
    local attriDatas = {}
    local props = npet.data.props
    if not props then
        self.attriCtl:ResetDatas(attriDatas)
        return
    end
    do
        local hp = ((props:GetPropByName("Hp"))):GetValue()
        local maxhp = ((props:GetPropByName("MaxHp"))):GetValue()
        local hpdata = {}
        hpdata[1] = PetInfoLabelCell.Type.Attri
        hpdata[2] = "Hp"
        hpdata[3] = hp .. "/" .. maxhp
        table.insert(attriDatas, hpdata)
        for i = 1, #PetShowAttris1 do
            local prop = props:GetPropByName(PetShowAttris1[i])
            if prop then
                local pdata = {}
                pdata[1] = PetInfoLabelCell.Type.Attri
                pdata[2] = prop.propVO.displayName
                pdata[3] = prop:GetValue()
                table.insert(attriDatas, pdata)
            end
        end
        if self.petInfoData.skills and 0 < #self.petInfoData.skills then
            local skilldatas = {}
            skilldatas[1] = PetInfoLabelCell.Type.Skill
            skilldatas[2] = self.petInfoData:GetSkillDisplayDatasForUI()
            table.insert(attriDatas, skilldatas)
        end
        for i = 1, #PetShowAttris2 do
            local prop = props:GetPropByName(PetShowAttris2[i])
            if prop then
                local pdata = {}
                pdata[1] = PetInfoLabelCell.Type.Attri
                pdata[2] = prop.propVO.displayName
                pdata[3] = prop:GetValue()
                table.insert(attriDatas, pdata)
            end
        end
        local petFriendRatio = self.petInfoData:GetPetFriendRatio() or _EmptyTable
        local friendlyEvents = self.petInfoData:GeMyPetFriendEvents()
        local lastRatioValue = nil
        for i = 1, 10 do
            for k, v in pairs(friendlyEvents) do
                local item = v[0]
                local eventkey = v[1]
                if item == i then
                    local eventtip = self.EventTip[eventkey]
                    local unlocktip = {}
                    unlocktip[1] = PetInfoLabelCell.Type.Attri
                    unlocktip[2] = string.format(ZhString.PetInfoView_UnlockTip, item, eventtip)
                    table.insert(attriDatas, unlocktip)
                end
            end
            if petFriendRatio[i] ~= 0 and petFriendRatio[i] ~= lastRatioValue then
                lastRatioValue = petFriendRatio[i]
                local unlocktip = {}
                unlocktip[1] = PetInfoLabelCell.Type.Attri
                unlocktip[2] = string.format(ZhString.PetInfoView_Unlock_PetWort_MulTime, i,
                    math.floor(petFriendRatio[i] * 100))
                table.insert(attriDatas, unlocktip)
            end
        end
        self.attriCtl:ResetDatas(attriDatas)
    end
end

function PetInfoView:UpdatePetEquips()
    local equips = self.petInfoData:GetEquips()
    self.petEquip1Cell:SetData(equips[1])
end

function PetInfoView:UpdateGiftInfo()
    local isComposePet = nil ~= Table_PetCompose[self.petInfoData.petid]
    if isComposePet then
        self:Hide(self.gift_num)
        IconManager:SetUIIcon(MulitiGiftIcon, self.giftSprite)
        return
    end
    self:Show(self.gift_num)
    local giftItems = self.petInfoData:GetGiftItems()
    local itemid = nil
    if giftItems then
        _, itemid = next(giftItems)
    end
    if not itemid then
        return
    end
    self.gift_num.text = BagProxy.Instance:GetItemNumByStaticID(itemid) or 0
    do
        local icon = Table_Item[itemid] and Table_Item[itemid].Icon
        if icon then
            IconManager:SetItemIcon(icon, self.giftSprite)
        end
    end
end

function PetInfoView:UpdatePetTotalInfo()
    self:UpdatePetBriefInfo()
    self:UpdatePetBody()
    self:UpdatePetEquips()
    self:UpdateGiftInfo()
end

function PetInfoView:MapEvent()
    self:AddListenEvt(ItemEvent.ItemUpdate, self.HandleItemUpdate)
    self:AddListenEvt(ServiceEvent.ScenePetEquipUpdatePetCmd, self.UpdatePetEquips)
    self:AddListenEvt(ServiceEvent.ScenePetPetInfoPetCmd, self.UpdatePetTotalInfo)
    self:AddListenEvt(ServiceEvent.ScenePetPetInfoUpdatePetCmd, self.UpdatePetTotalInfo)
    self:AddListenEvt(ServiceEvent.ScenePetUnlockNtfPetCmd, self.HandlePetUnlockNtfPetCmd)
    self:AddListenEvt(ServiceEvent.ScenePetPetOffPetCmd, self.HandleScenePetPetOff)
    self:AddListenEvt(ServiceEvent.ScenePetResetSkillPetCmd, self.HandleSkillReset)
    self:AddListenEvt(ServiceEvent.ScenePetContractSkillLevelUpPetCmd, self.UpdatePetTotalInfo)
    self:AddListenEvt(ServiceEvent.NUserBeFollowUserCmd, self.UpdateHandSymbol)
    self:AddDispatcherEvt(FunctionFollowCaptainEvent.StateChanged, self.UpdateHandSymbol)
    self:AddListenEvt(SceneUserEvent.SceneRemovePets, self.HandleSceneRemovePets)
    self:AddListenEvt(PetCreatureEvent.PetChangeDress, self.RecvPetChangeDress)
    self:AddListenEvt(PetCreatureEvent.PetDressPreview, self.HandlePreview)
end

function PetInfoView:HandlePreview()
    local previewData = ((FunctionPet.Me())):GetPreviewData()
    local result = false
    for k, v in pairs(previewData) do
        if nil ~= k then
            self:Show(self.previewObj)
            return
        end
    end
    self:Hide(self.previewObj)
end

function PetInfoView:RecvPetChangeDress(note)
    local data = note.body
    if data and self.petDressingBord then
        self.petDressingBord:RecvPetChangeDress(data)
    end
end

function PetInfoView:HandleSceneRemovePets(note)
    if self:GetCurNpet() == nil then
        self:CloseSelf()
    end
end

function PetInfoView:HandleItemUpdate()
    self:UpdateGiftInfo()
    self:UpdatePetEquips()
end

function PetInfoView:HandleSkillReset(note)
    local skillSlots = nil
    if self.petInfoData and self.petInfoData:HasContractSkill() then
        local body = note and note.body
        local itemid = body and body.id
        if itemid == nil or itemid == 0 then
            itemid = self.lastResetSkillItemId
        end
        local slotConfig = GameConfig.Pet.reset_skills_slot_limit or DefaultContractResetSkillSlots
        skillSlots = itemid and slotConfig and slotConfig[itemid]
    end
    self.lastResetSkillItemId = nil
    local cells = self.attriCtl:GetCells()
    if not cells then
        return
    end
    for i = 1, #cells do
        cells[i]:PlayResetEffect(skillSlots)
    end
end

function PetInfoView:HandlePetUnlockNtfPetCmd(note)
    self:UpdatePetEquips()
    self:UpdatePetBody()
end

function PetInfoView:HandleScenePetPetOff(note)
    local petid = note.body.petid
    if petid and petid == self.petInfoData.petid then
        self:CloseSelf()
    end
end

function PetInfoView:HandleSceneRemovePets(note)
    local petids = note.body
    if not petids then
        return
    end
    for i = 1, #petids do
        if petids[i] == self.petInfoData.guid then
            self:CloseSelf()
            break
        end
    end
end

function PetInfoView:OnEnter()
    PetInfoView.super.OnEnter(self)
    self.petInfoData = self.viewdata.viewdata.petInfoData
    if self.petInfoData == nil then
        return
    end
    local npet = self:GetCurNpet()
    if npet then
        self:CameraFaceTo(npet.assetRole.completeTransform, CameraConfig.NPC_FuncPanel_ViewPort)
    end
    self:UpdatePetTotalInfo()
    FunctionPet.Me():SetCameraFoucus(false)
    EventManager.Me():AddEventListener(MyselfEvent.Pet_HpChange, self.UpdateAtrtri, self)
end

function PetInfoView:OnExit()
    EventManager.Me():RemoveEventListener(MyselfEvent.Pet_HpChange, self.UpdateAtrtri, self)
    PetInfoView.super.OnExit(self)
    TipManager.Instance:CloseTip()
    FunctionPet.Me():SetCameraFoucus(true);
    ((FunctionPet.Me())):ClearPreviewData()
    local scenePet = PetProxy.Instance:GetMySceneNpet()
    if scenePet then
        scenePet:ReDress()
    end
    self:CameraReset()
end
