-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Food/FoodMakeView.txt

ChooseBordGrid = class("ChooseBordGrid")

function ChooseBordGrid:ctor(gameObject, cellWidth, cellHeight)
    self.gameObject = gameObject
    self.transform = gameObject.transform
    self.cellWidth = cellWidth
    self.cellHeight = cellHeight
end

local tempV3 = LuaVector3()

function ChooseBordGrid:Reposition()
    local childCount = self.transform.childCount
    if childCount <= 0 then
        return
    end
    local col = math.ceil(math.sqrt(childCount))
    local row = math.ceil(childCount / col)
    local startPos_x = -self.cellWidth * (col - 1) / 2
    local startPos_y = self.cellHeight * (row - 1) / 2
    local x, y = nil
    for j = 1, row do
        for i = 1, col do
            if j == row then
                startPos_x = -(childCount - 1 - (j - 1) * col) * self.cellWidth / 2
            end
            x = startPos_x + self.cellWidth * (i - 1)
            y = startPos_y - self.cellHeight * (j - 1)
            local index = i + (j - 1) * col
            if index <= childCount then
                local childTrans = self.transform:GetChild(index - 1)
                if childTrans then
                    LuaVector3.Better_Set(tempV3, x, y, 0)
                    childTrans.localPosition = tempV3
                end
            end
        end
    end
end

FoodMakeView = class("FoodMakeView", ContainerView)
FoodMakeView.ViewType = UIViewType.NormalLayer
autoImport("FoodItemCell")
autoImport("CookRecipeCell")
autoImport("FoodMaterilaCell")
autoImport("FoodRecipePage")
local BagData = BagProxy.Instance.foodBagData

function FoodMakeView:Init()
    self:InitView()
    self:MapEvent()
end

function FoodMakeView:InitView()
    self.recipePage = self:AddSubView("FoodRecipePage", FoodRecipePage)
    self.content = self:FindGO("Content")
    self.foodTog = self:FindComponent("FoodTog", UIToggle)
    self.recipeTog = self:FindComponent("RecipeTog", UIToggle)
    self.cookInfoBord = self:FindGO("CookInfoBord")
    self.cookInfo_TipLabel = self:FindComponent("TipLabel", UILabel, self.cookInfoBord)
    self.cookButton = self:FindGO("StartCookButton", self.cookInfoBord)
    self.cookPotNotice = self:FindGO("CookPotNotice", self.cookInfoBord)
    self.cookButton_Sprite = self.cookButton:GetComponent(UISprite)
    self.cookButton_Label = self:FindComponent("Label", UILabel, self.cookButton)
    self.cookButton_Collider = self.cookButton:GetComponent(BoxCollider)
    self.noneTip = self:FindGO("NoneTip")
    self:AddClickEvent(self.cookButton,
        function(go)
            self:DoServerCook()
        end)
    self.wrapObj = self:FindGO("FoodBagWrap")
    local wrapConfig = {
        wrapObj = self.wrapObj,
        pfbNum = 12,
        cellName = "FoodItemCell",
        control = FoodItemCell,
        dir = 2
    }
    self.foodBagCtl = WrapCellHelper.new(wrapConfig)
    self.foodBagCtl:AddEventListener(MouseEvent.MouseClick, self.HandleClickItem, self)
    self.foodBagCtl:AddEventListener(FoodItemEvent.Remove, self.HandleClickRemove, self)
    self.foodBagCtl:AddEventListener(FoodItemEvent.LongPress, self.HandleItemLongPress, self)
    self.foodBagCtl:AddEventListener(FoodItemEvent.RemoveLongPress, self.HandleRemoveLongPress, self)
    self.choose_material_guids = {}
    self.choose_material_itemids = {}
    self.itemIdCountList = {}
    self.bagCells = self.foodBagCtl:GetCellCtls()
    for i = 1, #self.bagCells do
        self.bagCells[i]:UpdateRemoveState(self.choose_material_guids)
    end
    self.potTween = self:FindComponent("PotChooseButton", UIPlayTween)
    for i = 1, 4 do
        local go = self:FindGO("Pot_" .. i)
        self:AddClickEvent(go,
            function(go)
                self:ChoosePot(i)
                self.potTween:Play(false)
            end)
    end
    self.chooseBord = self:FindGO("ChooseBord")
    self.chooseBord_Bg1 = self:FindComponent("Bg1", Transform, self.chooseBord)
    self.chooseBord_Bg2 = self:FindComponent("Bg2", Transform, self.chooseBord)
    self.chooseBord_Bg3 = self:FindComponent("Bg3", Transform, self.chooseBord)
    local materialGO = self:FindGO("FoodMaterialGrid", self.chooseBord)
    local materialGrid = ChooseBordGrid.new(materialGO, 68, 68)
    self.materialCtl = UIGridListCtrl.new(materialGrid, FoodMaterilaCell, "FoodMaterilaCell")
    self.materialCtl:AddEventListener(MouseEvent.MouseClick, self.HandleClickMaterial, self)
    self.materialCtl:AddEventListener(FoodMaterilEvent.LongPress, self.HandleMaterialLongPress, self)
    self.cookLevel = self:FindComponent("CookLevel", UILabel)
    self.foodStars = {}
    self.foodStars[0] = self:FindGO("CookInfo_FoodStars")
    for i = 1, 5 do
        self.foodStars[i] = self:FindComponent("Star" .. i, UISprite, self.foodStars[0])
    end
    self.skipButton = self:FindGO("SkipBtn")
    self.skip_sprite = self.skipButton:GetComponent(UISprite)
    self:AddClickEvent(self.skipButton,
        function(go)
            TipManager.Instance:ShowSkipAnimationTip(SKIPTYPE.FoodMake, self.skip_sprite,
                NGUIUtil.AnchorSide.Left, { -150, -5 })
        end)
    self:AddButtonEvent("Test",
        function(go)
            self:DoTest()
        end)
    self.panel = self.gameObject:GetComponent(UIPanel)
    self.uiGridOfRecipes = self:FindComponent("RecipeItemsRoot", UIGrid)
    if self.listControllerOfRecipes == nil then
        self.listControllerOfRecipes = UIGridListCtrl.new(self.uiGridOfRecipes, CookRecipeCell,
            "CookRecipeCell")
    end
    self.tipStick = self:FindComponent("MakeTipStick", UIWidget)
end

function FoodMakeView:HandleClickItem(cellCtl)
    if self.tipActive then
        return
    end
    local canAdd = false
    if 5 <= #self.itemIdCountList then
        for i = 1, #self.itemIdCountList do
            local item = BagData:GetItemByGuid(cellCtl.data.id)
            local itemId = item.staticData.id
            if self.itemIdCountList[i].itemId == itemId then
                canAdd = true
            end
        end
    else
        canAdd = true
    end
    if not canAdd then
        return
    end
    local cellData = cellCtl.data
    local item = BagData:GetItemByGuid(cellData.id)
    local itemId = item.staticData.id
    for i = 1, #self.itemIdCountList do
        local itemIdCount = self.itemIdCountList[i]
        if itemIdCount.itemId == itemId and 999 <= itemIdCount.num then
            return
        end
    end
    if cellData then
        self:UpdateChoose_material_guids_Table(cellData.id, 1)
    end
end

function FoodMakeView:AddFoodMaterials(count)
    local item = BagData:GetItemByGuid(self.nowItemId)
    if item then
        self:UpdateChoose_material_guids_Table(self.nowItemId, count)
        self.nowItemId = nil
    end
end

function FoodMakeView:HandleItemLongPress(param)
    local item = param[1]
    local cellCtl = param[2]
    if not item then
        return
    end
    do
        local data = cellCtl.data
        if data == nil then
            self:ShowItemTip(nil)
            return
        end
        local showData = {
            itemdata = data,
            showUpTip = true,
            ignoreBounds = cellCtl.gameObject,
            callback = function()
                self.tipActive = false
            end
        }
        self.tipActive = true
        self.nowItemId = data.id
        if 0 < cellCtl.leftNum then
            local itemTip = self:ShowItemTip(showData, self.tipStick, nil, { -150, 320 })
            local tipCell = itemTip:GetCell(1)
            if #self.itemIdCountList < 5
                or TableUtility.ArrayFindByPredicate(self.choose_material_guids,
                    function(obj, id)
                        return obj.guid == id
                    end,
                    data.id) then
                tipCell:ActiveCountChooseBord(true, cellCtl.leftNum)
                tipCell:AddTipFunc(ZhString.FoodMakeView_PutFoodMaterials, self.AddFoodMaterials,
                    self)
            end
        else
            self:ShowItemTip(showData, self.tipStick, nil, { -150, 280 })
        end
    end
end

function FoodMakeView:updatePressItemCount()
    local holdTime = ServerTime.CurServerTime() - self.startPressTime
    local changeCount = 1
    if holdTime < 200 then
        return
    end
    if not (3000 < holdTime) or not (holdTime <= 6000) then
        if 6000 < holdTime then
            changeCount = 50
        end
    else
        changeCount = 10
    end
    local cellData = self.currentPressCell.data
    local item = BagData:GetItemByGuid(cellData.id)
    if not item then
        return
    end
    do
        local itemId = item.staticData.id
        for i = 1, #self.itemIdCountList do
            local itemIdCount = self.itemIdCountList[i]
            if itemIdCount.itemId == itemId then
                changeCount = math.min(999 - itemIdCount.num, changeCount)
            end
        end
        self:UpdateChoose_material_guids_Table(cellData.id, changeCount, cellData.num)
    end
end

function FoodMakeView:HandleClickRemove(cellCtl)
    local cellData = cellCtl.data
    if cellData then
        local id = cellData.id
        self:UpdateChoose_material_guids_Table(id, -1)
    end
end

function FoodMakeView:HandleRemoveLongPress(param)
    local item = param[1]
    local cellCtl = param[2]
    local cellData = cellCtl.data
    if not item or not cellData then
        if self.tickMg then
            self.tickMg:ClearTick(self)
            self.tickMg = nil
        end
    else
        self.startPressTime = ServerTime.CurServerTime()
        self.currentPressCell = cellCtl
        if self.tickMg then
            self.tickMg:ClearTick(self)
        else
            self.tickMg = TimeTickManager.Me()
        end
        self.tickMg:CreateTick(0, 100, self.updatePressRemoveCount, self)
    end
end

function FoodMakeView:updatePressRemoveCount()
    local holdTime = ServerTime.CurServerTime() - self.startPressTime
    local changeCount = -1
    if holdTime < 200 then
        return
    end
    if not (3000 < holdTime) or not (holdTime <= 6000) then
        if 6000 < holdTime then
            changeCount = -50
        end
    else
        changeCount = -10
    end
    local cellData = self.currentPressCell.data
    self:UpdateChoose_material_guids_Table(cellData.id, changeCount)
end

function FoodMakeView:HandleClickMaterial(cellCtl)
    local itemId = cellCtl.data.itemId
    local guid = self:getOneGuidbyItemId(itemId)
    if guid then
        self:UpdateChoose_material_guids_Table(guid, -1)
    end
end

function FoodMakeView:HandleMaterialLongPress(param)
    local item = param[1]
    local cellCtl = param[2]
    local cellData = cellCtl.data
    if not item or not cellData then
        if self.tickMg then
            self.tickMg:ClearTick(self)
            self.tickMg = nil
        end
    else
        self.startPressTime = ServerTime.CurServerTime()
        self.currentPressCell = cellCtl
        if self.tickMg then
            self.tickMg:ClearTick(self)
        else
            self.tickMg = TimeTickManager.Me()
        end
        self.tickMg:CreateTick(0, 100, self.updatePressMaterialCount, self)
    end
end

function FoodMakeView:updatePressMaterialCount()
    local holdTime = ServerTime.CurServerTime() - self.startPressTime
    local changeCount = -1
    if holdTime < 200 then
        return
    end
    if not (3000 < holdTime) or not (holdTime <= 6000) then
        if 6000 < holdTime then
            changeCount = -50
        end
    else
        changeCount = -10
    end
    local guid = self:getOneGuidbyItemId(self.currentPressCell.data.itemId)
    if guid then
        self:UpdateChoose_material_guids_Table(guid, changeCount)
    end
end

function FoodMakeView:getOneGuidbyItemId(itemid)
    for i = 1, #self.choose_material_guids do
        local item = BagData:GetItemByGuid(self.choose_material_guids[i].guid)
        local itemId = item.staticData.id
        if itemid == itemId then
            return self.choose_material_guids[i].guid
        end
    end
    return nil
end

function FoodMakeView:UpdateChoose_material_guids_Table(guid, changeNum, maxCount)
    local mGuids = self.choose_material_guids
    local hasId = false
    local removeIndex = -1
    for i = 1, #mGuids do
        if mGuids[i].guid == guid then
            hasId = true
            local newNum = mGuids[i].num + changeNum
            if maxCount then
                newNum = math.min(maxCount, newNum)
            end
            newNum = math.max(0, newNum)
            if newNum == 0 then
                removeIndex = i
            else
                mGuids[i].num = newNum
            end
        end
    end
    if hasId then
        if removeIndex ~= -1 then
            table.remove(self.choose_material_guids, removeIndex)
        end
    else
        if not (0 < changeNum) then
            return
        end
        table.insert(self.choose_material_guids, { guid = guid, num = changeNum })
    end
    self:PlayChooseBgAnim()
    self:UpdateChoose_material_guids(true)
end

function FoodMakeView:UpdateChoose_material_guids(matchRecipe)
    self.chooseBord:SetActive(0 < #self.choose_material_guids)
    for i = 1, #self.bagCells do
        self.bagCells[i]:UpdateRemoveState(self.choose_material_guids)
    end
    local totallv = 0
    local itemIDCountMap = {}
    TableUtility.TableClear(self.choose_material_itemids)
    for i = 1, #self.choose_material_guids do
        local item = BagData:GetItemByGuid(self.choose_material_guids[i].guid)
        local itemId = item.staticData.id
        itemIDCountMap[itemId] = (itemIDCountMap[itemId] or 0) + self.choose_material_guids[i].num
    end
    TableUtility.TableClear(self.itemIdCountList)
    for k, v in pairs(itemIDCountMap) do
        self.itemIdCountList[#self.itemIdCountList + 1] = { itemId = k, num = v }
    end
    self.materialCtl:ResetDatas(self.itemIdCountList)
    self:UpdateCookInfo(matchRecipe)
    self.matchRecipe = matchRecipe == true
end

function FoodMakeView:UpdateCookInfo(matchRecipe)
    if 0 < #self.choose_material_guids then
        self.cookInfoBord:SetActive(true)
        if self.selectPot then
            if matchRecipe then
                if self.recipeMap then
                    TableUtility.TableClear(self.recipeMap)
                end
                self.recipeMap = FunctionFood.Me():MatchRecipe(self.selectPot, self.itemIdCountList)
            end
            if not self.recipeMap or not (0 < #self.recipeMap) then
                self.listControllerOfRecipes:RemoveAll()
                self:ActiveCookButton(false)
            else
                self.listControllerOfRecipes:ResetDatas(self.recipeMap)
                self:ActiveCookButton(true)
            end
        else
            self.recipeMap = nil
            self.listControllerOfRecipes:RemoveAll()
            self:ActiveCookButton(false)
        end
    else
        self.cookInfoBord:SetActive(false)
    end
    self:UpdateChooseBordPosition()
end

function FoodMakeView:UpdateChooseBordPosition()
    if not self.init_chooseBord then
        self.init_chooseBord = true
        local uicam = NGUIUtil:GetCameraByLayername("UI")
        local gcam = NGUIUtil:GetCameraByLayername("Default")
        local epTrans = Game.Myself.assetRole:GetEP(RoleDefines_EP.Top)
        if epTrans ~= nil then
            local sp_x, sp_y, sp_z = LuaGameObject.WorldToViewportPointByTransform(gcam, epTrans,
                Space.World)
            LuaVector3.Better_Set(tempV3, sp_x, sp_y, sp_z)
            self.chooseBord.transform.position = uicam:ViewportToWorldPoint(tempV3)
        end
    end
    if not self.restrice_chooseBord and self.chooseBord.activeInHierarchy then
        self.restrice_chooseBord = true
        self.panel:ConstrainTargetToBounds(self.chooseBord.gameObject.transform, true)
    end
end

function FoodMakeView:PlayChooseBgAnim()
    self.animCount = 2
    self:_PlayChooseBgAnim()
end

function FoodMakeView:_PlayChooseBgAnim()
    if self.animCount <= 0 then
        return
    end
    TimeTickManager.Me():ClearTick(self, 100)
    TimeTickManager.Me():CreateTickFromTo(0, 0, 0.1, 200,
        function(owner, deltaTime, curValue)
            self:_ScaleTo(curValue)
        end,
        self, 100):SetCompleteFunc(function(owner, id)
        TimeTickManager.Me():CreateTickFromTo(0, 0.1, 0, 200,
            function(owner, deltaTime, curValue)
                self:_ScaleTo(curValue)
            end,
            self, 100):SetCompleteFunc(function(owner, id)
            self.animCount = self.animCount - 1
            self:_PlayChooseBgAnim()
        end)
    end)
end

function FoodMakeView:_ScaleTo(f)
    LuaVector3.Better_Set(tempV3, 1 + f, 1 - f, 1)
    self.chooseBord_Bg1.localScale = tempV3
    self.chooseBord_Bg2.localScale = tempV3
    self.chooseBord_Bg3.localScale = tempV3
end

local tempColor = LuaColor.New(1, 1, 1, 1)

function FoodMakeView:ActiveCookButton(b)
    if self.selectPot then
        self.cookButton:SetActive(true)
    elseif 0 < #self.itemIdCountList then
        self.cookPotNotice:SetActive(true)
    end
    if b then
        LuaColor.Better_Set(tempColor, 1, 1, 1, 1)
        self.cookButton_Sprite.color = tempColor
        LuaColor.Better_Set(tempColor, 0.08627450980392157, 0.4235294117647059, 0.00392156862745098,
            1)
        self.cookButton_Label.effectColor = tempColor
        self.cookButton_Collider.enabled = true
    else
        LuaColor.Better_Set(tempColor, 0.00392156862745098, 0.00784313725490196,
            0.011764705882352941, 1)
        self.cookButton_Sprite.color = tempColor
        LuaColor.Better_Set(tempColor, 0.615686274509804, 0.615686274509804, 0.615686274509804, 1)
        self.cookButton_Label.effectColor = tempColor
        self.cookButton_Collider.enabled = false
    end
end

function FoodMakeView:ChoosePot(index)
    self.selectPot = index
    self:UpdateCookInfo(true)
    self.cookPotNotice:SetActive(false)
    ServiceSceneFoodProxy.Instance:CallSelectCookType(index)
end

function FoodMakeView:DoServerCook()
    if self.recipeMap and 0 < #self.recipeMap then
        self.skipAnim = LocalSaveProxy.Instance:GetSkipAnimation(SKIPTYPE.FoodMake)
        FunctionFood.Me():DoMakeFood(self.selectPot, self.choose_material_guids, self.skipAnim,
            self.recipeMap, not self.matchRecipe)
        self.cacheItemId = Table_Recipe[self.recipeMap[1].recipeId].Product
        self:ClearMaterials()
        self.content:SetActive(false)
    end
end

function FoodMakeView:MapEvent()
    self:AddListenEvt(ItemEvent.ItemUpdate, self.UpdateFoodBag)
    self:AddListenEvt(ServiceEvent.SceneFoodCookStateNtf, self.HandleCookStateChange)
    self:AddListenEvt(FoodEvent.PutMaterials, self.HandlePutMaterials)
    self:AddListenEvt(FoodEvent.FoodGetPopUp_Enter, self.HandleFoodGetEnter)
    self:AddListenEvt(FoodEvent.FoodGetPopUp_Exit, self.HandleFoodGetExit)
    self:AddListenEvt(ServiceUserProxy.RecvLogin, self.CloseSelf)
    self:AddListenEvt(MyselfEvent.TwinActionStart, self.HandleTwinActionStart)
end

function FoodMakeView:HandleTwinActionStart(note)
    self:CloseSelf()
end

function FoodMakeView:HandleCookStateChange(note)
    local server_data = note.body
    local charid = server_data.charid
    local server_CookStateMsg = server_data.state
    if charid ~= Game.Myself.data.id then
        return
    end
    local state = server_CookStateMsg.state
    if state == SceneFood_pb.ECOOKSTATE_COOKING then
        FunctionBGMCmd.Me():PlayUIBgm("cooking", 1)
        return
    end
    if state == SceneFood_pb.ECOOKSTATE_COMPLETE then
        self:UpdateCookInfo()
        local itemData = self.cacheItemId and Table_Item[self.cacheItemId]
        if not itemData or not BagProxy.CheckIsFoodTypeItem(itemData.Type) then
            self.content:SetActive(true)
            return
        end
        self:RemoveDelayCloselt()
        self.delayCloselt = TimeTickManager.Me():CreateOnceDelayTick(8000,
            function(owner, deltaTime)
                self.delayCloselt = nil
                self.content:SetActive(true)
            end,
            self)
        FunctionBGMCmd.Me():StopUIBgm(5, 0.1)
        return
    end
    if state == SceneFood_pb.ECOOKSTATE_PREPAREING and self.skipAnim then
        self.content:SetActive(true)
    end
end

function FoodMakeView:RemoveDelayCloselt()
    if self.delayCloselt then
        self.delayCloselt:Destroy()
        self.delayCloselt = nil
    end
end

function FoodMakeView:HandleFoodGetEnter(note)
    self:RemoveDelayCloselt()
end

function FoodMakeView:HandleFoodGetExit(note)
    self:UpdateFoodBag()
    self.content:SetActive(true)
end

function FoodMakeView:ClearMaterials()
    self.recipeMap = nil
    TableUtility.ArrayClear(self.choose_material_guids)
    self:UpdateChoose_material_guids(false)
end

local foodMaterialDatas = {}

function FoodMakeView:UpdateFoodBag()
    TableUtility.ArrayClear(foodMaterialDatas)
    local datas = BagData:GetItems(GameConfig.FoodPackPage[2])
    if datas and #datas == 0 then
        self.wrapObj:SetActive(false)
        self.noneTip:SetActive(true)
        return
    end
    self.wrapObj:SetActive(true)
    self.noneTip:SetActive(false)
    if not datas then
        self.foodBagCtl:UpdateInfo(foodMaterialDatas)
        return
    end
    for j = 1, #datas do
        table.insert(foodMaterialDatas, datas[j])
    end
    self.foodBagCtl:UpdateInfo(foodMaterialDatas)
end

function FoodMakeView:DoTest()
    local testData = {}
    for i = 1, 5 do
        local index = math.random(1, #foodMaterialDatas)
        table.insert(testData, foodMaterialDatas[index])
    end
    for i = 1, #testData do
        local cellData = testData[i]
        if cellData then
            table.insert(self.choose_material_guids, { guid = cellData.id })
            self:PlayChooseBgAnim()
            self:UpdateChoose_material_guids(true)
        end
    end
    self:DoServerCook()
end

function FoodMakeView:UpdateCookerLevel()
    local cooklv = self.myUserData:Get(UDEnum.COOKER_LV) or 1
    self.cookLevel.text = "Lv." .. cooklv
end

function FoodMakeView:HandlePutMaterials(note)
    local data = note.body
    local recipeSData = data.recipeData.staticData
    local recipeCount = data.matchNum
    TableUtility.ArrayClear(self.choose_material_guids)
    local material = recipeSData.Material
    local m, item = nil
    for i = 1, #material do
        m = material[i]
        if m[1] == 1 then
            local leftNum = m[3] * recipeCount
            for j = 1, #foodMaterialDatas do
                item = foodMaterialDatas[j]
                if item.staticData.id == m[2] then
                    local maxNum = math.min(leftNum, item.num)
                    table.insert(self.choose_material_guids, { guid = item.id, num = maxNum })
                    leftNum = leftNum - maxNum
                    if leftNum <= 0 then
                        break
                    end
                end
            end
        elseif m[1] == 2 then
            local filterItems = {}
            for j = 1, #foodMaterialDatas do
                item = foodMaterialDatas[j]
                if item.staticData.Type == m[2] then
                    table.insert(filterItems, item)
                end
            end
            table.sort(filterItems, FoodMakeView._FliterItemMaterialsSort)
            local leftNum = m[3] * recipeCount
            for j = 1, #filterItems do
                item = filterItems[j]
                local maxNum = math.min(leftNum, item.num)
                table.insert(self.choose_material_guids, { guid = item.id, num = maxNum })
                leftNum = leftNum - maxNum
                if leftNum <= 0 then
                    break
                end
            end
        end
    end
    self.foodTog:Set(true)
    self:ChoosePot(recipeSData.Type)
    local totallv = 0
    local totalCount = 0
    for i = 1, #self.choose_material_guids do
        local guidNum = self.choose_material_guids[i]
        local item2 = BagData:GetItemByGuid(guidNum.guid)
        local itemId = item2.staticData.id
        totalCount = totalCount + guidNum.num
        local materialInfo = FoodProxy.Instance:Get_MaterialExpInfo(itemId)
        if materialInfo then
            totallv = materialInfo.level * guidNum.num + totallv
        else
            totallv = totallv + guidNum.num
        end
    end
    if 0 < totalCount then
        local avgmateriallv = totallv / totalCount
        TableUtility.TableClear(self.recipeMap)
        self.recipeMap[1] = {
            recipeId = recipeSData.id,
            num = recipeCount,
            avgMatLevel = avgmateriallv
        }
        self:UpdateChoose_material_guids(false)
    end
end

function FoodMakeView._FliterItemMaterialsSort(a, b)
    return a.staticData.id < b.staticData.id
end

local rot_V3 = LuaVector3()

function FoodMakeView:PreView()
    local myTrans = Game.Myself.assetRole.completeTransform
    if myTrans then
        LuaVector3.Better_Set(rot_V3, CameraConfig.FoodMake_Rotation_OffsetX,
            CameraConfig.FoodMake_Rotation_OffsetY, 0)
        self:CameraFaceTo(myTrans, CameraConfig.FoodMake_ViewPort, nil, nil, rot_V3)
    end
    FunctionSystem.InterruptMyself()
    Game.Myself:Client_PauseIdleAI()
end

function FoodMakeView:OnEnter()
    FoodMakeView.super.OnEnter(self)
    self:PreView()
    ServiceSceneFoodProxy.Instance:CallPrepareCook(true)
    self.myUserData = Game.Myself.data.userdata
    if FunctionFirstTime.Me():IsFirstTime(UserEvent_pb.EFIRSTACTION_COOKFOOD - 1) == true then
        self.skipButton:SetActive(false)
    else
        self.skipButton:SetActive(true)
    end
    self:UpdateFoodBag()
    self:UpdateCookerLevel()
    FunctionBGMCmd.Me():PlayUIBgm("cook_wait", 0)
end

function FoodMakeView:OnExit()
    FoodMakeView.super.OnExit(self)
    Game.Myself:Client_ResumeIdleAI()
    self:CameraReset()
    self:ClearMaterials()
    ServiceSceneFoodProxy.Instance:CallPrepareCook(false)
    local fake_msg = { state = SceneFood_pb.ECOOKSTATE_NONE }
    FunctionFood.Me():UpdateMakeState(Game.Myself.data.id, fake_msg);
    ((FunctionBGMCmd.Me())):StopUIBgm()
    self.foodBagCtl:Destroy()
    if self.lt then
        self.lt:cancel()
        self.lt = nil
    end
    self:RemoveDelayCloselt()
end
