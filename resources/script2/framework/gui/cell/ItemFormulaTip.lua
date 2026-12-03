-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ItemFormulaTip.txt

autoImport("TipFormulaCell")
autoImport("ItemTipBaseCell")
ItemFormulaTip = class("ItemFormulaTip", ItemTipBaseCell)
FormulaGainPos = { Left = LuaVector3(-702, 0, 0), Right = LuaVector3(-45, 330, 0) }

function ItemFormulaTip:Init()
    self.formulaScrollView = self:FindComponent("formulaScrollView", UIScrollView)
    self.mainScrollView = self:FindComponent("ScrollView", UIScrollView)
    self.formulaMainMenu = self:FindGO("mainMenu")
    self.mainMenuDes = self:FindComponent("MainMenuDes", UILabel)
    self.formulaBgImg = self:FindGO("formulaBg")
    self.formulaTable = self:FindComponent("ctl", UITable)
    self.closecomp = self.gameObject:GetComponent(CloseWhenClickOtherPlace)
    self.root = Game.GameObjectUtil:FindCompInParents(self.gameObject, UIRoot)
    self.menu = self:FindGO("menu")
    self.menuDes = self:FindComponent("menuDes", UILabel)
    self.gpContainer = self:FindGO("GetPathContainer")
    self:AddEventListener(ItemTipEvent.ShowGetPath, self.ShowGetPath, self)

    function self.closecomp.callBack(go)
        self:CloseSelf()
    end

    ItemFormulaTip.super.Init(self)
end

function ItemFormulaTip:ShowGetPath(cell)
    if not cell or not cell.gameObject then
        return
    end
    if self.bdt then
        self.bdt:OnExit()
    else
        local rootPos = self.root.transform:InverseTransformPoint(cell.gameObject.transform.position)
        local transform = self.gpContainer.transform
        transform.localPosition = 0 < rootPos.x and FormulaGainPos.Left or FormulaGainPos.Right
        local data = cell.data
        if data and data.staticData then
            self.bdt = GainWayTip.new(self.gpContainer)
            self.bdt:SetData(data.staticData.id)
            self.bdt:AddEventListener(ItemEvent.GoTraceItem,
                function()
                    self:CloseSelf()
                end,
                self)
            self.bdt:AddIgnoreBounds(self.gameObject)
            self:AddIgnoreBounds(self.bdt.gameObject)
            self.bdt:AddEventListener(GainWayTip.CloseGainWay,
                function()
                    self.closecomp:ReCalculateBound()
                    self.bdt = nil
                end,
                self)
        end
    end
end

function ItemFormulaTip:SetPos(pos)
    if self.gameObject == nil then
        self.pos = pos
    else
        local p = self.gameObject.transform.position
        pos.z = p.z
        self.gameObject.transform.position = pos
    end
end

function ItemFormulaTip:SetData(Itemdata)
    ItemFormulaTip.super.SetData(self, Itemdata)
    self:GetFormula(Itemdata.staticData)
    self:SetFormulaMenu(Itemdata.staticData.id)
    self:ShowMainMenu(self:GetMainMenuDes(Itemdata.staticData.id))
end

function ItemFormulaTip:GetMainMenuDes(id)
    local des = nil
    local bUnlock = AdventureDataProxy.Instance:checkShopItemIsUnlock(id)
    if not bUnlock then
        des = AdventureDataProxy.Instance:GetMenuDesById(id)
    end
    return des
end

function ItemFormulaTip:ShowMainMenu(menuDes)
    if menuDes then
        self:Show(self.formulaMainMenu)
        self.mainMenuDes.text = menuDes
        self.mainScrollView.enabled = false
    else
        self.mainScrollView.enabled = true
        self:Hide(self.formulaMainMenu)
    end
end

function ItemFormulaTip:SetFormulaMenu(staticID)
    local menuDes = nil
    local menuID = 0
    local result
    for k, v in pairs(Table_Compose) do
        if v.Product.id == staticID and v.MenuID and not result then
            menuDes = v.MenuDes
            self:ShowFormulaMenu(menuDes)
            return
        end
    end
    self.formulaScrollView.enabled = true
    self:Hide(self.menu)
end

function ItemFormulaTip:ShowFormulaMenu(menuDes)
    if not menuDes or menuDes == "" then
        self.formulaScrollView.enabled = true
        self:Hide(self.menu)
    else
        self:Show(self.menu)
        self.menuDes.text = menuDes
        self.formulaScrollView.enabled = false
    end
end

function ItemFormulaTip:InitAttriContext()
    ItemFormulaTip.super.InitAttriContext(self)
    self.formulaCtl = UIGridListCtrl.new(self.formulaTable, TipFormulaCell, "TipFormulaCell")
    self.formulaData = self.formulaData or {}
    TableUtility.TableClear(self.formulaData)
end

function ItemFormulaTip:LevelUpFormula(data)
    local formulaData = self.formulaData or {}
    self.formulaData = formulaData
    TableUtility.TableClear(self.formulaData)
    for k, value in pairs(Table_EquipUpgrade) do
        local mtTemp = {}
        if value.Product and value.Product == data.id then
            local originalEquip = Table_Item[value.id] and Table_Item[value.id].NameZh
            if nil == originalEquip then
                helplog("查找原始装备失败未在Item表中找到，id： " .. tostring(value.id))
                return
            end
            mtTemp.originalId = value.id
            mtTemp.title = string.format(ZhString.Formula_LvUpFrom, originalEquip)
            local tipTab = {}
            local temp = "Material_"
            for k2, va in pairs(value) do
                local tips = nil
                if string.match(k2, temp) then
                    tem = string.sub(k2, -1)
                    if nil ~= tem and 0 < #va then
                        local a = StringUtil.IntToRoman(tonumber(tem))
                        local str = string.format(ZhString.Fromula_format,
                            StringUtil.IntToRoman(tonumber(tem)))
                        if nil == tips then
                            tips = str
                        else
                            tips = tips .. "\n" .. str
                        end
                        for _, v in pairs(va) do
                            tips = tips .. "\n" .. self:_formatMaterial(v.id, v.num)
                        end
                        tipTab[tonumber(tem)] = tips
                    end
                end
            end
            local t = nil
            local max = StringUtil.IntToRoman(#tipTab)
            for i, v in ipairs(tipTab) do
                if nil == t then
                    t = v
                elseif i == #tipTab then
                    local endStr = string.gsub(v, max, ZhString.Formula_End)
                    t = t .. "\n\n" .. endStr
                else
                    t = t .. "\n\n" .. v
                end
            end
            mtTemp.mtText = t
            table.insert(self.formulaData, mtTemp)
        end
    end
    table.sort(self.formulaData,
        function(l, r)
            return self:SortFunc(l, r)
        end)
end

function ItemFormulaTip:SortFunc(left, right)
    if left == nil then
        return false
    end
    if right == nil then
        return true
    end
    return left.originalId < right.originalId
end

function ItemFormulaTip:GetFormula(data)
    if not data then
        return
    end
    self.formulaData = {}
    for k, v in pairs(Table_Compose) do
        if v.Category and v.Category == 1 and v.Product and v.Product.id == data.id and v.BeCostItem then
            local mtTemp = {}
            local tips = nil
            for key, value in pairs(v.BeCostItem) do
                if nil == tips then
                    tips = self:_formatMaterial(value.id, value.num)
                else
                    tips = tips .. "\n" .. self:_formatMaterial(value.id, value.num)
                end
            end
            mtTemp.title = ZhString.Formula_Make
            mtTemp.mtText = tips
            table.insert(self.formulaData, mtTemp)
        end
    end
    if not self.formulaData or not (0 < #self.formulaData) then
        self:LevelUpFormula(data)
    end
    self:ShowFormula()
end

function ItemFormulaTip:_formatMaterial(id, count)
    local itemName = Table_Item[id] and Table_Item[id].NameZh
    local itemOwned = BagProxy.Instance:GetItemByStaticID(id)
    itemOwned = itemOwned and itemOwned.num or 0
    return string.format(ZhString.Formula_Tips, itemName, itemOwned, count)
end

function ItemFormulaTip:ShowFormula()
    if not self.formulaData or not (0 < #self.formulaData) then
        self:Hide(self.formulaBgImg)
        self:Hide(self.formulaScrollView)
    else
        self.formulaCtl:ResetDatas(self.formulaData)
    end
end

function ItemFormulaTip:SetReplaceInfo(text)
    local y = 100
    if self.replaceInfo then
        local isEmpty = StringUtil.IsEmpty(text)
        self.replaceInfo:SetActive(not isEmpty)
        if not isEmpty then
            y = 88
            self.replaceLab.text = text
        end
    end
    if not self.centerTop then
        return
    end
    self.centerTop.transform.localPosition = LuaGeometry.GetTempVector3(0, y, 0)
    if self.main then
        self.main:UpdateAnchors()
    end
end

function ItemFormulaTip:AddIgnoreBounds(obj)
    if self.gameObject and self.closecomp then
        self.closecomp:AddTarget(obj.transform)
    end
end

function ItemFormulaTip:CloseSelf()
    self:OnDestroy()
    if not self:ObjIsNil(self.gameObject) then
        GameObject.Destroy(self.gameObject)
        TipManager.Instance.formularTip = nil
    end
end
