-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Home/HomeMakeView.txt

autoImport("BaseView")
autoImport("HomeMakeCell")
HomeMakeView = class("HomeMakeView", BaseView)
HomeMakeView.ViewType = UIViewType.NormalLayer
HomeMakeView.PosConfig = { LeftGrid = Vector3(-372, 0, 0), MidGrid = Vector3.zero }
local HomeMake_BagCheckTypes, bagProxy = nil

function HomeMakeView:Init()
    self:InitView()
    self:MapEvent()
    HomeMake_BagCheckTypes = BagProxy.Instance:Get_PackageMaterialCheck_BagTypes(BagProxy.MaterialCheckBag_Type.Produce)
    bagProxy = BagProxy.Instance
end

function HomeMakeView:InitView()
    self.mainBord = self:FindGO("MainBord")
    self.blackBg = self:FindComponent("BlackBg", UISprite)
    self.scrollView = self:FindComponent("ScrollView", UIScrollView)
    self.grid = self:FindComponent("HomeMakeGrid", UIGrid)
    self.homeMakeCtl = UIGridListCtrl.new(self.grid, HomeMakeCell, "HomeMakeCell")
    self.homeMakeCtl:AddEventListener(MouseEvent.MouseClick, self.ClickCombine, self)
    self.homeMakeCtl:AddEventListener(HomeMakeCell.ClickMaterial, self.ClickMaterial, self)
    self.homeMakeCtl:AddEventListener(HomeMakeCell.ClickToItem, self.ClickMaterial, self)
end

function HomeMakeView:ShowHomeMakeItemTip(data, obj)
    if data == self.chooseData then
        self.chooseData = nil
        TipManager.Instance:CloseItemTip()
    else
        self.chooseData = data

        local function callback()
            self.chooseData = nil
        end

        local tipData = {
            itemdata = data,
            funcConfig = {},
            callback = callback,
            ignoreBounds = { obj }
        }
        local stick = UIUtil.GetAllComponentInChildren(obj, UIWidget)
        self:ShowItemTip(tipData, stick, NGUIUtil.AnchorSide.Left, { 300, 0 })
    end
end

function HomeMakeView:UpdateDatas(datas)
    if not datas then
        datas = {}
    end
    table.sort(datas, HomeMakeView.SortHomeData)
    self.homeMakeCtl:ResetDatas(datas)
end

function HomeMakeView.SortHomeData(a, b)
    local ComposeID = a.staticData.ComposeID
    local bComposeId = b.staticData.ComposeID
    if ComposeID and bComposeId and ComposeID ~= bComposeId then
        local Table_Compose2 = Table_Compose[ComposeID]
        local bCData = Table_Compose[bComposeId]
        if Table_Compose2 and bCData then
            local aCanCompose = true
            local bCanCompose = true
            for i = 1, #Table_Compose2.BeCostItem do
                local material = Table_Compose2.BeCostItem[i]
                local num = bagProxy:GetItemNumByStaticID(material.id, HomeMake_BagCheckTypes)
                if num < material.num then
                    aCanCompose = false
                    break
                end
            end
            for i = 1, #bCData.BeCostItem do
                local material = bCData.BeCostItem[i]
                local num = bagProxy:GetItemNumByStaticID(material.id, HomeMake_BagCheckTypes)
                if num < material.num then
                    bCanCompose = false
                    break
                end
            end
            if aCanCompose ~= bCanCompose then
                return aCanCompose
            end
            local id = Table_Compose2.Product.id
            local bProduce = bCData.Product.id
            if id and bProduce and id ~= bProduce then
                local Table_Item2 = Table_Item[id]
                local bPItem = Table_Item[bProduce]
                if Table_Item2
                    and bPItem
                    and Table_Item2.AdventureValue
                    and 0 < Table_Item2.AdventureValue
                    and bPItem.AdventureValue
                    and 0 < bPItem.AdventureValue
                    and Table_Item2.AdventureValue ~= bPItem.AdventureValue then
                    return Table_Item2.AdventureValue < bPItem.AdventureValue
                end
            end
        end
    end
    if a.staticData.Quality == b.staticData.Quality then
        return a.staticData.id > b.staticData.id
    else
        return a.staticData.Quality > b.staticData.Quality
    end
end

function HomeMakeView:PlayPicMakeAnim()
    self:ActiveView(false)
    TimeTickManager.Me():ClearTick(self)
    TimeTickManager.Me():CreateOnceDelayTick(4000,
        function(owner, deltaTime)
            self:HomeMakeDone()
        end,
        self)
end

function HomeMakeView:HomeMakeDone()
    FunctionVisitNpc.Me():AccessTarget(self.npcinfo)
    self:CloseSelf()
end

function HomeMakeView:MapEvent()
    self:AddListenEvt(ItemEvent.ItemUpdate, self.HandleUpdateMaterial)
end

function HomeMakeView:HandleUpdateMaterial(note)
    local cells = self.homeMakeCtl:GetCells()
    for i = 1, #cells do
        cells[i]:Refresh()
    end
end

function HomeMakeView:OnEnter()
    HomeMakeView.super.OnEnter(self)
    local viewdata = self.viewdata.viewdata
    if not viewdata then
        self:UpdateDatas(self.datas)
        return
    end
    if type(viewdata) == "number" then
        if self.datas == nil then
            self.datas = {}
        end
        self.datas.composeId = viewdata
    else
        self.datas = viewdata.datas
        self.npcinfo = viewdata.npcdata
    end
    self:UpdateDatas(self.datas)
end

function HomeMakeView:OnShow()
    self.scrollView:ResetPosition()
end

function HomeMakeView:OnExit()
    HomeMakeView.super.OnExit(self)
    local cells = self.homeMakeCtl:GetCells()
    for i = 1, #cells do
        cells[i]:OnRemove()
    end
end
