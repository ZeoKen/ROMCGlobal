-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ViceEquipPage.txt

local TipOffset = { 210, 0 }
local SHADOW_EQUIP_MAXINDEX = 6
local FullRefinePos = GameConfig.TwelvePvp.FullRefinePos
local EquipExtractionMinPos, EquipExtraxtionMaxPos, UnlockConfig = nil
local CELL_PREFAB = "cell/RoleEquipItemCell"
autoImport("MyselfEquipItemCell")
ViceEquipPage = class("ViceEquipPage", SubView)

function ViceEquipPage:Init()
    EquipExtractionMinPos = ItemUtil.EquipExtractionMinPos
    EquipExtraxtionMaxPos = ItemUtil.EquipExtraxtionMaxPos
    UnlockConfig = GameConfig.ShadowEquip and GameConfig.ShadowEquip.PosUnlock
    self.chooseSymbol = self:FindGO("EquipChoose")
    self.normalStick = self.container.normalStick
    self:InitCtls()
    self:AddViewInterest()
end

function ViceEquipPage:InitCtls()
    local myPro = Game.Myself.data.userdata:Get(UDEnum.PROFESSION)
    if not self.roleEquips then
        self.cachePro = myPro
        self:InitEquipCtl()
        return
    end
    local cachePro = self.cachePro
    if cachePro == nil or cachePro ~= myPro then
        self.cachePro = myPro
        self:InitEquipCtl()
        return
    else
        return
    end
end

function ViceEquipPage:InitEquipCtl()
    self.equipGrid = self:FindComponent("ViceEquipGrid", UIGrid)
    self.roleEquips = {}
    for _, site in pairs(BagProxy.ViceFoldedEquipConfig) do
        local obj = self:LoadPreferb(CELL_PREFAB, self.equipGrid)
        obj.name = "ViewEquipItemCell" .. site
        self.roleEquips[site] = MyselfEquipItemCell.new(obj, site, nil, true)
        self.roleEquips[site]:SetSnowManualRedTipEnabled(true)
        self.roleEquips[site]:AddEventListener(MouseEvent.MouseClick, self.OnClickEquip, self)
        self.roleEquips[site]:AddEventListener(MouseEvent.DoubleClick, self.OnDoubleClickEquip, self)
    end
    self.equipGrid:Reposition()
end

function ViceEquipPage:ShowHide(var)
    if var then
        self:Show(self.equipGrid)
    else
        self:Hide(self.equipGrid)
    end
end

function ViceEquipPage:OnEnter()
    ViceEquipPage.super.OnEnter(self)
    ServiceNUserProxy.Instance:CallExtractionQueryUserCmd()
    self:UpdateEquip()
end

function ViceEquipPage:OnClickEquip(cellCtl)
    if self.container.markingFavoriteMode then
        return
    end
    local packageView = self.container
    if not cellCtl or self.chooseEquip == cellCtl then
        self:CancelChoose()
        return
    end
    self:SetChoose(cellCtl)
    local data = cellCtl.data
    if not data or not data.staticData then
        self:ShowItemTip()
        if cellCtl.viceForbidden then
            MsgManager.ShowMsgByID(43476)
            return
        end
        local menuid = cellCtl.siteMenu
        if not menuid or FunctionUnLockFunc.Me():CheckCanOpen(menuid) then
            if cellCtl.index == SceneItem_pb.EEQUIPPOS_ARTIFACT_RING1 then
                self:sendNotification(PackageEvent.ShowBord,
                    { bordKey = "PersonalArtifact", side = NGUIUtil.AnchorSide.Right, tab = 2 })
            elseif cellCtl.index == ItemUtil.EquipExtractionOffense then
                self:sendNotification(PackageEvent.ShowBord,
                    { bordKey = "Extraction", side = NGUIUtil.AnchorSide.Right, tab = 2 })
            elseif cellCtl.index == ItemUtil.EquipExtractionDefense then
                self:sendNotification(PackageEvent.ShowBord,
                    { bordKey = "Extraction", side = NGUIUtil.AnchorSide.Right, tab = 3 })
            end
            return
        end
        local msgId = Table_Menu[menuid].sysMsg.id or 43325
        MsgManager.ShowMsgByID(msgId)
        return
    end
    do
        local funcs = self.container:GetDataFuncs(data, FunctionItemFunc_Source.RoleEquipBag,
            cellCtl.isfashion)

        local function callback()
            self:CancelChoose()
        end

        local show = false
        for i = 1, #FullRefinePos do
            if FullRefinePos[i] == cellCtl.index then

            end
        end
        local sdata = {
            itemdata = data,
            funcConfig = funcs,
            ignoreBounds = { cellCtl.gameObject },
            callback = callback,
            showButton = "equip"
        }
        if data:IsExtraction() then
            sdata.funcConfig = nil
            sdata.customFuncConfig = self:GetExtractionTipFuncs(data)
        end
        local itemTip = self:ShowItemTip(sdata, self.normalStick, nil, TipOffset)
        if not cellCtl:IsEffective() then
            itemTip:GetCell(1):SetNoEffectTip(true)
        end
    end
end

function ViceEquipPage:SetChoose(cellCtl)
    self:SetChoosenSite()
    if cellCtl then
        local index = cellCtl.index
        if type(index) == "number" then
            BagProxy.Instance:SetToEquipPos(ItemUtil.GetEposByIndex(index))
        else
            BagProxy.Instance:SetToEquipPos()
        end
        local go = cellCtl.gameObject
        if go then
            self.chooseSymbol:SetActive(true)
            self.chooseSymbol.transform:SetParent(go.transform, false)
        else
            self.chooseSymbol:SetActive(false)
            self.chooseSymbol.transform:SetParent(go.transform, false)
            self.chooseSymbol.transform:SetParent(self.trans, false)
        end
        self.chooseEquip = cellCtl
    else
        self.chooseSymbol:SetActive(false)
        self.chooseSymbol.transform:SetParent(self.trans, false)
        BagProxy.Instance:SetToEquipPos()
        self.chooseEquip = nil
    end
end

function ViceEquipPage:SetChoosenSite(cellCtl)
    if cellCtl then
        local index = cellCtl.index
        local go = cellCtl.gameObject
        if go then
            self.chooseSymbol:SetActive(true)
            self.chooseSymbol.transform:SetParent(go.transform, false)
        else
            self.chooseSymbol:SetActive(false)
            self.chooseSymbol.transform:SetParent(go.transform, false)
            self.chooseSymbol.transform:SetParent(self.trans, false)
        end
        self.chooseSite = index
    else
        self.chooseSymbol:SetActive(false)
        self.chooseSymbol.transform:SetParent(self.trans, false)
        self.chooseSite = nil
    end
end

function ViceEquipPage:GetExtractionTipFuncs(data)
    local funcs = {}
    if data and data.GetMaxCardSlot and 0 < data:GetMaxCardSlot() then
        table.insert(funcs,
            {
                name = ZhString.ItemTip_CardInsert,
                callbackParam = data,
                callback = function(itemData)
                    GameFacade.Instance:sendNotification(UIEvent.ShowUI,
                        {
                            viewname = "EquipIntegrateView",
                            viewdata = { index = 4, itemdata = itemData }
                        })
                end
            })
    end
    if FunctionItemFunc.Me():CheckFuncState("ExtractionDeactive", data) ~= ItemFuncState.Active then
        return funcs
    end
    local insert = table.insert
    local value = funcs
    local tbl = {}
    tbl.name = GameConfig.ItemFunction[75] and GameConfig.ItemFunction[75].name or "取消激活"
    tbl.callbackParam = data
    tbl.callback = FunctionItemFunc.Me():GetFuncById(75)
    insert(value, tbl)
    return funcs
end

function ViceEquipPage:OnDoubleClickEquip(cellCtl)
    if self.container.markingFavoriteMode then
        return
    end
    local packageView = self.container
    if packageView.equipStrengthenIsShow then
        return
    end
    local data = cellCtl.data
    local index = cellCtl.index
    if type(index) == "number" then
        BagProxy.Instance:SetToEquipPos(ItemUtil.GetEposByIndex(index))
    end
    if not data or not data.staticData then
        self:SetChoose()
        TipManager.Instance:CloseItemTip()
        BagProxy.Instance:SetToEquipPos()
        return
    end
    do
        local funcs = self.container:GetDataFuncs(data, FunctionItemFunc_Source.RoleEquipBag)
        if not funcs then
            self:SetChoose()
            TipManager.Instance:CloseItemTip()
            BagProxy.Instance:SetToEquipPos()
            return
        end
        for _, funcid in ipairs(funcs) do
            local config = GameConfig.ItemFunction[funcid]
            if config
                and FunctionItemFunc.Me():CheckFuncState(config.type, data) == ItemFuncState.Active then
                local tipfunc = FunctionItemFunc.Me():GetFuncById(funcid)
                if type(tipfunc) == "function" then
                    tipfunc(data)
                    break
                end
            end
        end
        self:SetChoose()
        TipManager.Instance:CloseItemTip()
        BagProxy.Instance:SetToEquipPos()
    end
end

function ViceEquipPage:_updateShadowEquip()
    local shadow_equipdata = BagProxy.Instance.shadowBagData.siteMap
    for i = 1, SHADOW_EQUIP_MAXINDEX do
        local equipCell = self.roleEquips[i]
        if equipCell then
            equipCell:SetData(shadow_equipdata[i])
        end
    end
end

function ViceEquipPage:_updateExtractionEquip()
    local proxy = AttrExtractionProxy.Instance
    for site = EquipExtractionMinPos, EquipExtraxtionMaxPos do
        local cell = self.roleEquips[site]
        if cell then
            local data = proxy:GetActiveItemDataByEquipPos(site)
            cell:SetData(data)
        end
    end
end

function ViceEquipPage:_updateArtifact()
    local equipDataMap = BagProxy.Instance.roleEquip.siteMap
    for site, _ in pairs(BagProxy.ActifactSite) do
        local cell = self.roleEquips[site]
        if cell then
            cell:SetData(equipDataMap[site])
        end
    end
end

function ViceEquipPage:UpdateEquip()
    if StrengthProxy.Instance:IsPackageStrengthenShow() then
        return
    end
    self:_updateShadowEquip()
    self:_updateArtifact()
    self:_updateExtractionEquip()
end

function ViceEquipPage:AddViewInterest()
    self:AddListenEvt(ItemEvent.ItemUpdate, self.UpdateEquip)
    self:AddListenEvt(ItemEvent.EquipUpdate, self.UpdateEquip)
    self:AddListenEvt(ServiceEvent.ItemEquipPosDataUpdate, self.UpdateEquip)
    self:AddListenEvt(MyselfEvent.MyProfessionChange, self.UpdateEquip)
    self:AddListenEvt(ItemEvent.Equip, self.CancelChoose)
    self:AddListenEvt(ServiceEvent.NUserExtractionQueryUserCmd, self._updateExtractionEquip)
    self:AddListenEvt(ServiceEvent.NUserExtractionOperateUserCmd, self._updateExtractionEquip)
    self:AddListenEvt(ServiceEvent.NUserExtractionActiveUserCmd, self._updateExtractionEquip)
    self:AddListenEvt(ServiceEvent.NUserExtractionRemoveUserCmd, self._updateExtractionEquip)
    self:AddListenEvt(ServiceEvent.SceneUser3ExtractionCardUserCmd, self._updateExtractionEquip)
end

function ViceEquipPage:CancelChoose()
    self.chooseSymbol:SetActive(false)
    self.chooseSymbol.transform:SetParent(self.trans, false)
    self:ShowItemTip()
    self:SetChoose()
end

function ViceEquipPage:ClearEquipEffectCountdown()
    local _FunctionCDCommand = FunctionCDCommand.Me()
    local cdCtrl = _FunctionCDCommand:GetCDProxy(EquippedEffectCDRefresher)
    if cdCtrl ~= nil then
        cdCtrl:RemoveAll()
        _FunctionCDCommand:TryDestroy(EquippedEffectCDRefresher)
    end
end

function ViceEquipPage:OnExit()
    self:CancelChoose()
    self:ClearEquipEffectCountdown()
    ViceEquipPage.super.OnExit(self)
end
