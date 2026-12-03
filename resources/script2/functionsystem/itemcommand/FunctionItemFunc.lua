-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/ItemCommand/FunctionItemFunc.txt

FunctionItemFunc = class("FunctionItemFunc")
autoImport("EquipUtil")
ItemFuncState = { Active = 1, InActive = 2, Grey = 3 }
FunctionItemFunc_Source = {
    MainBag = 1,
    RoleEquipBag = 2,
    StorageBag = 4,
    CommonStorageBag = 8,
    TempBag = 16,
    BarrowBag = 32,
    HomeBag = 64
}
local ItemFunction = GameConfig.ItemFunction

function FunctionItemFunc.Me()
    if nil == FunctionItemFunc.me then
        FunctionItemFunc.me = FunctionItemFunc.new()
    end
    return FunctionItemFunc.me
end

function FunctionItemFunc:ctor()
    self.funcMap = {}
    self.checkMap = {}
    self.funcMap.GetTask = FunctionItemFunc.GetQuestByItem
    self.funcMap.MakePic = FunctionItemFunc.MakePicEvt
    self.funcMap.DepositFashion = FunctionItemFunc.DepositFashionEvt
    self.funcMap.Dress = FunctionItemFunc.EquipEvt
    self.funcMap.Apply = FunctionItemFunc.ItemUseEvt
    self.funcMap.UseEffectItem = FunctionItemFunc.UseEffectItemEvt
    self.funcMap.ConfigBuffItem = FunctionItemFunc.ConfigBuffItem
    self.funcMap.Shortcutkey = FunctionItemFunc.ShortcutkeyEvt
    self.funcMap.Sale = FunctionItemFunc.SaleEvt
    self.funcMap.Discharge = FunctionItemFunc.OffEquip_Equip
    self.funcMap.GetoutFashion = FunctionItemFunc.OffEquip_Fashion
    self.funcMap.Combine = FunctionItemFunc.Combine
    self.funcMap.CombineTip = FunctionItemFunc.Combine
    self.funcMap.DepositRepository = FunctionItemFunc.DepositRepositoryEvt
    self.funcMap.WthdrawnRepository = FunctionItemFunc.WthdrawnRepositoryEvt
    self.funcMap.PersonalDepositRepository = FunctionItemFunc.PersonalDepositRepositoryEvt
    self.funcMap.PersonalWthdrawnRepository = FunctionItemFunc.PersonalWthdrawnRepositoryEvt
    self.funcMap.RemoveEquipCard = FunctionItemFunc.RemoveEquipCardEvt
    self.funcMap.Active = FunctionItemFunc.ActiveEvt
    self.funcMap.Inlay = FunctionItemFunc.InlayEvt
    self.funcMap.Pitch = FunctionItemFunc.PitchEvt
    self.funcMap.PickUpFromTempBag = FunctionItemFunc.PickUpFromTempBag
    self.funcMap.OpenBarrowBag = FunctionItemFunc.OpenBarrowBag
    self.funcMap.Adventure = FunctionItemFunc.Adventure
    self.funcMap.Hatch = FunctionItemFunc.Hatch
    self.funcMap.PetFight = FunctionItemFunc.PetFight
    self.funcMap.CallbackPet = FunctionItemFunc.CallbackPet
    self.funcMap.QuickPetPackIn = FunctionItemFunc.QuickPetPackIn
    self.funcMap.QuickPetPackOut = FunctionItemFunc.QuickPetPackOut
    self.funcMap.PutInBarrow = FunctionItemFunc.PutInBarrow
    self.funcMap.PutBackBarrow = FunctionItemFunc.PutBackBarrow
    self.funcMap.PutFood_Public = FunctionItemFunc.PutFood_Public
    self.funcMap.PutFood_Team = FunctionItemFunc.PutFood_Team
    self.funcMap.PutFood_Self = FunctionItemFunc.PutFood_Self
    self.funcMap.PutFood_Pet = FunctionItemFunc.PutFood_Pet
    self.funcMap.Open_Letter = FunctionItemFunc.Open_Letter
    self.funcMap.UnloadPetEquip = FunctionItemFunc.UnloadPetEquip
    self.funcMap.Open_MarriageManual = FunctionItemFunc.Open_MarriageManual
    self.funcMap.Open_MarriageCertificate = FunctionItemFunc.Open_MarriageCertificate
    self.funcMap.Send_WeddingDress = FunctionItemFunc.Send_WeddingDress
    self.funcMap.OpenRegistTicket = FunctionItemFunc.OpenRegistTicket
    self.funcMap.EmbedGem = FunctionItemFunc.EmbedGem
    self.funcMap.AppraiseGem = FunctionItemFunc.AppraiseGem
    self.funcMap.HomeCompose = FunctionItemFunc.HomeCompose
    self.funcMap.HomeStoreIn = FunctionItemFunc.HomeStoreIn
    self.funcMap.HomeStoreOut = FunctionItemFunc.HomeStoreOut
    self.funcMap.ShowCoupleCode = FunctionItemFunc.ShowCoupleCode
    self.funcMap.UseSkillItem = FunctionItemFunc.UseSkillItem
    self.funcMap.QuickMake = FunctionItemFunc.QuickMake
    self.funcMap.TwentyOneDaysDevelop = FunctionItemFunc.TwentyOneDaysDevelop
    self.funcMap.PersonalArtifactIdentify = FunctionItemFunc.PersonalArtifactIdentify
    self.funcMap.PersonalArtifactPutIn = FunctionItemFunc.PersonalArtifactPutIn
    self.funcMap.AutoHealing = FunctionItemFunc.AutoHealing
    self.funcMap.Strength = FunctionItemFunc.Strength
    self.funcMap.ExtractionActive = FunctionItemFunc.ExtractionActive
    self.funcMap.ExtractionDeactive = FunctionItemFunc.ExtractionDeactive
    self.funcMap.BeVIP = FunctionItemFunc.BeVIP
    self.funcMap.AdvancedCostEnchant = FunctionItemFunc.AdvancedCostEnchant
    self.funcMap.FateSelect = FunctionItemFunc.FateSelectGoto
    self.funcMap.InlayMemory = FunctionItemFunc.MemoryInlayEvt
    self.funcMap.MemoryUpgrade = FunctionItemFunc.MemoryUpgradeEvt
    self.funcMap.UseAnonymousItem = FunctionItemFunc.UseAnonymousItem
    self.funcMap.OpenVideo = FunctionItemFunc.OpenVideo
    self.funcMap.Train = FunctionItemFunc.Train
    self.checkMap.OpenVideo = FunctionItemFunc.CheckOpenVideo
    self.checkMap.Inlay = FunctionItemFunc.CheckInlay
    self.checkMap.Combine = FunctionItemFunc.CheckCombine
    self.checkMap.MakePic = FunctionItemFunc.CheckMakePic
    self.checkMap.DepositFashion = FunctionItemFunc.CheckEquip
    self.checkMap.Dress = FunctionItemFunc.CheckEquip
    self.checkMap.Apply = FunctionItemFunc.CheckApply
    self.checkMap.UseEffectItem = FunctionItemFunc.CheckUseEffectItem
    self.checkMap.ConfigBuffItem = FunctionItemFunc.CheckConfigBuffItem
    self.checkMap.GotoUse = FunctionItemFunc.CheckGotoUse
    self.checkMap.Send_WeddingDress = FunctionItemFunc.CheckSend_WeddingDress
    self.checkMap.PutFood = FunctionItemFunc.CheckPutFood
    self.checkMap.PutFood_Pet = FunctionItemFunc.CheckPutFoodPet
    self.checkMap.HomeCompose = FunctionItemFunc.CheckHomeCompose
    self.checkMap.HomeStoreIn = FunctionItemFunc.CheckHomeStoreIn
    self.checkMap.HomeStoreOut = FunctionItemFunc.CheckHomeStoreOut
    self.checkMap.ExtractionActive = FunctionItemFunc.CheckExtractionActive
    self.checkMap.ExtractionDeactive = FunctionItemFunc.CheckExtractionDeactive
    self.checkMap.CheckBeVIP = FunctionItemFunc.CheckBeVIP
    self.checkMap.AdvancedCostEnchant = FunctionItemFunc.CheckAdvancedCostEnchant
    self.checkMap.Strength = FunctionItemFunc.CheckStrength
    self.checkMap.Train = FunctionItemFunc.CheckTrain
    self.checkMap.QuickPetPackIn = FunctionItemFunc.CheckQuickPetPackIn
    self.checkMap.QuickPetPackOut = FunctionItemFunc.CheckQuickPetPackOut
    self.checkMap.Hatch = FunctionItemFunc.CheckHatch
    self.checkMap.PetFight = FunctionItemFunc.CheckPetFight
    self.checkMap.CallbackPet = FunctionItemFunc.CheckCallbackPet
    self.funcMap.CouponGoShop = FunctionItemFunc.CouponGoShopEvt
    self.funcMap.CouponExchange = FunctionItemFunc.CouponExchangeEvt
    self.checkMap.CouponGoShop = FunctionItemFunc.CheckCouponUsable
    self.checkMap.CouponExchange = FunctionItemFunc.CheckCouponUsable
end

function FunctionItemFunc:GetItemDefaultFunc(data, source, dest_isfashion)
    if not data or not data.staticData then
        return
    end
    if source == FunctionItemFunc_Source.RoleEquipBag then
        return self.funcMap.Discharge
    end
    do
        local fids = FunctionItemFunc.GetItemFuncIds(data.staticData.id, source, dest_isfashion)
        if not fids then
            return
        end
        for i = 1, #fids do
            local default = ItemFunction[ fids[i] ]
            local ftype = default and default.type
            if default and FunctionItemFunc.Me():CheckFuncState(ftype, data) == ItemFuncState.Active then
                return self.funcMap[ftype], fids[i]
            end
        end
    end
end

local FashionEquipMap = { [6] = 5, [8] = 7 }
local EquipFashionMap = { [5] = 6, [7] = 8 }

function FunctionItemFunc.GetItemFuncIds(itemId, surtype, dest_isfashion)
    local Function = nil
    if GameConfig.SpecialItemFunction and GameConfig.SpecialItemFunction[itemId] then
        Function = GameConfig.SpecialItemFunction[itemId]
    end
    if Function == nil then
        local sData = Table_Item[itemId]
        if sData == nil then
            return
        end
        local typeConfig = Table_ItemType[sData.Type]
        if typeConfig == nil then
            return
        end
        Function = typeConfig.Function
    end
    if Function == nil then
        return
    end
    if not surtype then
        surtype = FunctionItemFunc_Source.MainBag
    end
    local list = {}
    local itemFunction = nil
    for i = 1, #Function do
        local fid = Function[i]
        itemFunction = ItemFunction[fid]
        if itemFunction and 0 < itemFunction.showtype & surtype then
            if dest_isfashion then
                if FashionEquipMap[fid] then
                    fid = FashionEquipMap[fid]
                end
            elseif EquipFashionMap[fid] then
                fid = EquipFashionMap[fid]
            end
            table.insert(list, fid)
        end
    end
    return list
end

function FunctionItemFunc:GetFuncById(id)
    if not id then
        return nil
    end
    local config = GameConfig.ItemFunction[id]
    if config then
        return self:GetFunc(config.type)
    else
        return nil
    end
end

function FunctionItemFunc:GetFunc(key)
    return self.funcMap[key]
end

function FunctionItemFunc.GetQuestByItem(data)
    local canGo = FunctionItemFunc.bGetTaskItemType(data.staticData)
    if canGo then
        return
    end
    local itemData = BagProxy.Instance:GetItemByStaticID(data.staticData.id)
    if itemData then
        FunctionItemFunc.TryUseItem(itemData)
    end
end

function FunctionItemFunc.bGetTaskItemType(staticData)
    if not Table_UseItem[staticData.id] or not Table_UseItem[staticData.id].UseEffect then
        return false
    end
    local questID = Table_UseItem[staticData.id].UseEffect.id
    local bGet
    return not (not questID or not bGet)
end

function FunctionItemFunc.MakePicEvt(data)
    GameFacade.Instance:sendNotification(UIEvent.ShowUI, { viewname = "PicTipPopUp", data = data })
end

function FunctionItemFunc.DepositFashionEvt(data, pos)
    local limitlv = data.staticData.Level
    local mylv
    if limitlv and 0 < limitlv and mylv < limitlv then
        MsgManager.ShowMsgByIDTable(40, limitlv)
        return
    end
    if data.IsPetEgg and data:IsPetEgg() then
        if not data.petEggInfo or not data.petEggInfo:PetMountCanEquip() then
            return
        end
    end
    if data.equipInfo and data.equipInfo:IsMyDisplayForbid() then
        MsgManager.ShowMsgByID(40310)
    end
    ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_PUTFASHION, pos, data.staticData.id)
    GameFacade.Instance:sendNotification(ItemEvent.Equip)
end

function FunctionItemFunc.Combine(data, count)
    if data == nil or data.staticData == nil then
        return
    end
    do
        local composeid = data.staticData.ComposeID
        if composeid == nil then
            return
        end
        local maxNum = FunctionItemFunc._GetCombineMaxNum(data.staticData.id)
        if not count or count <= maxNum then
            ServiceItemProxy.Instance:CallProduce(nil, composeid, nil, nil, count)
        elseif 0 < maxNum then
            ServiceItemProxy.Instance:CallProduce(nil, composeid, nil, nil, maxNum)
            MsgManager.ShowMsgByIDTable(43238, maxNum)
        else
            MsgManager.ShowMsgByIDTable(3004)
        end
    end
end

function FunctionItemFunc._GetCombineMaxNum(itemid)
    local cid = itemid and Table_Item[itemid].ComposeID
    if cid == nil then
        return 0
    end
    local beCostItem = Table_Compose[cid].BeCostItem
    local _BagProxy = BagProxy.Instance
    local packageCheck = _BagProxy:Get_PackageMaterialCheck_BagTypes(BagProxy.MaterialCheckBag_Type.Produce)
    local hasleft = false
    local maxNum = 999
    local num, cNum = nil
    for i = 1, #beCostItem do
        local cost = beCostItem[i]
        if cost.id ~= 100 then
            num = _BagProxy:GetItemNumByStaticID(cost.id, packageCheck)
            cNum = math.floor(num / cost.num)
            maxNum = maxNum == nil and cNum or math.min(cNum, maxNum)
            if hasleft == false and 0 < num % cost.num then
                hasleft = true
            end
        end
    end
    return maxNum, hasleft
end

function FunctionItemFunc.EquipEvt(data)
    local site = BagProxy.Instance:GetToEquipPos()
    FunctionItemFunc.CallEquipEvt(data, site)
end

function FunctionItemFunc.ActiveEvt(data)
    FunctionItemFunc.ItemUseEvt(data)
end

function FunctionItemFunc.ItemUseEvt(data, count, cellCtl)
    if BagProxy.Instance:CheckIsQuickBuffPackageItem(data) then
        FunctionSecurity.Me():UseItem(function()
                BagProxy.Instance:UseQuickBuffConfigItems(data)
            end,
            { itemData = data })
        return
    end
    FunctionSecurity.Me():UseItem(function()
            FunctionItemFunc.TryUseItem(data, nil, count, cellCtl)
        end,
        { itemData = data })
end

function FunctionItemFunc.UseEffectItemEvt(data, count, cellCtl)
    FunctionSecurity.Me():UseItem(function()
            if Table_UseItem[data.staticData.id] then
                FunctionItemFunc.DoUseItem(data, nil, count)
            else
                FunctionItemFunc.TryUseItem(data, nil, count, cellCtl)
            end
        end,
        { itemData = data })
end

function FunctionItemFunc.ConfigBuffItem(itemdata)
    GameFacade.Instance:sendNotification(UIEvent.JumpPanel, { view = PanelConfig.QuickBuffSetPopUp })
end

function FunctionItemFunc.CheckConfigBuffItem(itemdata)
    return ItemFuncState.Active
end

function FunctionItemFunc.ShortcutkeyEvt(data)

end

function FunctionItemFunc.SaleEvt(data)
    AudioUtility.PlayOneShot2D_Path(AudioMap.UI.Coin, AudioSourceType.UI)
    ServiceItemProxy.Instance:CallSellItem(data.id, data.num)
end

function FunctionItemFunc.OffEquip_Equip(data)
    if not data or not data.staticData then
        return
    end
    if data:CanIOffEquip() then
        local site = BagProxy.Instance:GetToEquipPos()
        ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_OFF, site, data.id)
        return
    else
        return
    end
end

function FunctionItemFunc.OffEquip_Fashion(data, pos)
    if not data or not data.staticData then
        return
    end
    if not data:CanIOffEquip() then
        return
    end
    if not data.deltime or not (0 < data.deltime) then
        ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_OFFFASHION, pos,
            data.staticData.id)
    else
        Game.LogicManager_Myself_Userdata:SetChangeDressDirty()
        local site = RoleEquipBagData.GetEquipSiteByItemid(data.staticData.id)
        local siteEquip = BagProxy.Instance.fashionEquipBag:GetEquipBySite(site)
        xdlog("set dirty manual", data.id)
        if siteEquip and siteEquip.id then
            ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_OFFFASHION, pos,
                siteEquip.id)
        end
    end
end

function FunctionItemFunc.DepositRepositoryEvt(data, count)
    if not data then
        return
    end
    if data:CanStorage(BagProxy.BagType.Storage) then
        ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_PUTSTORE, nil, data.id, nil,
            count)
        return
    end
    MsgManager.ShowMsgByID(38)
end

function FunctionItemFunc.WthdrawnRepositoryEvt(data, count)
    if not data then
        return
    end
    if RepositoryViewProxy.Instance:GetViewTab() ~= RepositoryView.Tab.CommonTab then
        ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_OFFSTORE, nil, data.id, nil,
            count)
        return
    end
    local itemdata = BagProxy.Instance:GetItemByGuid(data.id, BagProxy.BagType.Storage)
    if itemdata == nil then
        ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_OFFSTORE, nil, data.id, nil,
            count)
        return
    end
    local roleLevel = MyselfProxy.Instance:RoleLevel()
    if itemdata.petEggInfo == nil or not (roleLevel < itemdata.petEggInfo.lv) then
        ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_OFFSTORE, nil, data.id, nil,
            count)
        return
    end
    MsgManager.ConfirmMsgByID(8024,
        function()
            ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_OFFSTORE, nil, data.id, nil,
                count)
        end,
        nil, nil, roleLevel)
end

function FunctionItemFunc.PersonalDepositRepositoryEvt(data, count)
    if not data then
        return
    end
    if data:CanStorage(BagProxy.BagType.PersonalStorage) then
        ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_PUTPSTORE, nil, data.id, nil,
            count)
        return
    end
    MsgManager.ShowMsgByID(38)
end

function FunctionItemFunc.PersonalWthdrawnRepositoryEvt(data, count)
    if data then
        ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_OFFPSTORE, nil, data.id, nil,
            count)
    end
end

function FunctionItemFunc.RemoveEquipCardEvt(data)
    if not data or not data.equipedCardInfo then
        return
    end
    for k, v in pairs(data.equipedCardInfo) do
        ServiceItemProxy.Instance:CallEquipCard(SceneItem_pb.ECARDOPER_EQUIPOFF, v.guid, data.id)
    end
end

function FunctionItemFunc.InlayEvt(data)
    if not data then
        return
    end
    if data.cardInfo then
        local filterDatas = BagProxy.Instance:FilterEquipedCardItems(data.cardInfo.Position)
        if 0 < #filterDatas then
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                {
                    view = PanelConfig.UseCardPopUp,
                    viewdata = { carddata = data, equipdatas = filterDatas }
                })
            return true
        end
        MsgManager.ShowMsgByIDTable(510)
        return
    end
    local cardSlotNum = data.cardSlotNum
    if not data.equipedCardInfo then
        local equipCards = {}
    end
    local maxSlotNum = data.GetMaxCardSlot and data:GetMaxCardSlot() or 0
    if 0 < cardSlotNum then
        local filterCards = {}
        local pos = ItemUtil.getEquipPos(data.staticData.id)
        local items = BagProxy.Instance.bagData:GetItems()
        for i = 1, #items do
            if items[i].cardInfo and items[i].cardInfo.Position == pos then
                table.insert(filterCards, items[i])
            end
        end
        if not (0 < #filterCards) then
            MsgManager.ShowMsgByIDTable(512)
            return
        end
        local packageEnter = BagProxy.Instance.packageEnter
        local packageViewTab = BagProxy.Instance.packageTab or 1
        GameFacade.Instance:sendNotification(UIEvent.ShowUI,
            { viewname = "EquipIntegrateView", viewdata = { itemdata = data, index = 4 } })
        if packageEnter then
            local function exitCallback()
                if packageViewTab then
                    BagProxy.Instance:SetPackageViewTab(packageViewTab)
                end
                GameFacade.Instance:sendNotification(UIEvent.JumpPanel, { view = PanelConfig.Bag })
            end

            EventManager.Me():PassEvent(UIEvent.ExitCallback, exitCallback)
        end
        return true
    end
    if not (0 < maxSlotNum) then
        return
    end
    local packageEnter = BagProxy.Instance.packageEnter
    local packageViewTab = BagProxy.Instance.packageTab or 1
    GameFacade.Instance:sendNotification(UIEvent.ShowUI,
        { viewname = "EquipIntegrateView", viewdata = { itemdata = data, index = 4 } })
    if packageEnter then
        local function exitCallback()
            if packageViewTab then
                BagProxy.Instance:SetPackageViewTab(packageViewTab)
            end
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel, { view = PanelConfig.Bag })
        end

        EventManager.Me():PassEvent(UIEvent.ExitCallback, exitCallback)
    end
    return true
end

function FunctionItemFunc.PitchEvt(data)
    local viewdata = {
        view = PanelConfig.ShopMallExchangeView,
        viewdata = { exchange = ShopMallExchangeEnum.Sell }
    }
    GameFacade.Instance:sendNotification(UIEvent.JumpPanel, viewdata)
end

local selectMountTempList = {}

function FunctionItemFunc.CallEquipEvt(data, site)
    if not data then
        return
    end
    if not data.equipInfo and not data:IsMount() then
        return
    end
    local poses = data.equipInfo:GetEquipSite()
    local class = MyselfProxy.Instance:GetMyProfession()
    local ShieldPosCanEquipWeapon = ProfessionProxy.ShieldPosCanEquipWeapon(class, Game.Myself)
    if ShieldPosCanEquipWeapon and data.equipInfo:IsWeapon() then
        poses = MyselfProxy.Instance:GetHeinrichWeaponPos(poses)
    end
    if poses then
        local posIsRight = false
        for _, sc in pairs(poses) do
            if sc == site then
                posIsRight = true
                break
            end
        end
        if not posIsRight then
            local nullPos, lowPos, lowEquipScore = nil
            local IsViceEquipType = BagProxy.Instance:IsViceEquipType()
            for _, pos in pairs(poses) do
                local equip = nil
                if not IsViceEquipType or not ItemUtil.HasMappingPos(pos) then
                    equip = BagProxy.Instance.roleEquip:GetEquipBySite(pos)
                else
                    equip = BagProxy.Instance.shadowBagData:GetEquipBySite(pos)
                end
                if not equip then
                    nullPos = pos
                    break
                end
                local score = equip.equipInfo:GetReplaceValues()
                if not lowEquipScore or score < lowEquipScore then
                    lowEquipScore = score
                    lowPos = pos
                end
            end
            site = nullPos or lowPos
        end
    end
    if data:IsMountPet() then
        local fashionMount = BagProxy.Instance.fashionEquipBag:GetMount()
        if fashionMount and fashionMount.staticData.id == data.staticData.id then
            MsgManager.ShowMsgByIDTable(27204)
            return
        end
    end
    local myPro = Game.Myself.data.userdata:Get(UDEnum.PROFESSION)
    local isValid = data.equipInfo:CanUseByProfess(myPro)
    if not isValid then
        MsgManager.ShowMsgByIDTable(18)
        return
    end
    local limitlv = data.staticData.Level
    local mylv
    if limitlv and 0 < limitlv and mylv < limitlv then
        MsgManager.ShowMsgByIDTable(40, limitlv)
        return
    end
    local equipPosOnCdTime = MyselfProxy.Instance:GetEquipPosOnCdTime(site)
    if equipPosOnCdTime then
        local itemTypeSData = Table_ItemType[data.staticData.Type]
        MsgManager.FloatMsg(nil,
            string.format(ZhString.PackageView_EquipPosOnCd,
                itemTypeSData and OverSea.LangManager.Instance():GetLangByKey(itemTypeSData.Name)
                    or "",
                math.ceil(equipPosOnCdTime)))
        return
    end
    if data.equipInfo and data.equipInfo:IsMyDisplayForbid() then
        MsgManager.ShowMsgByID(40310)
    end
    if BagProxy.Instance:IsViceEquipType() and site and site <= 6 then
        local quenchper = data:GetQuenchPer() or 0
        if quenchper <= 0 then
            MsgManager.ShowMsgByID(43334)
            return
        end
    end
    do
        local sendSuccess = ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_ON, site,
            data.id, false, nil, data.quickUse, data.staticData.id)
        if not sendSuccess then
            return
        end
        GameFacade.Instance:sendNotification(ItemEvent.Equip)
        if not data:IsMount() then
            return
        end
        local skillId = GameConfig.SkillQuickRideID[1]
        local mountGuids = Game.SkillOptionManager:GetMultiSkillOption(Game.SkillOptionManager.OptionEnum.SelectMount,
            skillId)
        if not mountGuids or mountGuids[1] ~= data.id then
            TableUtility.ArrayClear(selectMountTempList)
            selectMountTempList[#selectMountTempList + 1] = data.id
            Game.SkillOptionManager:AskSetMultiSkillOption(Game.SkillOptionManager.OptionEnum.SelectMount,
                skillId, selectMountTempList)
        end
    end
end

local Adventure_Card_MenuId = 29

function FunctionItemFunc.TryUseItem(data, target, count)
    local sdata = data and data.staticData
    local myPro = MyselfProxy.Instance:GetMyProfession()
    local myTypeBranch = ProfessionProxy.GetTypeBranchFromProf(myPro)
    local bUnlock = false
    local classTab = Table_UseItem[sdata.id] and Table_UseItem[sdata.id].Class
    if nil == classTab or not (0 < #classTab) then
        bUnlock = true
    else
        for k, v in pairs(classTab) do
            if myTypeBranch == ProfessionProxy.GetTypeBranchFromProf(v) and v <= myPro then
                bUnlock = true
            end
        end
    end
    if not bUnlock then
        MsgManager.ShowMsgByID(18)
        return
    end
    if not GVGCookingHelper.Me():isCanUseCooking(sdata.id) then
        return
    end
    local lotteryType = LotteryProxy.Instance:GetLotteryTypeByTicket(sdata.id)
    if lotteryType then
        FunctionLottery.Me():OpenNewLotteryByType(lotteryType)
        return
    end
    if 0 < data.cdTime then
        return
    end
    local mylv
    if sdata.Level and 0 < sdata.Level and mylv < sdata.Level then
        MsgManager.ShowMsgByIDTable(40, sdata.Level)
        return
    end
    local joblv = sdata.JobLevel
    local myjob
    if joblv and 0 < joblv and myjob < joblv then
        MsgManager.ShowMsgByIDTable(28005, joblv)
        return
    end
    if (sdata.id == 500503 or sdata.id == 500516) and not TeamProxy.Instance:IHaveTeam() then
        MsgManager.ShowMsgByID(332)
        return
    end
    local itemRefConfig = Table_ItemRef[sdata.id]
    if itemRefConfig then
        local showPanel = false
        if itemRefConfig.Menu_ID and not FunctionUnLockFunc.Me():CheckCanOpen(itemRefConfig.Menu_ID) then
            showPanel = true
        end
        if itemRefConfig.Time_ID
            and not FunctionUnLockFunc.checkFuncTimeValid(itemRefConfig.Time_ID) then
            showPanel = true
        end
        if showPanel then
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                { view = PanelConfig.ItemGuidePopUp, viewdata = { ID = sdata.id } })
            return
        end
    end
    local useMode = sdata.UseMode
    if useMode == nil or sdata.Type == 75 then
        if not ItemsWithRoleStatusChange.Instance():ItemIsCouldUseWithCurrentStatus(sdata.Type,
            sdata.id) then
            return
        end
        if data:IsLimitUse() then
            if sdata.Type == 106 then
                MsgManager.ShowMsgByID(3795)
            end
            return
        end
        if DungeonProxy.Instance:CheckRoguelikeItemUsable(sdata.id) then
            if sdata.id == 5901 then
                local deadPlayerCount = 0
                local player = nil
                local memberList = TeamProxy.Instance.myTeam:GetPlayerMemberList(true, true)
                for i = 1, #memberList do
                    if memberList[i]:IsRobotMember() then
                        player = NSceneNpcProxy.Instance:Find(memberList[i].id)
                    else
                        player = NSceneUserProxy.Instance:Find(memberList[i].id)
                    end
                    if player and player:IsDead() then
                        deadPlayerCount = deadPlayerCount + 1
                    end
                end
                if deadPlayerCount == 0 then
                    MsgManager.ShowMsgByID(40721)
                    return
                end
            elseif DungeonProxy.Instance:CheckIsInTarotProgress() then
                local forbidItems = GameConfig.Roguelike.TarotRoomForbidItems
                if forbidItems and 0 < TableUtility.ArrayFindIndex(forbidItems, sdata.id) then
                    MsgManager.ShowMsgByID(26267)
                    return
                end
            end
        end
        local useItem = Table_UseItem[sdata.id]
        if useItem then
            local useEffect = useItem.UseEffect
            local isUnlock
            if useEffect.type == "unlockpetwear" and isUnlock then
                MsgManager.ShowMsgByID(31001)
                return
            end
            if useEffect.type == "quickpass_item" then
                local server_enum = useEffect.server_enum
                if server_enum and 0 < server_enum then
                    FunctionPve.Debug("[背包道具扫荡副本] 请求后端同步扫荡副本信息 enum|guid   ",
                        server_enum, data.id)
                    ServiceMessCCmdProxy.Instance:CallSyncQuickPassItemInfoMessCCmd(server_enum, nil,
                        data.id)
                end
                return
            end
            if useEffect.type == "equip" then
                if useEffect.refine ~= nil and useEffect.pos ~= nil then
                    local euqipData = BagProxy.Instance.roleEquip:GetEquipBySite(useEffect.pos)
                    if euqipData == nil then
                        MsgManager.ShowMsgByID(8001)
                        return
                    end
                    if useEffect.pos == SceneItem_pb.EEQUIPPOS_SHIELD
                        and euqipData.equipInfo:IsWeapon() then
                        MsgManager.ShowMsgByID(43389)
                        return
                    end
                    local refinelv = useEffect.refinelv
                    if refinelv < euqipData.equipInfo.refinelv then
                        MsgManager.ShowMsgByID(1358)
                        return
                    end
                    local maxRefinelv = BlackSmithProxy.Instance:MaxRefineLevelByData(euqipData.staticData)
                    if maxRefinelv < useEffect.refinelv then
                        MsgManager.ShowMsgByID(1358)
                        return
                    end
                    local equipGen = euqipData.equipInfo.equipData.IsNew or 0
                    if useEffect.new then
                        if equipGen ~= useEffect.new then
                            MsgManager.ShowMsgByID(1361)
                            return
                        end
                    elseif equipGen == 2 then
                        MsgManager.ShowMsgByID(1361)
                        return
                    end
                    if useEffect.refusedamage == 1 and euqipData.equipInfo.damage then
                        MsgManager.ShowMsgByID(26106)
                        return
                    end
                    if type(useItem.UsingSys) == "number" then
                        MsgManager.ConfirmMsgByID(useItem.UsingSys,
                            function()
                                FunctionItemFunc.DoUseItem(data, target, count)
                            end,
                            nil, nil, euqipData:GetName(), refinelv)
                    else
                        FunctionItemFunc.DoUseItem(data, target, count)
                    end
                    return
                end
            elseif useEffect.type == "secretgem_lvup_ticket" then
                if not GemProxy.CheckGemIsUnlocked(true) then
                    return
                end
                if not FunctionUnLockFunc.Me():CheckCanOpen(GameConfig.Gem.SecretlandGemMenuID, true)
                    or GemProxy.CheckGemForbidden(SceneItem_pb.EPACKTYPE_GEM_SECRETLAND) then
                    return
                end
                GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                    {
                        view = PanelConfig.GemContainerView,
                        viewdata = { page = "SecretLandGemOptionalPage", secretLandLvUpOnly = true }
                    })
            else
                if useEffect.type == "card_lvup_ticket" then
                    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                        {
                            view = PanelConfig.CardUpgradeJumpView,
                            viewdata = { tabIndex = 1708, selectTicket = data }
                        })
                    return
                end
                if useEffect.type == "refine_new_ticket" then
                    GameFacade.Instance:sendNotification(UIEvent.ShowUI,
                        {
                            viewname = "EquipIntegrateView",
                            viewdata = { index = 2, selectTicket = data }
                        })
                    return
                end
                if useEffect.type == "refine" then
                    local isfashion = false
                    if not useEffect.item_types then
                        GameFacade.Instance:sendNotification(UIEvent.ShowUI,
                            {
                                viewname = "EquipIntegrateView",
                                viewdata = { index = 2, selectTicket = data }
                            })
                        return
                    end
                    for i = 1, #useEffect.item_types do
                        if BagProxy.fashionType[ useEffect.item_types[i] ] then
                            break
                        end
                    end
                    GameFacade.Instance:sendNotification(UIEvent.ShowUI,
                        {
                            viewname = "EquipIntegrateView",
                            viewdata = { index = 2, selectTicket = data }
                        })
                    return
                elseif useEffect.type == "manual" then
                    if useEffect.method == "card" then
                        if not FunctionUnLockFunc.Me():CheckCanOpen(Adventure_Card_MenuId) then
                            MsgManager.FloatMsgTableParam(nil, ZhString.FunctionItemFunc_UseFail)
                            return
                        end
                        local quality = useEffect.quality
                        local cardtype = useEffect.cardtype
                        local cardtypenew = useEffect.cardtypenew
                        local hasLockedCard = false
                        if quality then
                            for _, sq in pairs(quality) do
                                if cardtype then
                                    for _, t in pairs(cardtype) do
                                        if AdventureDataProxy.Instance:HasLockedCard(sq, t) then
                                            hasLockedCard = true
                                            break
                                        end
                                    end
                                end
                                if cardtypenew then
                                    for _, t in pairs(cardtypenew) do
                                        if AdventureDataProxy.Instance:HasLockedCard(sq, nil, t) then
                                            hasLockedCard = true
                                            break
                                        end
                                    end
                                end
                            end
                        end
                        if hasLockedCard then
                            FunctionItemFunc.DoUseItem(data, target, count)
                        elseif useItem.UsingSys then
                            local apology = useEffect.apology
                            MsgManager.ConfirmMsgByID(useItem.UsingSys,
                                function()
                                    FunctionItemFunc.DoUseItem(data, target, count)
                                end,
                                nil, nil, apology)
                        else
                            FunctionItemFunc.DoUseItem(data, target, count)
                        end
                        return
                    end
                else
                    if useEffect.type == "lottery" then
                        if useEffect.method == "bag" then
                            local c = LotteryProxy.Instance:GetLotteryBuyCnt()
                            if not count then
                                count = 1
                            end
                            ServiceItemProxy.Instance:CallLotteryCmd(nil, nil, nil, true, nil, nil,
                                LotteryType.Head, count, nil, nil, data.id, c)
                        elseif type(useItem.UsingSys) == "number" then
                            local viewdata = {
                                viewname = "UseLotteryItemPopUp",
                                itemdata = data,
                                count = count,
                                sysMsgId = useItem.UsingSys,
                                rarity = useEffect.rarity
                            }
                            GameFacade.Instance:sendNotification(UIEvent.ShowUI, viewdata)
                        else
                            FunctionItemFunc.DoUseItem(data, target, count)
                        end
                        return
                    end
                    if useEffect.type == "redeemCode" then
                        FunctionSecurity.Me():RedeemCode(function()
                            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                                { view = PanelConfig.RedeemCodeView, viewdata = { id = sdata.id } })
                        end)
                        return
                    end
                    if useEffect.type == "marriageproposal" then
                        if target ~= nil and FriendProxy.Instance:IsInBlacklist(target.id) then
                            MsgManager.ShowMsgByIDTable(464)
                            return
                        end
                    else
                        if useEffect.type == "tower" then
                            if not FunctionUnLockFunc.Me():CheckCanOpen(26) then
                                MsgManager.ShowMsgByID(56)
                                return false
                            end
                            local min = useEffect.min
                            local max = useEffect.max
                            local effectlayers = ""
                            local endlessTowerProxy = EndlessTowerProxy.Instance
                            local allWeekChallenged = true
                            local allHistoryNoChallenged = true
                            local allHistoryAllChallenged = true
                            for i = min, max do
                                local hasChallenged = endlessTowerProxy:IsCurLayerHasChallenged(i)
                                if hasChallenged then
                                    allHistoryNoChallenged = false
                                    local mylayerInfo = endlessTowerProxy:GetMyLayersInfo(i)
                                    if mylayerInfo == nil or not mylayerInfo.rewarded then
                                        allWeekChallenged = false
                                        if effectlayers == "" then
                                            effectlayers = tostring(i)
                                        else
                                            effectlayers = effectlayers .. "," .. i
                                        end
                                    end
                                else
                                    allHistoryAllChallenged = false
                                end
                            end
                            if useEffect.check and useEffect.check == 1 and allHistoryNoChallenged then
                                MsgManager.ShowMsgByID(59)
                                return false
                            end
                            if useEffect.check and useEffect.check == 1 and allWeekChallenged then
                                MsgManager.ShowMsgByID(57)
                                return false
                            end
                            if useEffect.check
                                and useEffect.check == 1
                                and not allHistoryAllChallenged then
                                MsgManager.ShowMsgByID(130)
                                return false
                            end
                            if useEffect.check
                                and useEffect.check == 2
                                and not endlessTowerProxy:IsCurLayerHasChallenged(100) then
                                MsgManager.ShowMsgByID(130)
                                return false
                            end
                            if not useEffect.check or useEffect.check ~= 2 then
                                MsgManager.ConfirmMsgByID(65,
                                    function()
                                        ServiceItemProxy.Instance:CallItemUse(data, nil, count)
                                    end,
                                    nil, nil, effectlayers)
                            else
                                MsgManager.ConfirmMsgByID(68,
                                    function()
                                        ServiceItemProxy.Instance:CallItemUse(data, nil, count)
                                    end,
                                    nil, nil)
                            end
                            return true
                        end
                        if useEffect.type == "loveletter" then
                            local pTarget = Game.Myself:GetLockTarget()
                            local pGuild = nil
                            if pTarget then
                                pGuild = pTarget.data.id
                            end
                            StarProxy.Instance:CacheData(data, pTarget)
                            ServiceNUserProxy.Instance:CallCheckRelationUserCmd(pGuild,
                                SocialManager.PbRelation.Friend)
                            return
                        end
                        if useEffect.type == "addhandnpc" then
                            local isholding = Game.Myself:IsPlayingHoldAction()
                                or Game.Myself:IsPlayingHoldMoveAction()
                            helplog("isholding:", isholding)
                            if isholding then
                                MsgManager.ShowMsgByID(933)
                                return
                            end
                            FunctionItemFunc.DoUseItem(data, target, count)
                            return
                        end
                        if useEffect.type == "addresist" then
                            local confirmMsg = useItem.UsingSys
                            local dailyData = QuestProxy.Instance:getDailyQuestData(SceneQuest_pb.EOTHERDATA_DAILY)
                            if not dailyData then
                                FunctionItemFunc.DoUseItem(data, target, count)
                                return
                            end
                            local pcount = dailyData.param1
                            local pcurCount = dailyData.param2
                            if not pcount or not pcurCount then
                                FunctionItemFunc.DoUseItem(data, target, count)
                                return
                            end
                            local leftCount = pcount - pcurCount
                            if 6 <= leftCount then
                                MsgManager.ShowMsgByIDTable(26017)
                                return
                            end
                            if 4 < leftCount then
                                MsgManager.ConfirmMsgByID(confirmMsg,
                                    function()
                                        FunctionItemFunc.DoUseItem(data, target, count)
                                    end,
                                    nil, nil, leftCount)
                                return
                            end
                            FunctionItemFunc.DoUseItem(data, target, count)
                            return
                        end
                        if useEffect.type == "addtutorbattletime" then
                            BattleTimeDataProxy.QueryBattleTimelenUserCmd()
                            BagProxy.Instance:SaveBattleTimeItem(data, count)
                            BagProxy.Instance.callBattletime = true
                            return
                        end
                        if useEffect.type == "addbaseexp" then
                            if not count then
                                count = 1
                            end
                            local tempExpNeed = MyselfProxy.Instance:GetTotalNeedBaseExp()
                            local speedUpRatio2 = MyselfProxy.Instance:GetSpeedUpRatioByWhereAndType(4,
                                1)
                            local rawUseEffectNum = (speedUpRatio2 / 100 + 1) * useEffect.num
                            if tempExpNeed < rawUseEffectNum * count then
                                MsgManager.ConfirmMsgByID(3399,
                                    function()
                                        FunctionItemFunc.DoUseItem(data, target, count)
                                    end)
                                return
                            end
                            FunctionItemFunc.DoUseItem(data, target, count)
                            return
                        elseif useEffect.type == "addjobexp" then
                            if not count then
                                count = 1
                            end
                            local str = "GetTotalNeedJobExp"
                            local Instance = MyselfProxy.Instance
                            local tempJobExpNeed = Instance[str](Instance)
                            local speedUpRatio2 = MyselfProxy.Instance:GetSpeedUpRatioByWhereAndType(4,
                                2)
                            local rawUseEffectNum = (speedUpRatio2 / 100 + 1) * useEffect.num
                            if tempJobExpNeed < rawUseEffectNum * count then
                                MsgManager.ConfirmMsgByID(3399,
                                    function()
                                        FunctionItemFunc.DoUseItem(data, target, count)
                                    end)
                                return
                            end
                            FunctionItemFunc.DoUseItem(data, target, count)
                            return
                        elseif useEffect.type == "reward" then
                            if not count then
                                count = 1
                            end
                            local items = ItemUtil.GetRewardItemIdsByTeamId(useEffect.id)
                            for _, item in pairs(items) do
                                if item.id == 300 then
                                    local tempExpNeed = MyselfProxy.Instance:GetTotalNeedBaseExp()
                                    local speedUpRatio2 = MyselfProxy.Instance:GetSpeedUpRatioByWhereAndType(4,
                                        1)
                                    local rawItemNum2 = (speedUpRatio2 / 100 + 1) * item.num
                                    if tempExpNeed < rawItemNum2 * count then
                                        MsgManager.ConfirmMsgByID(3399,
                                            function()
                                                FunctionItemFunc.DoUseItem(data, target, count)
                                            end)
                                        return
                                    end
                                    FunctionItemFunc.DoUseItem(data, target, count)
                                    return
                                elseif item.id == 400 then
                                    local str = "GetTotalNeedJobExp"
                                    local Instance = MyselfProxy.Instance
                                    local tempJobExpNeed = Instance[str](Instance)
                                    local speedUpRatio2 = MyselfProxy.Instance:GetSpeedUpRatioByWhereAndType(4,
                                        2)
                                    local rawItemNum2 = (speedUpRatio2 / 100 + 1) * item.num
                                    if tempJobExpNeed < rawItemNum2 * count then
                                        MsgManager.ConfirmMsgByID(3399,
                                            function()
                                                FunctionItemFunc.DoUseItem(data, target, count)
                                            end)
                                        return
                                    end
                                    FunctionItemFunc.DoUseItem(data, target, count)
                                    return
                                elseif item.id == 12904 then
                                    local value = Game.Myself.data.userdata:Get(UDEnum.NIGHTMARE)
                                    local limit = GameConfig.Nightmare.NightmareMax or 15000
                                    if limit < item.num * count + value then
                                        MsgManager.ConfirmMsgByID(3399,
                                            function()
                                                FunctionItemFunc.DoUseItem(data, target, count)
                                            end)
                                        return
                                    end
                                    FunctionItemFunc.DoUseItem(data, target, count)
                                    return
                                end
                            end
                        else
                            if useEffect.type == "deathfalvor" then
                                if useEffect.method ~= "addexp" then
                                    FunctionItemFunc.DoUseItem(data, target, count)
                                    return
                                end
                                if not FunctionUnLockFunc.Me():CheckCanOpen(451) then
                                    MsgManager.ShowMsgByID(40301)
                                    return
                                end
                                local deadCoin = Game.Myself.data.userdata:Get(UDEnum.DEADCOIN)
                                if GameConfig.Dead.max_deadcoin <= deadCoin then
                                    MsgManager.ShowMsgByID(40303)
                                    return
                                end
                                local exp = useEffect.dead_exp
                                if deadCoin + exp >= GameConfig.Dead.max_deadcoin then
                                    MsgManager.ConfirmMsgByID(40304,
                                        function()
                                            FunctionItemFunc.DoUseItem(data, target, count)
                                        end)
                                    return
                                end
                                FunctionItemFunc.DoUseItem(data, target, count)
                                return
                            end
                            if useEffect.type == "selectreward" then
                                local str = "sendNotification"
                                local Instance = GameFacade.Instance
                                Instance[str](Instance, UIEvent.JumpPanel,
                                    {
                                        view = PanelConfig.OptionalGiftRewardView,
                                        viewdata = { gift = sdata.id, reward = useEffect.item }
                                    })
                                return
                            end
                            if useEffect.type == "headwear_box" then
                                local str = "sendNotification"
                                local Instance = GameFacade.Instance
                                Instance[str](Instance, UIEvent.JumpPanel,
                                    {
                                        view = PanelConfig.SingleGiftRewardView,
                                        viewdata = { gift = sdata.id }
                                    })
                                return
                            end
                            if ItemUtil.GetMonthCardPickMonth(useEffect, sdata.id) then
                                local pickMonth = ItemUtil.GetMonthCardPickMonth(useEffect, sdata.id)
                                if #ItemUtil.GetMonthCardPickItems(pickMonth) <= 0 then
                                    redlog("往期月卡解锁券没有可选月卡, itemid:", sdata.id, "month:",
                                        pickMonth)
                                    return
                                end
                                local str = "sendNotification"
                                local Instance = GameFacade.Instance
                                Instance[str](Instance, UIEvent.JumpPanel,
                                    {
                                        view = PanelConfig.SingleGiftRewardView,
                                        viewdata = { gift = sdata.id }
                                    })
                                return
                            elseif useEffect.type == "recommendreward" then
                                if not useEffect.classlimit or useEffect.classlimit ~= 1 then
                                    local str = "sendNotification"
                                    local Instance = GameFacade.Instance
                                    Instance[str](Instance, UIEvent.JumpPanel,
                                        {
                                            view = PanelConfig.RecommendRewardView,
                                            viewdata = {
                                                gift = sdata.id,
                                                reward = useEffect.item,
                                                useCount = count
                                            }
                                        })
                                elseif ProfessionProxy.GetJobDepth() < 2 then
                                    MsgManager.ShowMsgByID(43155)
                                else
                                    local str = "sendNotification"
                                    local Instance = GameFacade.Instance
                                    Instance[str](Instance, UIEvent.JumpPanel,
                                        {
                                            view = PanelConfig.RecommendRewardView,
                                            viewdata = {
                                                gift = sdata.id,
                                                reward = useEffect.item,
                                                useCount = count
                                            }
                                        })
                                end
                                return
                            elseif useEffect.type == "signin" then
                                local str = "GetNowConfigData"
                                local Instance = ActivitySignInProxy.Instance
                                local nowCfg = Instance[str](Instance)
                                if not nowCfg then
                                    return
                                end
                                if ActivitySignInProxy.Instance.signedCount >= nowCfg.SignInMax then
                                    MsgManager.ShowMsgByID(40546)
                                    return
                                end
                                if not ActivitySignInProxy.Instance.isTodaySigned then
                                    MsgManager.ShowMsgByID(40547)
                                    return
                                end
                            else
                                if useEffect.type == "openurl" then
                                    if useEffect.url then
                                        ApplicationInfo.OpenUrl(useEffect.url)
                                    end
                                    return
                                end
                                if useEffect.type == "client_transport" then
                                    local str = "mapid"
                                    local str2 = "GetCurMapID"
                                    local Instance = SceneProxy.Instance
                                    _ENV[str] = Instance[str2](Instance)
                                    local value
                                    if not data or value:CheckMapLimit(mapid) then
                                        local str3 = "sendNotification"
                                        local Instance2 = GameFacade.Instance
                                        Instance2[str3](Instance2, UIEvent.JumpPanel,
                                            { view = PanelConfig.TeleportToyPopUp, viewdata = data })
                                        return
                                    end
                                    MsgManager.ShowMsgByID(40700)
                                    return
                                end
                                if useEffect.type == "randpos" then
                                    local str = "ConfirmUseItem_RandPos"
                                    local Myself = Game.Myself
                                    Myself[str](Myself,
                                        function()
                                            FunctionItemFunc.DoUseItem(data, target, count)
                                        end)
                                    return
                                end
                                if useEffect.type == "summon" and useEffect.edit_dialog then
                                    local str = "sendNotification"
                                    local Instance = GameFacade.Instance
                                    Instance[str](Instance, UIEvent.JumpPanel,
                                        {
                                            view = PanelConfig.NPCHeadMsgInputView,
                                            viewdata = {
                                                data = data,
                                                msgType = 2,
                                                npcdata = useEffect.id
                                            }
                                        })
                                    return
                                end
                                if useEffect.type == "addexpraidreward" then
                                    local str = "sendNotification"
                                    local Instance = GameFacade.Instance
                                    Instance[str](Instance, UIEvent.CloseUI, UIViewType.TipLayer)
                                    local str2 = "sendNotification"
                                    local Instance2 = GameFacade.Instance
                                    Instance2[str2](Instance2, UIEvent.JumpPanel,
                                        {
                                            view = PanelConfig.ExpRaidQuickFinishChooseView,
                                            viewdata = data
                                        })
                                    return
                                end
                                if useEffect.type == "musical_harp" then
                                    local str = "sendNotification"
                                    local Instance = GameFacade.Instance
                                    Instance[str](Instance, UIEvent.JumpPanel,
                                        { view = PanelConfig.HarpView })
                                    return
                                end
                                if useEffect.type == "pray_level_up" then
                                    local function func()
                                        FunctionItemFunc.DoUseItem(data, target, count)
                                    end

                                    local limitLv = useEffect.up_limit
                                    local toLv = 0
                                    if limitLv == nil then
                                        toLv = useEffect.to_level
                                        local b = true
                                        for _, prayId in pairs(useEffect.pray_id) do
                                            if b then
                                                local str = "CheckGoddessPrayReachedLevel"
                                                local Instance = GuildPrayProxy.Instance
                                                b = Instance[str](Instance, prayId, toLv)
                                            end
                                        end
                                        if b then
                                            MsgManager.ConfirmMsgByID(41200, func)
                                        else
                                            func()
                                        end
                                    else
                                        toLv = useEffect.up_level == nil and 0 or useEffect.up_level
                                        local checkRetList = {}
                                        local msgTxt = ""
                                        for _, prayId in pairs(useEffect.pray_id) do
                                            local str = "TryGoddessPrayAddLevel"
                                            local Instance = GuildPrayProxy.Instance
                                            local ret = Instance[str](Instance, prayId, toLv,
                                                limitLv)
                                            table.insert(checkRetList, ret)
                                            if ret.msg ~= nil then
                                                msgTxt = msgTxt
                                                    .. string.format(ZhString.ItemTip_CHBracket,
                                                        ret.msg .. ZhString.GPrayTypeCell_Pray)
                                            end
                                        end
                                        local b = true
                                        for _, v in ipairs(checkRetList) do
                                            if b then
                                                b = v.flag
                                            end
                                        end
                                        if b then
                                            MsgManager.ConfirmMsgByID(41200, func)
                                        elseif msgTxt == "" or msgTxt == nil then
                                            func()
                                        else
                                            MsgManager.ConfirmMsgByID(41236, func, nil, nil, msgTxt)
                                        end
                                    end
                                    return
                                elseif useEffect.type == "quest" then
                                    if useEffect.action == "complete" then
                                        MsgManager.ConfirmMsgByID(28092,
                                            function()
                                                FunctionItemFunc.DoUseItem(data, target, count)
                                            end,
                                            nil, nil)
                                        return
                                    end
                                elseif useEffect.type == "play_plot" then
                                    if useEffect.id then
                                        local str = "Start_PQTLP"
                                        local PlotStoryManager = Game.PlotStoryManager
                                        PlotStoryManager[str](PlotStoryManager, useEffect.id, nil,
                                            nil, nil, false, nil, nil, false)
                                    end
                                    return
                                elseif useEffect.type == "lovechallenge" then
                                    xdlog("爱情挑战道具")
                                    local targetCreature = Game.Myself:GetLockTarget()
                                    if not targetCreature then
                                        MsgManager.ShowMsgByID(710)
                                        return
                                    end
                                    local creatureType = targetCreature:GetCreatureType()
                                    if Creature_Type.Player == creatureType then
                                        xdlog("是人类目标", targetCreature.data.id,
                                            Game.Myself.data:GetName())
                                        local str = "CallInviterSendLoveConfessionMessCCmd"
                                        local Instance = ServiceMessCCmdProxy.Instance
                                        Instance[str](Instance, targetCreature.data.id,
                                            Game.Myself.data:GetName())
                                        local str2 = "SetTargetPlayerData"
                                        local Instance2 = MiniGameProxy.Instance
                                        Instance2[str2](Instance2, targetCreature)
                                    end
                                elseif useEffect.type == "buy_exp_item" then
                                    local myPro2 = MyselfProxy.Instance:GetMyProfession()
                                    local str = "RoleLevel"
                                    local Instance = MyselfProxy.Instance
                                    local baseLv = Instance[str](Instance)
                                    local maxBaseLv = Game.Myself.data.userdata:Get(UDEnum.ROLELEVEL_MAX)
                                    local jobLv = MyselfProxy.Instance:JobLevel()
                                    local str2 = "CurMaxJobLevel"
                                    local Instance2 = MyselfProxy.Instance
                                    local maxJobLv = Instance2[str2](Instance2)
                                    local isHero = ProfessionProxy.IsHero(myPro2)
                                    local str3 = "IsProfessionSpeedUp"
                                    local Instance3 = MyselfProxy.Instance
                                    if Instance3[str3](Instance3, myPro2) then
                                        MsgManager.ShowMsgByID(43051)
                                    elseif 1 < ProfessionProxy.GetJobDepth(myPro2)
                                        or isHero
                                        or ProfessionProxy.IsDoramRace(myPro2) then
                                        if jobLv < maxJobLv then
                                            local msgid = nil
                                            local str4 = "GetMyProfessionName"
                                            local Instance4 = MyselfProxy.Instance
                                            local proName = Instance4[str4](Instance4)
                                            local branchName = ""
                                            local typeBranchNameIdMap = GameConfig.NewClassEquip.typeBranchNameIdMap
                                            local typeBranch = nil
                                            typeBranch = myPro2 == 150 and 81
                                                or ProfessionProxy.GetTypeBranchFromProf(myPro2)
                                            local classId = typeBranchNameIdMap[typeBranch]
                                            if classId then
                                                local GetProfessionName = ProfessionProxy.GetProfessionName
                                                local value = classId
                                                local str5 = "GetMySex"
                                                local Instance5 = MyselfProxy.Instance
                                                local className = GetProfessionName(value,
                                                    Instance5[str5](Instance5))
                                                branchName = className
                                                    .. ZhString.ItemTip_ProSeriesPrefix
                                            end
                                            local params = {}
                                            if baseLv < maxBaseLv then
                                                params[1] = GameConfig.SpeedUp.base.buy_item_per
                                                    .. "%"
                                                local str5 = "IsItemBaseSpeedUpWorked"
                                                local Instance5 = MyselfProxy.Instance
                                                params[2] = Instance5[str5](Instance5)
                                                    and ZhString.TypeBranchSpeedUP_Worked
                                                    or ""
                                                params[3] = proName
                                                if isHero then
                                                    msgid = 43050
                                                    params[4] = proName
                                                else
                                                    msgid = 43049
                                                    params[4] = branchName
                                                end
                                                params[5] = GameConfig.SpeedUp.job.buy_item_per
                                                    .. "%"
                                            else
                                                params[1] = proName
                                                if isHero then
                                                    msgid = 43047
                                                    params[2] = proName
                                                else
                                                    msgid = 43046
                                                    params[2] = branchName
                                                end
                                                params[3] = GameConfig.SpeedUp.job.buy_item_per
                                                    .. "%"
                                            end
                                            MsgManager.ConfirmMsgByID(msgid,
                                                function()
                                                    ServiceItemProxy.Instance:CallItemUse(data)
                                                end,
                                                nil, nil, unpack(params))
                                        elseif baseLv < maxBaseLv then
                                            local param = GameConfig.SpeedUp.base.buy_item_per
                                                .. "%"
                                            MsgManager.ConfirmMsgByID(43048,
                                                function()
                                                    ServiceItemProxy.Instance:CallItemUse(data)
                                                end,
                                                nil, nil, param)
                                        else
                                            MsgManager.ShowMsgByID(43045)
                                        end
                                    elseif myPro2 == 1 then
                                        MsgManager.ShowMsgByID(43052)
                                    else
                                        local str4 = "sendNotification"
                                        local Instance4 = GameFacade.Instance
                                        Instance4[str4](Instance4, UIEvent.JumpPanel,
                                            {
                                                view = PanelConfig.TypeBranchSpeedUpView,
                                                viewdata = { pro = myPro2, item = data }
                                            })
                                    end
                                    return
                                elseif useEffect.type == "multi_gm" then
                                    if sdata.id == 12946 or sdata.id == 12983 then
                                        if not count then
                                            count = 1
                                        end
                                        local subEffects = useEffect.effect
                                        if subEffects then
                                            local tempExpNeed, rawItemNum2
                                            for _, sub in pairs(subEffects) do
                                                local items = ItemUtil.GetRewardItemIdsByTeamId(sub.id)
                                                for _, item in pairs(items) do
                                                    if item.id == 300
                                                        and tempExpNeed < rawItemNum2 * count then
                                                        MsgManager.ConfirmMsgByID(3399,
                                                            function()
                                                                FunctionItemFunc.DoUseItem(data,
                                                                    target, count)
                                                            end)
                                                        return
                                                    end
                                                    if item.id ~= 400 then
                                                        FunctionItemFunc.DoUseItem(data, target,
                                                            count)
                                                        return
                                                    end
                                                    local str = "GetTotalNeedJobExp"
                                                    local Instance = MyselfProxy.Instance
                                                    local tempJobExpNeed = Instance[str](Instance)
                                                    speedUpRatio = MyselfProxy.Instance:GetSpeedUpRatioByWhereAndType(4,
                                                        2)
                                                    rawItemNum = (speedUpRatio / 100 + 1) * item.num
                                                    if tempJobExpNeed < rawItemNum * count then
                                                        MsgManager.ConfirmMsgByID(3399,
                                                            function()
                                                                FunctionItemFunc.DoUseItem(data,
                                                                    target, count)
                                                            end)
                                                        return
                                                    end
                                                    FunctionItemFunc.DoUseItem(data, target, count)
                                                    return
                                                end
                                            end
                                        end
                                    end
                                else
                                    if useEffect.type == "class_true_book" then
                                        FunctionItemFunc.TryUseClassTrueBook(data, target, count)
                                        return
                                    end
                                    if useEffect.type == "add_portrait_frame"
                                        or useEffect.type == "add_background"
                                        or useEffect.type == "add_chat_frame"
                                        or useEffect.type == "add_portrait" then
                                        local checkList = nil
                                        if useEffect.type == "add_portrait_frame" then
                                            local str = "GetFrameList"
                                            local Instance = ChangeHeadProxy.Instance
                                            checkList = Instance[str](Instance)
                                        elseif useEffect.type == "add_background" then
                                            local str = "GetBackgroundList"
                                            local Instance = ChangeHeadProxy.Instance
                                            checkList = Instance[str](Instance)
                                        elseif useEffect.type == "add_chat_frame" then
                                            local str = "GetChatframeList"
                                            local Instance = ChangeHeadProxy.Instance
                                            checkList = Instance[str](Instance)
                                        elseif useEffect.type == "add_portrait" then
                                            local str = "GetPortraitList"
                                            local Instance = ChangeHeadProxy.Instance
                                            checkList = Instance[str](Instance)
                                        end
                                        if not checkList
                                            or not TableUtility.ArrayFindByPredicate(checkList,
                                                function(v, args)
                                                    return v.id == args
                                                end,
                                                useItem.UseEffect.id) then
                                            FunctionItemFunc.DoUseItem(data, target, count)
                                        else
                                            local isTimeLimit = useItem.UseEffect.valid_date ~= nil
                                                or useItem.UseEffect.triple_pvp_time ~= nil
                                            if isTimeLimit then
                                                MsgManager.ConfirmMsgByID(43591,
                                                    function()
                                                        FunctionItemFunc.DoUseItem(data, target,
                                                            count)
                                                    end,
                                                    nil, nil)
                                            else
                                                FunctionItemFunc.DoUseItem(data, target, count)
                                            end
                                        end
                                        return
                                    end
                                end
                            end
                        end
                    end
                end
            end
            if type(useItem.UsingSys) == "number" then
                MsgManager.ConfirmMsgByID(useItem.UsingSys,
                    function()
                        FunctionItemFunc.DoUseItem(data, target, count)
                    end,
                    nil, nil)
            else
                FunctionItemFunc.DoUseItem(data, target, count)
            end
        elseif DungeonProxy.GetRoguelikeItemMaxLevel(sdata.id) == 1 then
            FunctionItemFunc.DoUseItem(data, target, count)
        else
            errorLog(string.format("Item:%s not Config in Table_UseItem", sdata.id))
            local str = "CallItemUse"
            local Instance = ServiceItemProxy.Instance
            Instance[str](Instance, data)
        end
        return
    end
    local canuse
    if sdata.id == 5800 and useMode == 92 and not canuse then
        MsgManager.ShowMsgByID(3605)
        return
    end
    if sdata.id == 5501 and ProfessionProxy.GetJobDepth() < 2 then
        MsgManager.ShowMsgByID(800)
        return
    end
    if not GameConfig.ShortcutFuncParam or not GameConfig.ShortcutFuncParam[sdata.id] then
        local Me = FuncShortCutFunc.Me()
        Me:CallByID(useMode, data.id, nil, nil, nil, data and data.cellCtl)
    else
        local Me = FuncShortCutFunc.Me()
        local CallByID = Me.CallByID
        local value = useMode
        local ShortcutFuncParam = GameConfig.ShortcutFuncParam[sdata.id]
        CallByID(Me, value, ShortcutFuncParam, nil, nil, nil, data and data.cellCtl)
    end
end

local mapid2, tipid = nil

function FunctionItemFunc.DoUseItem(data, target, count)
    if not data then
        redlog("DoUseItem data is nil")
        return
    end
    local sdata = data.staticData
    mapid2 = SceneProxy.Instance:GetCurMapID()
    if data:CheckMapLimit(mapid2) then
        local realTarget = target or Game.Myself:GetLockTarget()
        local itemTarget = data.staticData.ItemTarget
        local st = itemTarget.type
        local needShowTipBord = false
        if st ~= nil then
            if realTarget == nil then
                needShowTipBord = true
            else
                local creatureType = realTarget:GetCreatureType()
                if Creature_Type.Player ~= creatureType
                    or data:CanUseForTarget(ItemTarget_Type.Player) then
                    if Creature_Type.Npc == creatureType then
                        if realTarget.data:IsNpc()
                            and not realTarget.data:IsRobotNpc()
                            and not data:CanUseForTarget(ItemTarget_Type.Npc)
                            or realTarget.data:IsMonster()
                                and not realTarget.data:IsRobotNpc()
                                and not data:CanUseForTarget(ItemTarget_Type.Monster)
                            or realTarget.data:IsMonster()
                                and not realTarget.data:IsRobotNpc()
                                and not data:CanUseForTarget(ItemTarget_Type.Monster, nil,
                                    realTarget.data:GetDetailedType()) then
                            needShowTipBord = true
                        end
                    end
                else
                    needShowTipBord = true
                end
            end
        end
        if needShowTipBord then
            local useTipData = {}
            useTipData.type = QuickUseProxy.Type.Item
            useTipData.data = data
            GameFacade.Instance:sendNotification(ItemEvent.ItemUseTip, useTipData)
            GameFacade.Instance:sendNotification(UIEvent.CloseUI, UIViewType.NormalLayer)
            GameFacade.Instance:sendNotification(UIEvent.CloseUI, UIViewType.ChitchatLayer)
            return false
        end
        local inRange = true
        if itemTarget.range and realTarget ~= nil then
            local position = Game.Myself:GetPosition()
            local targetPos = realTarget:GetPosition()
            inRange = LuaVector3.Distance_Square(position, targetPos) <= itemTarget.range
                * itemTarget.range
        end
        if not inRange then
            Game.Myself:Client_AccessTarget(realTarget, data, nil, AccessCustomType.UseItem,
                itemTarget.range)
            return false
        end
        local useItem = Table_UseItem[sdata.id]
        if not useItem and Game.MapManager:IsPVEMode_Roguelike() then
            for _, d in pairs(Table_RoguelikeItem) do
                if d.ItemID == sdata.id then
                    useItem = d
                    break
                end
            end
        end
        if useItem and useItem.UseEffect then
            if useItem.UseInterval and data.CanIntervalUse and not data:CanIntervalUse() then
                MsgManager.ShowMsgByID(27030)
                return
            end
            local useEffectType = useItem.UseEffect.type
            if useEffectType == "client_useskill" then
                if sdata.id == 50001 then
                    FunctionSystem.WeakInterruptMyself()
                    FunctionSystem.InterruptMyselfAI()
                end
                local confirmMsg = 0
                if sdata.id == 50001 or sdata.id == 50002 then
                    local raidReward = MyselfProxy.Instance:getVarValueByType(Var_pb.EVARTYPE_HAS_USERRETURN_RAID_AWARD)
                        or 0
                    if 0 < raidReward then
                        confirmMsg = 42085
                    end
                end
                if 0 < confirmMsg then
                    MsgManager.ConfirmMsgByID(confirmMsg,
                        function()
                            FunctionSkill.Me():TryUseSkill(useItem.UseEffect.id, realTarget, true)
                            GameFacade.Instance:sendNotification(ItemEvent.ItemUse, useItem)
                        end,
                        nil)
                else
                    FunctionSkill.Me():TryUseSkill(useItem.UseEffect.id, realTarget, true)
                    GameFacade.Instance:sendNotification(ItemEvent.ItemUse, useItem)
                end
                return true
            elseif useEffectType == "catchpet" then
                local npcids = useItem.UseEffect.npcid
                local npcIsRight = false
                if realTarget then
                    for i = 1, #npcids do
                        if npcids[i] == realTarget.data.staticData.id then
                            npcIsRight = true
                            break
                        end
                    end
                end
                if not npcIsRight then
                    MsgManager.ShowMsgByID(711)
                    return false
                end
                local targetId = realTarget and realTarget.data.id
                ServiceItemProxy.Instance:CallItemUse(data, targetId, count)
                return true
            elseif useEffectType == "settowermaxlayer" then
                if FunctionUnLockFunc.Me():CheckCanOpen(26) then
                    MsgManager.ConfirmMsgByID(3403,
                        function()
                            ServiceItemProxy.Instance:CallItemUse(data, nil, count)
                        end,
                        nil, nil, data:GetName())
                    return true
                end
                MsgManager.ShowMsgByID(3400)
                return false
            elseif useEffectType == "random_effect" then
                local mySceneUI = Game.Myself:GetSceneUI()
                if not mySceneUI then
                    LogUtility.Warning("Cannot find SceneUI of myself when throwing the dice!!")
                    return false
                end
                local effectIndex = useItem.UseEffect.effectIndex or 1
                local effectConfig = GameConfig.UseItemRandomEffect
                    and GameConfig.UseItemRandomEffect[effectIndex]
                if not effectConfig or effectIndex == 1 then
                    local result = math.clamp(Game.Myself.data:GetRandom() % 6 + 1, 1, 6)
                    mySceneUI.roleTopUI:PlayTopSpine(ResourcePathHelper.SceneEmoji(EffectMap.Emoji.dice),
                        "animation" .. result, 1, 2, Game.Myself)
                else
                    local effectName = effectConfig.effect
                    local randomMax = effectConfig.max
                    if randomMax == 1 then
                        local assetRole = Game.Myself.assetRole
                        assetRole:PlayEffectOneShotOn(effectName, RoleDefines_EP.Top)
                    else
                        local result = math.clamp(Game.Myself.data:GetRandom() % randomMax + 1, 1,
                            randomMax)
                        mySceneUI.roleTopUI:PlayTopSpine(ResourcePathHelper.Public(effectName),
                            "animation" .. result, 1, 2, Game.Myself)
                    end
                end
            elseif useEffectType == "rand_select_reward" then
                if ItemUtil.GetMonthCardPickMonth(useItem.UseEffect, sdata.id) then
                    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                        { view = PanelConfig.SingleGiftRewardView, viewdata = { gift = sdata.id } })
                    return true
                end
                ServiceItemProxy.Instance:CallItemUse(data, nil, count, 0)
                return true
            elseif useEffectType == "show_local_npc_pos" then
                GameFacade.Instance:sendNotification(SceneUserEvent.ShowLocalNpcPos,
                    useItem.UseEffect.npcid)
            end
        end
        if DungeonProxy.Instance:CheckRoguelikeItemUsable(sdata.id) then
            DungeonProxy.RoguelikeUseItem(sdata.id, count)
            return true
        end
        if TwelvePvPProxy.Instance:CheckCanUseRaidItem(sdata.id) then
            ServiceFuBenCmdAutoProxy:CallTwelvePvpUseItemCmd(sdata.id, count)
            return true
        end
        local targetId = realTarget and realTarget.data.id
        ServiceItemProxy.Instance:CallItemUse(data, targetId, count)
        GameFacade.Instance:sendNotification(ItemEvent.ItemUse, useItem)
        return true
    end
    tipid = data:GetMapLimitTipID()
    if not tipid or tipid == 0 then
        MsgManager.ShowMsgByID(40700)
    else
        MsgManager.ShowMsgByID(tipid)
    end
end

function FunctionItemFunc.PickUpFromTempBag(data)
    if data and BagProxy.Instance:CheckItemCanPutIn(nil, data.staticData.id, nil, true) then
        ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_OFFTEMP, nil, data.id)
    end
end

function FunctionItemFunc.OpenBarrowBag(data)
    local myPro = Game.Myself.data.userdata:Get(UDEnum.PROFESSION)
    if data.equipInfo:CanUseByProfess(myPro) then
        GameFacade.Instance:sendNotification(PackageEvent.OpenBarrowBag)
        return
    else
        return
    end
end

function FunctionItemFunc.PutInBarrow(data, count)
    if not data:CanStorage(BagProxy.BagType.Barrow) then
        local sBagType = ZhString.ItemTip_BarrowStorage
        MsgManager.ShowMsgByIDTable(3807, sBagType)
        return
    end
    if count == 0 or count == nil then
        ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_PUTBARROW, nil, data.id, nil,
            data.num)
    else
        ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_PUTBARROW, nil, data.id, nil,
            count)
    end
end

function FunctionItemFunc.PutBackBarrow(data, count)
    if count == 0 or count == nil then
        ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_OFFBARROW, nil, data.id, nil,
            data.num)
    else
        ServiceItemProxy.Instance:CallEquip(SceneItem_pb.EEQUIPOPER_OFFBARROW, nil, data.id, nil,
            count)
    end
end

function FunctionItemFunc.Adventure(data)
    FunctionItemFunc.DoUseItem(data)
end

function FunctionItemFunc.PutFood_Public(data, count)
    ServiceSceneFoodProxy.Instance:CallPutFood(data.id, SceneFood_pb.EEATPOWR_ALL, count, false)
end

function FunctionItemFunc.PutFood_Team(data, count)
    ServiceSceneFoodProxy.Instance:CallPutFood(data.id, SceneFood_pb.EEATPOWR_TEAM, count, false)
end

function FunctionItemFunc.PutFood_Self(data, count)
    local foodList = FoodProxy.Instance:GetEatFoods()
    local currentEatFoodCount = #foodList
    local overrideNotice = LocalSaveProxy.Instance:GetFoodBuffOverrideNoticeShow()
    local level = Game.Myself.data.userdata:Get(UDEnum.TASTER_LV)
    local tasteLvInfo = Table_TasterLevel[level]
    local foodMaxCount = 3
    if tasteLvInfo then
        foodMaxCount = tasteLvInfo.AddBuffs
    end
    local item = BagProxy.Instance:GetItemByGuid(data.id)
    local itemId = item.staticData.id
    if not overrideNotice or not (foodMaxCount < currentEatFoodCount + count) or itemId == 551019 then
        ServiceSceneFoodProxy.Instance:CallPutFood(data.id, SceneFood_pb.EEATPOWR_SELF, count, false)
    else
        GameFacade.Instance:sendNotification(UIEvent.ShowUI,
            {
                viewname = "FoodOverridePopView",
                foodItemId = itemId,
                foodGuid = data.id,
                foodCount = count
            })
    end
end

function FunctionItemFunc.PutFood_Pet(data, count)
    ServiceSceneFoodProxy.Instance:CallPutFood(data.id, SceneFood_pb.EEATPOWR_SELF, count, true)
end

function FunctionItemFunc.QuickPetPackIn(data)
    if data == nil or data.petEggInfo == nil then
        return
    end
    local pcfg = Table_Pet[data.petEggInfo.petid]
    if pcfg == nil or pcfg.IsPvpPet == nil or pcfg.IsPvpPet == 0 then
        MsgManager.ShowMsgByIDTable(43710)
        return
    end
    local cap = GameConfig.Pet.quick_pack_capacity or 3
    local petBag = BagProxy.Instance and BagProxy.Instance.petBagData
    if not petBag or not (cap <= petBag:GetPetEggQuickPackUsedCount()) then
        ServiceScenePetProxy.Instance:CallQuickPackOperPetCmd(true, data.id)
        return
    end
    MsgManager.ShowMsgByIDTable(43709)
end

function FunctionItemFunc.CheckQuickPetPackIn(itemdata)
    if itemdata == nil or not itemdata:IsPetEgg() or itemdata.petEggInfo == nil then
        return ItemFuncState.InActive
    end
    local egg = itemdata.petEggInfo
    if egg:IsQuickPet() then
        return ItemFuncState.InActive
    end
    local pcfg = Table_Pet[egg.petid]
    if not pcfg then
        return ItemFuncState.Active
    end
    if pcfg.IsPvpPet == nil or pcfg.IsPvpPet == 0 then
        return ItemFuncState.Grey
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc.QuickPetPackOut(data)
    if Game.MapManager:IsPVPMode() then
        MsgManager.ShowMsgByID(43714)
        return
    end
    MsgManager.ConfirmMsgByID(43711,
        function()
            ServiceScenePetProxy.Instance:CallQuickPackOperPetCmd(false, data.id)
            EventManager.Me():PassEvent(PetEvent.CallbackPetConfirm, true)
        end)
    EventManager.Me():PassEvent(PetEvent.CallbackPetConfirm, false)
end

function FunctionItemFunc.CheckQuickPetPackOut(itemdata)
    if itemdata == nil or not itemdata:IsPetEgg() or itemdata.petEggInfo == nil then
        return ItemFuncState.InActive
    end
    local egg = itemdata.petEggInfo
    if egg:IsQuickPet() then
        return ItemFuncState.Active
    else
        return ItemFuncState.InActive
    end
end

function FunctionItemFunc.GetPetEggCD(data)
    if data == nil then
        return 0
    end
    local cdData, cdType = nil
    if data.cdGroup then
        cdData = CDProxy.Instance:GetItemGroupInCD(data.cdGroup)
        cdType = SceneUser2_pb.CD_TYPE_ITEMGROUP
    end
    if not cdData and data.staticData then
        cdData = CDProxy.Instance:GetItemInCD(data.staticData.id)
        cdType = SceneUser2_pb.CD_TYPE_ITEM
    end
    if not cdData then
        data:SetCdTime(0)
        return 0
    end
    local cd = 0
    if not cdData.time or not (0 < cdData.time) then
        cd = cdData:GetCd()
    else
        cd = math.max(0, (cdData.time - ServerTime.CurServerTime()) / 1000)
    end
    cdData.cd = cd
    if not (cd <= 0) then
        data:SetCdTime(cd)
        return cd
    end
    if cdType ~= SceneUser2_pb.CD_TYPE_ITEMGROUP or not data.cdGroup then
        if cdType == SceneUser2_pb.CD_TYPE_ITEM and data.staticData then
            CDProxy.Instance:RemoveItemCD(data.staticData.id)
        end
    else
        CDProxy.Instance:RemoveItemGroupCD(data.cdGroup)
    end
    data:SetCdTime(0)
    return 0
end

function FunctionItemFunc.CheckPetFight(data)
    if data == nil then
        return ItemFuncState.InActive
    end
    local eggInfo = data.petEggInfo
    if not eggInfo or StringUtil.IsEmpty(eggInfo.name) then
        return ItemFuncState.InActive
    end
    if eggInfo:IsFighting() then
        return ItemFuncState.InActive
    end
    if 0 < FunctionItemFunc.GetPetEggCD(data) then
        return ItemFuncState.Grey
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc.PetFight(itemdata)
    local egg = itemdata.petEggInfo
    if egg and not egg:IsQuickPet() and Game.MapManager:IsPVPMode() then
        MsgManager.ShowMsgByID(43713)
        return
    end
    ServiceScenePetProxy.Instance:CallEggHatchPetCmd(nil, itemdata.id,
        itemdata.petEggInfo and itemdata.petEggInfo.petid)
end

function FunctionItemFunc.CheckHatch(data)
    local isPetEgg = data:IsPetEgg()
    if not isPetEgg then
        return ItemFuncState.InActive
    end
    local eggInfo = data.petEggInfo
    if not eggInfo then
        return ItemFuncState.Active
    end
    if not StringUtil.IsEmpty(eggInfo.name) then
        return ItemFuncState.InActive
    end
    if eggInfo:IsFighting() then
        return ItemFuncState.InActive
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc.Hatch(data)
    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
        { view = PanelConfig.PetMakeNamePopUp, viewdata = { etype = 1, item = data } })
end

function FunctionItemFunc.CallbackPet(item_data)
    if BagProxy.Instance:CheckPetBagIsFull() then
        MsgManager.ShowMsgByID(43465)
        return
    end
    ServiceScenePetProxy.Instance:CallEggRestorePetCmd(nil, item_data.id)
end

function FunctionItemFunc.CheckCallbackPet(item_data)
    local eggInfo = item_data.petEggInfo
    if not eggInfo or not eggInfo:IsFighting() then
        return ItemFuncState.InActive
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc.CheckCouponUsable(itemData)
    if not itemData or not (0 < itemData.num) or not CouponProxy.Instance:IsValid(itemData) then
        return ItemFuncState.InActive
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc.CouponGoShopEvt(itemData)
    FunctionNewRecharge.Instance():OpenUI(PanelConfig.NewRecharge_TShop)
end

function FunctionItemFunc.CouponExchangeEvt(itemData, count)
    if itemData == nil or itemData.staticData == nil then
        return
    end
    count = math.max(1, math.min(tonumber(count) or 1, itemData.num or 1))
    local coinNum = CouponProxy.Instance:GetExchangeCoinNum(itemData.staticData.id, count)
    MsgManager.ConfirmMsgByID(43750,
        function()
            CouponProxy.Instance:ExchangeCoupon(itemData, count)
        end,
        nil, nil, count, itemData.staticData.NameZh, coinNum)
end

function FunctionItemFunc.Open_Letter(data)
    if not data:IsLoveLetter() then
        return
    end
    do
        local panel = StarProxy.Instance:GetPanelConfig(data.loveLetter.type)
        if panel ~= nil then
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                { view = panel, viewdata = data.loveLetter })
        end
    end
end

function FunctionItemFunc.Open_MarriageManual(data)
    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
        { view = PanelConfig.WeddingManualMainView, viewdata = data })
end

function FunctionItemFunc.Open_MarriageCertificate(data)
    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
        { view = PanelConfig.MarriageCertificate, viewdata = data })
end

function FunctionItemFunc.UnloadPetEquip(data)
    ServiceScenePetProxy.super.CallEquipOperPetCmd(self, ScenePet_pb.EPETEQUIPOPER_OFF)
end

function FunctionItemFunc.Send_WeddingDress(data)
    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
        { view = PanelConfig.WeddingDressSendView, viewdata = data.id })
end

function FunctionItemFunc.OpenRegistTicket(data)
    local codeData = data.CodeData
    local staticData = data.staticData
    if not staticData then
        helplog("服务器发来的数据是 null")
        return
    end
    local id = staticData.id
    local useData = Table_UseItem[id]
    if not useData then
        helplog("Table_UseItem 表里没配 请策划检查")
        return
    end
    local startTime = useData.UseStartTime
    local endTime = useData.UseEndTime
    local p = "(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)"
    local year, month, day, hour, min, sec = startTime:match(p)
    local startTs = os.time({
        day = day,
        month = month,
        year = year,
        hour = hour,
        min = min,
        sec = sec
    })
    year, month, day, hour, min, sec = endTime:match(p)
    local endTs = os.time({
        day = day,
        month = month,
        year = year,
        hour = hour,
        min = min,
        sec = sec
    })
    local server = ServerTime.CurServerTime() / 1000
    helplog("startTime:", startTime, "endTime:", endTime)
    helplog("currentTime:", os.date("%Y-%m-%d %H:%M:%S", server))
    if server < startTs or endTs < server then
        MsgManager.ShowMsgByIDTable(25316)
        return
    end
    if not codeData or not codeData.code or codeData.code == "" then
        ItemUtil.SetUseCodeCmd(data)
        ServiceItemProxy.Instance:CallUseCodItemCmd(data.id)
    else
        local functionSdk = ((FunctionLogin.Me())):getFunctionSdk()
        local url = ""
        if not functionSdk or not functionSdk:getToken() then
            url = ZhString.KFCShareURL_BeiFen
        else
            url = string.format(ZhString.KFCShareURL, Game.Myself.data.id, codeData.code,
                functionSdk:getToken())
        end
        ApplicationInfo.OpenUrl(url)
        helplog("kfc url:" .. url)
    end
end

local tipEquips = {}
local rv_Items = {}

function FunctionItemFunc.RecoverEquips(equipItems, confirmCall, cancelCall)
    if equipItems == nil then
        return false, _EmptyTable
    end
    local recoverNames = ""
    local recoverCost = 0
    TableUtility.ArrayClear(tipEquips)
    TableUtility.ArrayClear(rv_Items)
    for i = 1, #equipItems do
        local equipItem = equipItems[i]
        if equipItem.equipInfo.refinelv >= GameConfig.Item.material_max_refine then
            table.insert(tipEquips, equipItem)
        end
        local sCost, _card_needRv, _upgrade_needRv, _strength_needRv, _strength2_needRv, _enchant_needRv, _quench_needRv = EquipUtil.GetRecoverCost(equipItem,
            true, true, true, true, true, true, true)
        if _card_needRv == true
            or _upgrade_needRv == true
            or _strength_needRv == true
            or _strength2_needRv == true
            or _enchant_needRv == true
            or _quench_needRv == true then
            recoverCost = recoverCost + sCost
            recoverNames = recoverNames .. " " .. equipItem:GetName()
            table.insert(rv_Items, equipItem)
        end
    end
    if not (0 < #rv_Items) then
        return false, tipEquips
    end
    local confirmHandler
    if not NewRechargeProxy.Ins:AmIMonthlyVIP() then
        confirmHandler = function()
            local myRob = MyselfProxy.Instance:GetROB()
            if myRob < recoverCost then
                MsgManager.ShowMsgByIDTable(1)
                return
            end
            for i = 1, #rv_Items do
                local item = rv_Items[i]
                local cardids = {}
                local equipedCards = item.equipedCardInfo
                if equipedCards then
                    for j = 1, item.cardSlotNum do
                        if equipedCards[j] then
                            table.insert(cardids, equipedCards[j].id)
                        end
                    end
                end
                local equipInfo = item.equipInfo
                local hasenchant = item.enchantInfo and item.enchantInfo:HasAttri() or false
                local hasupgrade = 0 < equipInfo.equiplv
                local hasmemory = item:HasMemoryInfo()
                ServiceItemProxy.Instance:CallRestoreEquipItemCmd(item.id, false, cardids,
                    hasenchant, hasupgrade, false, nil, true, false, hasmemory)
                if confirmCall then
                    confirmCall()
                end
            end
        end
        MsgManager.DontAgainConfirmMsgByID(246, confirmHandler,
            function()
                if cancelCall then
                    cancelCall()
                end
            end,
            nil, recoverNames, recoverCost)
        return true, tipEquips
    end
    do
        local vip_cardRecoverCost = 0
        for i = 1, #equipItems do
            vip_cardRecoverCost = vip_cardRecoverCost
                + EquipUtil.GetRecoverCost(equipItems[i], true, false, false, false, false, true)
        end
        recoverCost = recoverCost - vip_cardRecoverCost
        confirmHandler = function()
            local myRob = MyselfProxy.Instance:GetROB()
            if myRob < recoverCost then
                MsgManager.ShowMsgByIDTable(1)
                return
            end
            for i = 1, #rv_Items do
                local item = rv_Items[i]
                local cardids = {}
                local equipedCards = item.equipedCardInfo
                if equipedCards then
                    for j = 1, item.cardSlotNum do
                        if equipedCards[j] then
                            table.insert(cardids, equipedCards[j].id)
                        end
                    end
                end
                local equipInfo = item.equipInfo
                local hasenchant = item.enchantInfo and item.enchantInfo:HasAttri() or false
                local hasupgrade = 0 < equipInfo.equiplv
                local hasmemory = item:HasMemoryInfo()
                ServiceItemProxy.Instance:CallRestoreEquipItemCmd(item.id, false, cardids,
                    hasenchant, hasupgrade, false, nil, true, false, hasmemory)
                if confirmCall then
                    confirmCall()
                end
            end
        end
        MsgManager.DontAgainConfirmMsgByID(246, confirmHandler,
            function()
                if cancelCall then
                    cancelCall()
                end
            end,
            nil, recoverNames, recoverCost)
    end
    return true, tipEquips
end

function FunctionItemFunc.EmbedGem()
    if GemProxy.CheckGemIsUnlocked(true) then
        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
            { view = PanelConfig.GemContainerView })
        return
    else
        return
    end
end

function FunctionItemFunc.AppraiseGem()
    if GemProxy.CheckGemIsUnlocked(true) then
        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
            { view = PanelConfig.GemContainerView, viewdata = { page = "GemAppraisePage" } })
        return
    else
        return
    end
end

function FunctionItemFunc.HomeCompose(data)
    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
        { view = PanelConfig.HomeTipPopUp, viewdata = data })
end

function FunctionItemFunc.HomeStoreIn(data, count)
    HomeManager.Me():TryPutHomeStore(data, count)
end

function FunctionItemFunc.HomeStoreOut(data, count)
    HomeManager.Me():TryPutOffHomeStore(data, count)
end

function FunctionItemFunc.ShowCoupleCode(data, count)
    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
        { view = PanelConfig.CouponCodeView, viewdata = data })
end

function FunctionItemFunc.UseSkillItem(data)
    FunctionItemFunc.ItemUseEvt(data)
end

function FunctionItemFunc.QuickMake(data)
    GameFacade.Instance:sendNotification(AdventureDataEvent.ClearExitEvent)
    FunctionNpcFunc.JumpPanel(PanelConfig.CommonCombineView,
        {
            npcdata = nil,
            index = 1,
            tabs = { PanelConfig.EquipMfrView },
            equipid = data.staticData.id,
            toggleSelfProfession = false,
            from_AdventureEquipComposeTip = data.staticData.id
        })
end

function FunctionItemFunc.TwentyOneDaysDevelop()

end

function FunctionItemFunc.PersonalArtifactIdentify(data, count)
    if not FunctionUnLockFunc.Me():CheckCanOpen(GameConfig.SystemOpen_MenuId.PersonalArtifactAttr) then
        MsgManager.ShowMsgByID(41404)
        return
    end
    if not count or count <= 0 then
        count = 1
    end
    local bagIns = BagProxy.Instance
    if bagIns:CheckBagIsFull(BagProxy.BagType.PersonalArtifact)
        or bagIns:CheckBagIsFull(BagProxy.BagType.PersonalArtifactFragment) then
        MsgManager.ShowMsgByID(41339)
        return
    end
    ServiceItemProxy.Instance:CallPersonalArtifactAppraisalItemCmd(data.staticData.id, count)
end

function FunctionItemFunc.PersonalArtifactPutIn(data, count)
    if not count or count <= 0 then
        return
    end
    GameFacade.Instance:sendNotification(PersonalArtifactDecomposeEvent.PutIn,
        { data = data, count = count })
end

function FunctionItemFunc.AutoHealing(data)
    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
        { view = PanelConfig.SetAutoHealingView })
end

function FunctionItemFunc.FateSelectGoto(data)
    FuncShortCutFunc.Me():CallByID(data.shortcutId)
end

function FunctionItemFunc.Strength(data)
    local packageEnter = BagProxy.Instance.packageEnter
    local packageViewTab = BagProxy.Instance.packageTab or 1
    GameFacade.Instance:sendNotification(UIEvent.ShowUI,
        { viewname = "EquipIntegrateView", viewdata = { itemdata = data, index = 1 } })
    if packageEnter then
        local function exitCallback()
            if packageViewTab then
                BagProxy.Instance:SetPackageViewTab(packageViewTab)
            end
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel, { view = PanelConfig.Bag })
        end

        EventManager.Me():PassEvent(UIEvent.ExitCallback, exitCallback)
    end
end

function FunctionItemFunc.MemoryInlayEvt(data)
    if data and data.memoryData then
        GameFacade.Instance:sendNotification(UIEvent.ShowUI,
            { viewname = "MemoryEquipPopUp", viewdata = { itemdata = data } })
    end
end

function FunctionItemFunc.MemoryUpgradeEvt(data)
    if data and data.memoryData then
        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
            {
                view = PanelConfig.EquipMemoryCombineView,
                viewdata = {
                    itemdata = data,
                    index = 1,
                    tabs = {
                        PanelConfig.EquipMemoryUpgradeView, PanelConfig.EquipMemoryAttrResetView,
                        PanelConfig.EquipMemoryDecomposeView, PanelConfig.EquipMemoryAdvanceView
                    }
                }
            })
    end
end

function FunctionItemFunc.UseAnonymousItem(data, count, cellCtrl)
    FunctionSecurity.Me():UseItem(function()
            FunctionItemFunc.TryUseItem(data, nil, count, cellCtl)
        end,
        { itemData = data })
end

function FunctionItemFunc.Train(data)
    local staticData = data.staticData
    local id = staticData.id
    if id == 45563 then
        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
            { view = PanelConfig.SnowCrownContainerView, viewdata = data })
    end
end

function FunctionItemFunc.TryUseClassTrueBook(data, target, count)
    local myPro = MyselfProxy.Instance:GetMyProfession()
    local myJobLv = Game.Myself.data.userdata:Get(UDEnum.JOBLEVEL)
    local destPro, destJobLv = nil
    if ProfessionProxy.IsHero(myPro) then
        destPro = myPro
        destJobLv = MyselfProxy.Instance:CurMaxJobLevel()
    else
        local depth = ProfessionProxy.GetJobDepth(myPro)
        if depth < 2 then
            MsgManager.FloatMsg(nil, ZhString.ItemFunc_ClassTrueBook_CannotUseTip)
            return
        end
        destPro = myPro
        while not (not Table_FastTransClass[destPro] or not Table_FastTransClass[destPro].dest_id) do
            destPro = Table_FastTransClass[destPro].dest_id
        end
        if destPro then
            destJobLv = Table_Class[destPro] and Table_Class[destPro].MaxJobLevel
        end
    end
    if not destPro or not destJobLv or destJobLv <= 0 then
        MsgManager.FloatMsg(nil, ZhString.ItemFunc_ClassTrueBook_CannotUseTip)
        return
    end
    if destPro ~= myPro or not (destJobLv <= myJobLv) then
        local proName = ProfessionProxy.GetProfessionName(destPro, MyselfProxy.Instance:GetMySex())
        MsgManager.ConfirmMsgWithCustomText(ZhString.ItemFunc_ClassTrueBook_Title,
            string.format(ZhString.ItemFunc_ClassTrueBook_ConfirmTip, proName),
            function()
                FunctionItemFunc.DoUseItem(data, target, count)
            end,
            nil, nil, ZhString.UniqueConfirmView_Confirm, ZhString.UniqueConfirmView_CanCel)
        return
    end
    MsgManager.FloatMsg(nil, ZhString.ItemFunc_ClassTrueBook_CannotUseTip)
end

function FunctionItemFunc:CheckFuncState(key, itemdata)
    if not key then
        return
    end
    if self.checkMap[key] then
        return self.checkMap[key](itemdata)
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc:SetLeftViewState(s)
    self.viewState = s
end

function FunctionItemFunc:GetLeftViewState()
    return self.viewState
end

function FunctionItemFunc.CheckApply(itemdata)
    local sData = itemdata and itemdata.staticData
    if not sData then
        return ItemFuncState.InActive
    end
    if BagProxy.Instance:CheckIsQuickBuffPackageItem(itemdata) then
        return ItemFuncState.Active
    end
    local typeData = Table_ItemType[sData.Type]
    if typeData and typeData.UseNumber then
        return ItemFuncState.Active
    end
    local access = GainWayTipProxy.Instance:GetItemAccessByItemId(sData.id)
    if access ~= nil then
        return ItemFuncState.InActive
    end
    if sData.UseMode or Table_UseItem[sData.id] then
        return ItemFuncState.Active
    end
    if DungeonProxy.GetRoguelikeItemMaxLevel(sData.id) == 1
        and DungeonProxy.Instance:CheckRoguelikeItemUsable(sData.id) then
        return ItemFuncState.Active
    end
    if nil == LotteryProxy.Instance:GetLotteryTypeByTicket(sData.id) then
        return ItemFuncState.InActive
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc.CheckUseEffectItem(itemdata)
    local sData = itemdata and itemdata.staticData
    if not sData or not Table_UseItem[sData.id] then
        return ItemFuncState.InActive
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc.CheckEquip(itemdata)
    if not itemdata or not itemdata:CanEquip() then
        return ItemFuncState.InActive
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc.CheckInlay(itemdata)
    if itemdata.cardInfo ~= nil then
        return ItemFuncState.Active
    end
    if itemdata and itemdata.cardSlotNum and 0 < itemdata.cardSlotNum then
        return ItemFuncState.Active
    end
    if not itemdata or not itemdata.GetMaxCardSlot or not (0 < itemdata:GetMaxCardSlot()) then
        return ItemFuncState.InActive
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc.CheckCombine(itemdata)
    local combineid = itemdata and itemdata.staticData.ComposeID
    local maxNum
    if not combineid or not (1 <= maxNum) then
        return ItemFuncState.InActive
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc.CheckMakePic(itemdata)
    local combineid = itemdata and itemdata.staticData.ComposeID
    if not combineid or combineid == nil or not Table_Compose[combineid] then
        return ItemFuncState.InActive
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc.CheckGotoUse(itemdata)
    local access = GainWayTipProxy.Instance:GetItemAccessByItemId(itemdata.staticData.id)
    if access == nil then
        return ItemFuncState.InActive
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc.CheckSend_WeddingDress(itemdata)
    if itemdata.sender_charid == nil then
        return ItemFuncState.Active
    else
        return ItemFuncState.InActive
    end
end

function FunctionItemFunc.CheckPutFoodPet(itemdata)
    local pet = PetProxy.Instance:GetMySceneNpet()
    if pet == nil then
        return ItemFuncState.InActive
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc.CheckPutFood(itemData)
    if Game.MapManager:IsPVPMode_TeamPws() then
        return ItemFuncState.InActive
    end
    if Game.MapManager:IsPvPMode_TeamTwelve() then
        return ItemFuncState.InActive
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc.CheckHomeCompose(itemData)
    local composeid = itemData.staticData.ComposeID
    if composeid == nil or Table_Compose[composeid] == nil then
        return ItemFuncState.InActive
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc.CheckBeVIP(item_data)
    if not item_data or not item_data.isVipReward or NewRechargeProxy.Ins:AmIMonthlyVIP() then
        return ItemFuncState.InActive
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc.CheckHomeStoreIn(itemData)
    if UIManagerProxy.Instance:HasUINode(PanelConfig.RepositoryView) then
        return ItemFuncState.Active
    else
        return ItemFuncState.InActive
    end
end

function FunctionItemFunc.CheckHomeStoreOut(itemData)
    if not UIManagerProxy.Instance:HasUINode(PanelConfig.RepositoryView) then
        return ItemFuncState.InActive
    end
    if not itemData.homeOwnerId
        or itemData.homeOwnerId == ((FunctionLogin.Me())):getLoginData().accid then
        return ItemFuncState.Active
    else
        return ItemFuncState.InActive
    end
end

function FunctionItemFunc.ExtractionActive(itemData)
    if itemData and itemData:IsExtraction() and not itemData:IsExtractionActive() then
        ServiceNUserProxy.Instance:CallExtractionActiveUserCmd(itemData.extractionInfo.gridid)
    end
end

function FunctionItemFunc.CheckExtractionActive(itemData)
    if not itemData or not itemData:IsExtraction() or itemData:IsExtractionActive() then
        return ItemFuncState.InActive
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc.ExtractionDeactive(itemData)
    if itemData and itemData:IsExtraction() and itemData:IsExtractionActive() then
        ServiceNUserProxy.Instance:CallExtractionActiveUserCmd(itemData.extractionInfo.gridid)
    end
end

function FunctionItemFunc.CheckExtractionDeactive(itemData)
    if not itemData or not itemData:IsExtraction() or not itemData:IsExtractionActive() then
        return ItemFuncState.InActive
    else
        return ItemFuncState.Active
    end
end

function FunctionItemFunc.BeVIP(itemData)
    FunctionNewRecharge.Instance():OpenUI(PanelConfig.NewRecharge_TCard)
end

function FunctionItemFunc.AdvancedCostEnchant(itemData)
    EnchantEquipUtil.Instance:SetCurrentEnchantId(nil)
    GameFacade.Instance:sendNotification(UIEvent.ShowUI,
        { viewname = "EquipIntegrateView", viewdata = { index = 5, lockedAdvanceCost = itemData } })
end

function FunctionItemFunc.CheckAdvancedCostEnchant(itemData)
    if FunctionUnLockFunc.Me():CheckCanOpen(73) then
        return ItemFuncState.Active
    else
        return ItemFuncState.InActive
    end
end

function FunctionItemFunc.CheckStrength(itemData)
    if not itemData then
        return ItemFuncState.InActive
    end
    local enterValid = false
    local equipInfo = itemData.equipInfo
    if not equipInfo then
        return ItemFuncState.InActive
    end
    if equipInfo:CanUpgrade() then
        return ItemFuncState.Active
    end
    if equipInfo:CanRefine() and FunctionUnLockFunc.Me():CheckCanOpen(4) then
        return ItemFuncState.Active
    end
    local maxSlotNum = itemData.GetMaxCardSlot and itemData:GetMaxCardSlot() or 0
    if 0 < maxSlotNum then
        return ItemFuncState.Active
    end
    if FunctionUnLockFunc.Me():CheckCanOpen(7) then
        return ItemFuncState.Active
    end
    if FunctionUnLockFunc.Me():CheckCanOpen(73) then
        return ItemFuncState.Active
    else
        return ItemFuncState.InActive
    end
end

function FunctionItemFunc.OpenVideo(itemData)
    local url = itemData.staticData.id
        and GameConfig.TwelvePvpVideo
        and GameConfig.TwelvePvpVideo[itemData.staticData.id]
    if url then
        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
            { view = PanelConfig.VideoPreview, viewdata = { url = url, hideInfo = true } })
        return
    end
    redlog("奖励预览视频未配置 ID ： ", itemData.staticData.id)
end

function FunctionItemFunc.CheckOpenVideo(itemData)
    if not itemData
        or not itemData.staticData
        or not GameConfig.TwelvePvpVideo[itemData.staticData.id] then
        return ItemFuncState.InActive
    else
        return ItemFuncState.Active
    end
end
