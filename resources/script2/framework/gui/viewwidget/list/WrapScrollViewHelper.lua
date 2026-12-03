-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/ViewWidget/List/WrapScrollViewHelper.txt

autoImport("WrapScrollView")
WrapScrollViewHelper = class("WrapScrollViewHelper")

function WrapScrollViewHelper:ctor(control, cellRid, scrollViewObj, tableObj, maxShowNum,
    onMoveCallBack)
    self.scrollView = scrollViewObj:GetComponent(UIScrollView)
    self.table = tableObj:GetComponent(UITable)
    self.maxShowNum = maxShowNum
    self.cellCtrlMap = {}
    for i = 1, maxShowNum do
        local obj = self:LoadCellPfb(cellRid)
        local cellCtrl = control.new(obj)
        local name = obj.name .. i
        obj.name = name
        obj.transform.localPosition = LuaGeometry.GetTempVector3(0, -i, 0)
        self.cellCtrlMap[name] = cellCtrl
    end
    self.wrapScrollView = WrapScrollView.new(self.scrollView, self.table)
    local activeH = Game.GameObjectUtil:GetUIActiveHeight(self.scrollView.gameObject)
    local topOffSetValue = 300 * activeH / 720
    local bottomOffSetValue = 600 * activeH / 720
    self.wrapScrollView:Init(maxShowNum, 0, topOffSetValue, bottomOffSetValue)

    function self.wrapScrollView.onInitializeItem(name, index)
        local cellCtrl = self.cellCtrlMap[name]
        if cellCtrl then
            cellCtrl:SetData(self.data[index])
        end
    end

    self.wrapScrollView.onMoveCallBack = onMoveCallBack
end

function WrapScrollViewHelper:UpdateInfo(datas, isLock)
    self.data = datas
    local lastDataCount = self.dataCount
    self.dataCount = #datas
    if isLock then
        if lastDataCount and lastDataCount ~= 0 and lastDataCount == self.dataCount then
            self.wrapScrollView:SelfMinusIndex()
        end
    else
        self.wrapScrollView:RefreshPosByIndex(self.dataCount)
        self.wrapScrollView:SetIndex(self.dataCount)
    end
    self.wrapScrollView:SetTotalCount(self.dataCount)
end

function WrapScrollViewHelper:ResetPosition(datas)
    self.data = datas
    self.dataCount = #datas
    self.wrapScrollView:RefreshByIndex(self.dataCount)
    self.wrapScrollView:SetIndex(self.dataCount)
    self.wrapScrollView:SetTotalCount(self.dataCount)
    self.table:Reposition()
    self.scrollView:ResetPosition()
end

function WrapScrollViewHelper:AddEventListener(eventType, handler, handlerOwner)
    for k, v in pairs(self.cellCtrlMap) do
        v:AddEventListener(eventType, handler, handlerOwner)
    end
end

function WrapScrollViewHelper:GetIsMoveToFirst()
    local first = self.wrapScrollView.currentList[1]
    local cellCtrl = self.cellCtrlMap[first.gameObject.name]
    if cellCtrl then
        return cellCtrl:CheckMoveToFirst()
    else
        return
    end
end

function WrapScrollViewHelper:LoadCellPfb(cellRid)
    local cellpfb = Game.AssetManager_UI:CreateAsset(cellRid)
    if cellpfb == nil then
        error("can not find cellpfb" .. cName)
    end
    cellpfb.transform:SetParent(self.table.transform, false)
    cellpfb.transform.localScale = LuaGeometry.GetTempVector3(1, 1, 1)
    return cellpfb
end

function WrapScrollViewHelper:GetCells()
    return self.cellCtrlMap
end

function WrapScrollViewHelper:__OnViewDestroy()
    if self.wrapScrollView ~= nil then
        self.wrapScrollView:__OnViewDestroy()
    end
end
