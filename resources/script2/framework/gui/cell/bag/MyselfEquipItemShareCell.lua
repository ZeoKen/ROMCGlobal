-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/MyselfEquipItemShareCell.txt

autoImport("BaseItemCell")
autoImport("ItemCardShareSmallCell")
MyselfEquipItemShareCell = class("MyselfEquipItemShareCell", BaseItemCell)
local MaxRefine = 15
local EquipType = GameConfig.EquipType
local equipPosCdCfg = GameConfig.EquipPosCD
local myselfIns = nil

function MyselfEquipItemShareCell:ctor(obj, index, isfashion, viceEquip)
    self.isViceEquip = viceEquip == true
    if not myselfIns then
        myselfIns = MyselfProxy.Instance
    end
    if index then
        self.index = index
    else
        LogUtility.Warning("index is nil while initializing MyselfEquipItemShareCell!")
    end
    MyselfEquipItemShareCell.super.ctor(self, obj)
    self.isfashion = isfashion or false
    if self.index then
        local spname = nil
        spname = (index == 5 or index == 6) and "bag_equip_6" or "bag_equip_" .. self.index
        self.symbol = self:FindComponent("Symbol", UISprite)
        IconManager:SetUIIcon(spname, self.symbol)
        self.symbol:MakePixelPerfect()
    end
    self.itemRoot = self:FindGO("ItemRoot")
    self.siteRoot = self:FindGO("SiteRoot")
    self.noEffect = self:FindGO("NoEffect")
    self.offForbid = self:FindGO("OffForbid")
    self.siteStrenthenLv = self:FindComponent("StrengthenLv", UILabel)
    self.siteStrenthenLv2 = self:FindComponent("StrengthenLv2", UILabel)
    self.forbidColdDown = self:FindComponent("ForbidColdDown", UISprite)
    self.extraInfo = self:FindGO("extraInfo")
    if self.isViceEquip then
        return
    end
    self.extraInfoLeft = self:FindGO("left", self.extraInfo)
    self.extraInfoRight = self:FindGO("right", self.extraInfo)
    if index < 7 then
        self:Show(self.extraInfoLeft)
        self:Hide(self.extraInfoRight)
    elseif index < 13 then
        self:Show(self.extraInfoRight)
        self:Hide(self.extraInfoLeft)
    else
        self:Hide(self.extraInfoLeft)
        self:Hide(self.extraInfoRight)
    end
end

function MyselfEquipItemShareCell:SetData(data)
    MyselfEquipItemShareCell.super.SetData(self, data)
    if self.isPureSite then
        return
    end
    self:UpdateMyselfInfo()
    if not data or not data.staticData then
        local isInStrengthView = StrengthProxy.Instance:IsPackageStrengthenShow()
        local lv = StrengthProxy.Instance:GetStrengthLvByPos(SceneItem_pb.ESTRENGTHTYPE_NORMAL,
            self.index)
        if lv == nil or lv == 0 or not isInStrengthView then
            self.siteStrenthenLv.text = ""
        else
            self.siteStrenthenLv.text = lv
        end
        if self.siteStrenthenLv2 then
            local lv2 = StrengthProxy.Instance:GetStrengthLvByPos(SceneItem_pb.ESTRENGTHTYPE_GUILD,
                self.index)
            if lv2 == nil or lv2 == 0 or not isInStrengthView then
                self.siteStrenthenLv2.text = ""
            else
                self.siteStrenthenLv2.text = lv2
            end
        end
        self:Show(self.symbol)
    else
        local equipType = data.equipInfo.equipData.EquipType
        local config = EquipType[equipType]
        if config then
            local site = config.site
            local isPosRight = false
            for k, v in pairs(site) do
                if v == data.index then
                    isPosRight = true
                end
            end
            if isPosRight == false and self.invalid then
                self:SetActive(self.invalid, true)
            end
        end
        if self.isfashion and not Slua.IsNull(self.noEffect) then
            self.noEffect:SetActive(not self:IsEffective())
        end
        if not data.equipInfo or not (0 < data.equipInfo.strengthlv) then
            self.siteStrenthenLv.text = ""
        else
            self.siteStrenthenLv.text = data.equipInfo.strengthlv
        end
        self:UpdateStrengthLevelByPlayer()
        self:UpdateRefineLevelByPlayer()
        self:Hide(self.symbol)
        if self.siteStrenthenLv2 then
            self.siteStrenthenLv2.text = ""
        end
    end
    self:UpdateEquipUpgradeTip()
    self:UpdateExtraInfo()
end

ItemTipInactiveColorStr = "[717782]"

function MyselfEquipItemShareCell:UpdateExtraInfo()
    if self.isViceEquip then
        return
    end
    local extra = nil
    local offset = 0
    if self.index < 7 then
        extra = self.extraInfoLeft
        offset = -35
    elseif self.index < 13 then
        extra = self.extraInfoRight
        offset = 35
    end
    if not extra then
        return
    end
    do
        local enchantInfo = self.data and self.data.enchantInfo
        local sb = LuaStringBuilder.CreateAsTable()
        local showFullAttr = self.data and self.data.showFullAttr or false
        local equipBuffUpSource = self.data and self.data.equipBuffUpSource or nil
        if enchantInfo then
            local combineEffects = enchantInfo:GetCombineEffects()
            local combineEffect, buffData, isWork = LuaStringBuilder.CreateAsTable()
            for i = 1, #combineEffects do
                combineEffect = combineEffects[i]
                buffData = combineEffect and combineEffect.buffData
                if buffData then
                    if 0 < sb:GetCount() then
                        sb:Append("\n")
                    end
                    isWork = combineEffect.isWork or showFullAttr
                    if not isWork
                        and equipBuffUpSource
                        and BlackSmithProxy.CheckShowRefineBuffUpLevel(self.data, equipBuffUpSource) then
                        local withLimitBuffUpLv, withoutLimitBuffUpLv = self.data:GetRefineBuffUpLevel(equipBuffUpSource)
                        isWork = EnchantInfo.CombineEffectWorkPredicate(combineEffect,
                            (BlackSmithProxy.CalculateBuffUpLevel(self.data.equipInfo.refinelv,
                                BlackSmithProxy.Instance:MaxRefineLevelByData(self.data.staticData),
                                withLimitBuffUpLv, withoutLimitBuffUpLv)))
                    end
                    if isWork then
                        sb:Append(OverSea.LangManager.Instance():GetLangByKey(buffData.BuffName))
                    else
                        sb:Append(OverSea.LangManager.Instance():GetLangByKey(buffData.BuffName))
                        sb:Append("(")
                        sb:Append(combineEffect.WorkTip)
                        sb:Append(")[-][/c]")
                    end
                end
            end
        end
        local showExtraInfo = false
        local lbl = self:FindGO("lbl", extra):GetComponent(UILabel)
        if 0 < sb:GetCount() then
            lbl.text = sb:ToString()
            showExtraInfo = true
        else
            lbl.text = ""
        end
        sb:Destroy()
        local cardSlotNum = self.data and self.data.cardSlotNum or 0
        if cardSlotNum and 0 < cardSlotNum then
            local equipCards = self.data.equipedCardInfo
            local cardroot = self:FindGO("cardroot", extra)
            for i = 1, cardSlotNum do
                if equipCards[i] then
                    showExtraInfo = true
                    local cardGO = self:LoadPreferb("cell/ItemCardCell", cardroot)
                    local cardCell = ItemCardShareSmallCell.new(cardGO)
                    cardCell:SetData(equipCards[i])
                    cardGO.transform.localPosition = LuaGeometry.GetTempVector3((i - 1) * offset, 0,
                        0)
                    cardGO.transform.localScale = LuaGeometry.GetTempVector3(0.4, 0.4, 0.4)
                    cardGO:SetActive(true)
                end
            end
        end
        if showExtraInfo then
            self:Show(self.extraInfo)
        else
            self:Hide(self.extraInfo)
        end
    end
end

function MyselfEquipItemShareCell:ResetShadowEquipLockState()
    if not self.isViceEquip then
        return
    end
    self.viceForbidden = BagProxy.Instance:CheckForbiddenByNoviceServer(self.index)
    do
        local siteLock = self.siteMenu
        if siteLock then
            if FunctionUnLockFunc.Me():CheckCanOpen(self.siteMenu) then
                siteLock = false
            else
                siteLock = not self.fromSaveData
            end
        end
        if siteLock or self.viceForbidden then
            self:Show(self.siteUnlockSp)
        else
            self:Hide(self.siteUnlockSp)
        end
    end
end

function MyselfEquipItemShareCell:ShowPureSite(active)
    self:addGuideButtonId()
    if nil == self.normalItem or nil == self.empty then
        return
    end
    self.isPureSite = active
    if not active or not (self.index <= StrengthProxy.MaxPos) then
        self.siteStrenthenLv.text = ""
        if not self.data or not self.data.staticData then
            self:Show(self.symbol)
        else
            self:Hide(self.symbol)
        end
    else
        local lv = StrengthProxy.Instance:GetStrengthLvByPos(SceneItem_pb.ESTRENGTHTYPE_NORMAL,
            self.index)
        self:UpdateSiteStrengthenLv(lv)
        self:Show(self.symbol)
    end
    self.itemRoot:SetActive(not active)
end

function MyselfEquipItemShareCell:UpdateSiteStrengthenLv(level)
    self.siteStrenthenLv.text = 0 < level and level or ""
end

function MyselfEquipItemShareCell:IsEffective()
    if not self.data then
        return true
    end
    local roleEquipBag = BagProxy.Instance:GetRoleEquipBag()
    local equip = roleEquipBag:GetEquipBySite(self.index)
    if not equip then
        return true
    end
    return equip.equipInfo.equipData.Type == self.data.equipInfo.equipData.Type
end

function MyselfEquipItemShareCell:GetCD()
    local onCdTime = self:GetEquipPosOnCdTime()
    if onCdTime then
        return onCdTime
    end
    if self.data ~= nil then
        return MyselfEquipItemShareCell.super.GetCD(self)
    end
    local stateTime = myselfIns:GetEquipPos_StateTime(self.index, self.isViceEquip)
    if not stateTime or not stateTime.offendtime then
        return MyselfEquipItemShareCell.super.GetCD(self)
    end
    local delta = ServerTime.ServerDeltaSecondTime(stateTime.offendtime * 1000)
    if 0 < delta then
        return delta
    else
        return MyselfEquipItemShareCell.super.GetCD(self)
    end
end

function MyselfEquipItemShareCell:GetMaxCD()
    local onCdTime = self:GetEquipPosOnCdTime()
    if onCdTime then
        local maxCd = equipPosCdCfg[self.index]
        if maxCd then
            return maxCd
        end
    end
    if self.data ~= nil then
        return MyselfEquipItemShareCell.super.GetMaxCD(self)
    end
    local stateTime = myselfIns:GetEquipPos_StateTime(self.index, self.isViceEquip)
    if not stateTime or not stateTime.offduration then
        return MyselfEquipItemShareCell.super.GetMaxCD(self)
    else
        return stateTime.offduration
    end
end

function MyselfEquipItemShareCell:RefreshCD(f)
    local onCdTime = self:GetEquipPosOnCdTime()
    if self.data == nil then
        local value = self
        local TrySetShowOffForbid = value.TrySetShowOffForbid
        local ok
        if 0 < f then
            ok = not onCdTime
        else
            ok = false
        end
        TrySetShowOffForbid(value, ok)
        if self.forbidColdDown then
            self.forbidColdDown.fillAmount = f
        end
        return f == 0
    end
    self:TrySetShowOffForbid(false)
    if not onCdTime then
        return MyselfEquipItemShareCell.super.RefreshCD(self, f)
    end
    self.coldDown.fillAmount = f
    return onCdTime <= 0
end

function MyselfEquipItemShareCell:GetEquipPosOnCdTime()
    return myselfIns:GetEquipPosOnCdTime(self.index)
end

function MyselfEquipItemShareCell:TrySetShowOffForbid(isShow)
    isShow = isShow and true or false
    if not Slua.IsNull(self.offForbid) then
        self.offForbid:SetActive(isShow)
    end
end

function MyselfEquipItemShareCell:UpdateStrengthLevelByPlayer(playerId)
    if not BlackSmithProxy.CheckShowStrengthBuffUpLevel(self.data, playerId) then
        return
    end
    do
        local getFunc = BlackSmithProxy.GetStrengthBuffUpLevel
        local result = getFunc(self.index, playerId, 1)
        local withoutLimitBuffUpLv = getFunc(self.index, playerId, 0)
        local player = playerId and SceneCreatureProxy.FindCreature(playerId) or Game.Myself
        local strengthLv = BlackSmithProxy.CalculateBuffUpLevel(self.data.equipInfo.strengthlv or 0,
            player.data.userdata:Get(UDEnum.ROLELEVEL), result, withoutLimitBuffUpLv)
        self:UpdateStrengthLevel(strengthLv, 0 < result + withoutLimitBuffUpLv)
    end
end

function MyselfEquipItemShareCell:UpdateRefineLevelByPlayer(playerId)
    if (not self.data
        or not self.data.staticData
        or not ItemUtil.IsGVGSeasonEquip(self.data.staticData.id))
        and not BlackSmithProxy.CheckShowRefineBuffUpLevel(self.data, playerId) then
        return
    end
    do
        local getFunc = BlackSmithProxy.GetRefineBuffUpLevel
        local result = getFunc(self.index, playerId, 1)
        local withoutLimitBuffUpLv = getFunc(self.index, playerId, 0)
        local refinelv = self.data.equipInfo.refinelv or 0
        local maxRefineLv = BlackSmithProxy.Instance:MaxRefineLevelByData(self.data.staticData)
        if PvpProxy.Instance:IsFreeFire() then
            refinelv = MaxRefine
        end
        refinelv = BlackSmithProxy.CalculateBuffUpLevel(refinelv, maxRefineLv, result,
            withoutLimitBuffUpLv)
        self:UpdateRefineLevel(refinelv, 0 < result + withoutLimitBuffUpLv)
    end
end

function MyselfEquipItemShareCell:UpdateRefineLevel(refinelv, withBuff)
    if not PvpProxy.Instance:IsFreeFire() or not (refinelv < MaxRefine) then
        MyselfEquipItemShareCell.super.UpdateRefineLevel(self, refinelv, withBuff)
        return
    end
    do
        local maxRefineIndexes = GameConfig.TwelvePvp.FullRefinePos
        if self.index and maxRefineIndexes and TableUtil.HasValue(maxRefineIndexes, self.index) then
            refinelv = MaxRefine
        end
        MyselfEquipItemShareCell.super.UpdateRefineLevel(self, refinelv, withBuff)
    end
end

function MyselfEquipItemShareCell:addGuideButtonId()
    if GameConfig.SpecialGuide_Bag_QuestId == nil or #GameConfig.SpecialGuide_Bag_QuestId <= 0 then
        return
    end
    local questData = nil
    for _, v in ipairs(GameConfig.SpecialGuide_Bag_QuestId) do
        questData = FunctionGuide.Me():checkHasGuide(v)
        if questData ~= nil then
            break
        end
    end
    if questData == nil then
        return
    end
    do
        local guideId = questData.params.guideID
        local tbGuide = Table_GuideID[guideId]
        if tbGuide == nil or tbGuide.SpecialID ~= self.index then
            return
        end
        if self.index == 7 then
            self:AddOrRemoveGuideId(self.gameObject, 1003)
        elseif self.index == 5 then
            self:AddOrRemoveGuideId(self.gameObject, 1005)
        end
    end
end
