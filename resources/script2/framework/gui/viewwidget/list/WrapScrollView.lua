-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/ViewWidget/List/WrapScrollView.txt

WrapScrollView = class("WrapScrollView")
local x, y, z, Ax, Ay, Az, Bx, By, Bz = nil
local tempVec = LuaVector3.Zero()
local CalculateRelativeWidgetBounds = NGUIMath.CalculateRelativeWidgetBounds
local GetLocalPosition = LuaGameObject.GetLocalPosition

function WrapScrollView:ctor(scrollView, table)
    self.scrollView = scrollView
    self.scrollViewTrans = scrollView.transform
    self.isVertically = scrollView.canMoveVertically
    local panel = scrollView:GetComponent(UIPanel)
    if self.isVertically then
        self.panelFinalClipRegion = math.abs(panel.finalClipRegion.y)
    else
        self.panelFinalClipRegion = math.abs(panel.finalClipRegion.x)
    end
    self.tableTrans = table.transform
    if self.isVertically then
        self.tablePadding = table.padding.y
    else
        self.tablePadding = table.padding.x
    end
    table.onCustomSort = WrapScrollView._SortByPos
    self.currentList = {}
    self.tempList = {}
    local childCount = self.tableTrans.childCount
    if not (0 < childCount) then
        self.lastAxis = self:_GetLocalAxis(self.scrollViewTrans)

        function self.scrollView.onMomentumMove()
            local currentAxis = self:_GetLocalAxis(self.scrollViewTrans)
            local relative = currentAxis - self.lastAxis
            if relative ~= 0 then
                self:CheckScrollView(relative)
            end
            self.lastAxis = currentAxis
        end

        return
    end
    for i = 0, childCount - 1 do
        TableUtility.ArrayPushBack(self.currentList, self.tableTrans:GetChild(i))
    end
    self.lastAxis = self:_GetLocalAxis(self.scrollViewTrans)

    function self.scrollView.onMomentumMove()
        local currentAxis = self:_GetLocalAxis(self.scrollViewTrans)
        local relative = currentAxis - self.lastAxis
        if relative ~= 0 then
            self:CheckScrollView(relative)
        end
        self.lastAxis = currentAxis
    end
end

function WrapScrollView:Init(maxShowNum, totalCount, topOffSetValue, bottomOffSetValue)
    self.index = maxShowNum
    self.maxShowNum = maxShowNum
    self.totalCount = totalCount
    self.topOffSetValue = topOffSetValue
    self.bottomOffSetValue = bottomOffSetValue
end

function WrapScrollView:SetIndex(index)
    self.index = index
end

function WrapScrollView:SelfMinusIndex()
    self.index = self.index - 1
end

function WrapScrollView:SetTotalCount(totalCount)
    self.totalCount = totalCount
end

function WrapScrollView:RefreshPosByIndex(index)
    local currentTrans, lastTrans, currentHeight, lastHeight = nil
    local scrollViewTrans = self.scrollViewTrans
    for i = 1, #self.currentList do
        currentTrans = self.currentList[i]
        if i == 1 then
            lastHeight = CalculateRelativeWidgetBounds(scrollViewTrans, currentTrans, false, true).size.y
                / 2
        end
        if self.onInitializeItem then
            self.onInitializeItem(currentTrans.gameObject.name, index - i + 1)
        end
        if i == 1 then
            currentHeight = CalculateRelativeWidgetBounds(scrollViewTrans, currentTrans, false, true).size.y
                / 2
            local offset = currentHeight - lastHeight
            tempVec[2] = self:_GetLocalAxis(currentTrans) - offset
            currentTrans.localPosition = tempVec
        else
            lastTrans = self.currentList[i - 1]
            currentHeight = CalculateRelativeWidgetBounds(scrollViewTrans, currentTrans, false, true).size.y
                / 2
            lastHeight = CalculateRelativeWidgetBounds(scrollViewTrans, lastTrans, false, true).size.y
                / 2
            tempVec[2] = self:_GetLocalAxis(lastTrans) - lastHeight - currentHeight
                - self.tablePadding
            currentTrans.localPosition = tempVec
        end
    end
end

function WrapScrollView:RefreshByIndex(index)
    for i = 1, #self.currentList do
        tempVec[2] = -i
        self.currentList[i].localPosition = tempVec
        if self.onInitializeItem then
            self.onInitializeItem(self.currentList[i].gameObject.name, index - i + 1)
        end
    end
end

function WrapScrollView:CheckScrollView(relative)
    if self.currentList == nil or #self.currentList == 0 then
        return
    end
    self:_SortListByPos()
    TableUtility.ArrayClear(self.tempList)
    local isVertically = self.isVertically
    local borderValue2, scrollViewAxis2, tableAxis2, currentTrans2, currentHeight2, previousHeight2, lastTrans, lastHeight
    if not isVertically or not (0 < relative) then
        if isVertically or not (relative < 0) then
            local borderValue, scrollViewAxis, tableAxis, currentTrans, currentHeight, previousHeight, firstTrans, firstHeight
            if not isVertically or not (relative < 0) then
                if not isVertically and 0 < relative then
                    borderValue = nil
                    scrollViewAxis = self:_GetLocalAxis(self.scrollViewTrans)
                    tableAxis = self:_GetLocalAxis(self.tableTrans)
                    for i = #self.currentList, 1, -1 do
                        if isVertically and -self.bottomOffSetValue < borderValue then
                            break
                        end
                        TableUtility.ArrayPushBack(self.tempList, self.currentList[i])
                    end
                    currentTrans, currentHeight, previousHeight = nil
                    firstTrans = self.currentList[1]
                    firstHeight = CalculateRelativeWidgetBounds(self.scrollViewTrans, firstTrans,
                            false, true).size.y
                        / 2
                    for i2 = 1, #self.tempList do
                        if self.index >= self.totalCount then
                            break
                        end
                        self.index = self.index + 1
                        currentTrans = self.tempList[i2]
                        if self.onInitializeItem then
                            self.onInitializeItem(currentTrans.gameObject.name, self.index)
                        end
                        if isVertically then
                            currentHeight = CalculateRelativeWidgetBounds(self.scrollViewTrans,
                                    currentTrans, false, true).size.y
                                / 2
                            if i2 == 1 then
                                tempVec[2] = currentHeight + firstHeight
                                    + self:_GetLocalAxis(firstTrans) + self.tablePadding
                            else
                                tempVec[2] = currentHeight + previousHeight
                                    + self:_GetLocalAxis(self.tempList[i2 - 1]) + self.tablePadding
                            end
                            currentTrans.localPosition = tempVec
                            previousHeight = currentHeight
                        end
                    end
                end
            else
                borderValue = nil
                scrollViewAxis = self:_GetLocalAxis(self.scrollViewTrans)
                tableAxis = self:_GetLocalAxis(self.tableTrans)
                for i = #self.currentList, 1, -1 do
                    if isVertically and -self.bottomOffSetValue < borderValue then
                        break
                    end
                    TableUtility.ArrayPushBack(self.tempList, self.currentList[i])
                end
                currentTrans, currentHeight, previousHeight = nil
                firstTrans = self.currentList[1]
                firstHeight = CalculateRelativeWidgetBounds(self.scrollViewTrans, firstTrans, false,
                        true).size.y
                    / 2
                for i2 = 1, #self.tempList do
                    if self.index >= self.totalCount then
                        break
                    end
                    self.index = self.index + 1
                    currentTrans = self.tempList[i2]
                    if self.onInitializeItem then
                        self.onInitializeItem(currentTrans.gameObject.name, self.index)
                    end
                    if isVertically then
                        currentHeight = CalculateRelativeWidgetBounds(self.scrollViewTrans,
                                currentTrans, false, true).size.y
                            / 2
                        if i2 == 1 then
                            tempVec[2] = currentHeight + firstHeight
                                + self:_GetLocalAxis(firstTrans) + self.tablePadding
                        else
                            tempVec[2] = currentHeight + previousHeight
                                + self:_GetLocalAxis(self.tempList[i2 - 1]) + self.tablePadding
                        end
                        currentTrans.localPosition = tempVec
                        previousHeight = currentHeight
                    end
                end
            end
        else
            borderValue2 = nil
            scrollViewAxis2 = self:_GetLocalAxis(self.scrollViewTrans)
            tableAxis2 = self:_GetLocalAxis(self.tableTrans)
            for i = 1, #self.currentList do
                if isVertically and borderValue2 < self.topOffSetValue then
                    break
                end
                TableUtility.ArrayPushBack(self.tempList, self.currentList[i])
            end
            currentTrans2, currentHeight2, previousHeight2 = nil
            lastTrans = self.currentList[#self.currentList]
            lastHeight = CalculateRelativeWidgetBounds(self.scrollViewTrans, lastTrans, false, true).size.y
                / 2
            for i2 = 1, #self.tempList do
                if self.index <= self.maxShowNum then
                    break
                end
                self.index = self.index - 1
                currentTrans2 = self.tempList[i2]
                if self.onInitializeItem then
                    self.onInitializeItem(currentTrans2.gameObject.name,
                        self.index - self.maxShowNum + 1)
                end
                if self.isVertically then
                    currentHeight2 = CalculateRelativeWidgetBounds(self.scrollViewTrans,
                            currentTrans2, false, true).size.y
                        / 2
                    if i2 == 1 then
                        tempVec[2] = self:_GetLocalAxis(lastTrans) - currentHeight2 - lastHeight
                            - self.tablePadding
                    else
                        tempVec[2] = self:_GetLocalAxis(self.tempList[i2 - 1]) - currentHeight2
                            - previousHeight2 - self.tablePadding
                    end
                    currentTrans2.localPosition = tempVec
                    previousHeight2 = currentHeight2
                end
            end
        end
    else
        borderValue2 = nil
        scrollViewAxis2 = self:_GetLocalAxis(self.scrollViewTrans)
        tableAxis2 = self:_GetLocalAxis(self.tableTrans)
        for i = 1, #self.currentList do
            if isVertically and borderValue2 < self.topOffSetValue then
                break
            end
            TableUtility.ArrayPushBack(self.tempList, self.currentList[i])
        end
        currentTrans2, currentHeight2, previousHeight2 = nil
        lastTrans = self.currentList[#self.currentList]
        lastHeight = CalculateRelativeWidgetBounds(self.scrollViewTrans, lastTrans, false, true).size.y
            / 2
        for i2 = 1, #self.tempList do
            if self.index <= self.maxShowNum then
                break
            end
            self.index = self.index - 1
            currentTrans2 = self.tempList[i2]
            if self.onInitializeItem then
                self.onInitializeItem(currentTrans2.gameObject.name,
                    self.index - self.maxShowNum + 1)
            end
            if self.isVertically then
                currentHeight2 = CalculateRelativeWidgetBounds(self.scrollViewTrans, currentTrans2,
                        false, true).size.y
                    / 2
                if i2 == 1 then
                    tempVec[2] = self:_GetLocalAxis(lastTrans) - currentHeight2 - lastHeight
                        - self.tablePadding
                else
                    tempVec[2] = self:_GetLocalAxis(self.tempList[i2 - 1]) - currentHeight2
                        - previousHeight2 - self.tablePadding
                end
                currentTrans2.localPosition = tempVec
                previousHeight2 = currentHeight2
            end
        end
    end
    if self.onMoveCallBack then
        self.onMoveCallBack()
    end
end

function WrapScrollView:_GetLocalAxis(trans)
    x, y, z = GetLocalPosition(trans)
    if self.isVertically then
        return y
    else
        return x
    end
end

function WrapScrollView:_SortListByPos()
    table.sort(self.currentList,
        function(transA, transB)
            Ax, Ay, Az = GetLocalPosition(transA)
            Bx, By, Bz = GetLocalPosition(transB)
            if self.isVertically then
                return Ay > By
            else
                return Ax > Bx
            end
        end)
end

function WrapScrollView._SortByPos(transA, transB)
    Ax, Ay, Az = GetLocalPosition(transA)
    Bx, By, Bz = GetLocalPosition(transB)
    return WrapScrollView._CompareTo(By, Ay)
end

function WrapScrollView._CompareTo(valueA, valueB)
    if valueB < valueA then
        return 1
    end
    return valueA < valueB and -1 or 0
end

function WrapScrollView:__OnViewDestroy()
    if self.scrollView ~= nil then
        self.scrollView.onMomentumMove = nil
    end
end
