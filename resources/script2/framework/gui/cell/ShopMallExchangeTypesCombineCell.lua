-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ShopMallExchangeTypesCombineCell.txt

local baseCell = autoImport("BaseCell")
ShopMallExchangeTypesCombineCell = class("ShopMallExchangeTypesCombineCell", baseCell)
autoImport("ShopMallExchangeTypesCell")

function ShopMallExchangeTypesCombineCell:Init()
    self:FindObjs()
    self:InitShow()
end

function ShopMallExchangeTypesCombineCell:FindObjs()
    self.fahterObj = self:FindGO("FatherTypes")
    self.fatherSprite = self.fahterObj:GetComponent(UIMultiSprite)
    self.fatherLabel = self:FindComponent("Label", UILabel, self.fatherSprite.gameObject)
    self.tweenPlay = self.fahterObj:GetComponent(UIPlayTween)
    self.fatherSymbol = self:FindGO("Symbol", self.fahterObj)
    self.childBg = self:FindComponent("ChildBg", UISprite)
end

function ShopMallExchangeTypesCombineCell:InitShow()
    self.fatherCell = ShopMallExchangeTypesCell.new(self.fahterObj)
    self.fatherCell:AddEventListener(MouseEvent.MouseClick, self.ClickFather, self)
    local grid = self:FindComponent("ChildTypes", UIGrid)
    self.childCtl = UIGridListCtrl.new(grid, ShopMallExchangeTypesCell, "ShopMallExchangeTypesCell")
    self.childCtl:AddEventListener(MouseEvent.MouseClick, self.ClickChild, self)
    self.childSpace = grid.cellHeight
    self.animDir = false
end

function ShopMallExchangeTypesCombineCell:ClickFather(cellCtl, isOpen)
    if not isOpen or not self.animDir then
        self:PlayAnim(not self.animDir)
    end
    self:SetChoose(true)
    self:PassEvent(ShopMallEvent.ExchangeClickFatherTypes, { combine = self, cellCtl = cellCtl })
    local childData
    if cellCtl.data and childData == nil then
        self:PassEvent(MouseEvent.MouseClick, cellCtl)
    end
end

function ShopMallExchangeTypesCombineCell:ClickChild(cellCtl)
    if cellCtl == self.nowChild then
        self:PassEvent(MouseEvent.MouseClick, cellCtl)
        return
    end
    if self.nowChild then
        self.nowChild:SetChoose(false)
    end
    cellCtl:SetChoose(true)
    self.nowChild = cellCtl
    self:PassEvent(MouseEvent.MouseClick, cellCtl)
end

function ShopMallExchangeTypesCombineCell:SetData(data)
    self.data = data
    if not data then
        return
    end
    self.fatherCell:SetData(data)
    do
        local childData = ShopMallProxy.Instance:GetExchangeBuyChildTypes(data.id)
        self.childCtl:ResetDatas(childData)
        if not childData or not (0 < #childData) then
            self:Hide(self.childBg)
            self:Hide(self.fatherSymbol)
        else
            self:Show(self.childBg)
            self:Show(self.fatherSymbol)
            self.childBg.height = 88 + self.childSpace * #childData
        end
    end
end

function ShopMallExchangeTypesCombineCell:CancelChildChoose()
    if self.nowChild then
        self.nowChild:SetChoose(false)
        self.nowChild = nil
    end
end

function ShopMallExchangeTypesCombineCell:SetChoose(choose)
    self.fatherSprite.CurrentState = choose and 1 or 0
    self.fatherLabel.effectColor = choose
        and Color(0.6235294117647059, 0.30980392156862746, 0.03529411764705882)
        or Color(0.11372549019607843, 0.17647058823529413, 0.4627450980392157)
    if self.nowChild then
        self.nowChild:SetChoose(false)
        self.nowChild = nil
    end
end

function ShopMallExchangeTypesCombineCell:PlayAnim(forward)
    self.animDir = forward
    self.tweenPlay:Play(forward)
end
