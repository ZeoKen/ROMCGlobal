-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/ViewWidget/List/WrapTagListCtrl.txt

autoImport("WrapListCtrl")
WrapTagListCtrl = class("WrapTagListCtrl", WrapListCtrl)
WrapTagListCtrl.ClickFoldTag = "WrapTagListCtrl_ClickFoldTag"

function WrapTagListCtrl:OnInit()
    WrapTagListCtrl.super.OnInit(self)
    self:AddEventListener(WrapTagListCtrl.ClickFoldTag, self.HandleClickFoldTag, self)
    self.listTagStatus = {}
    self.listSubTags = {}
    self.listAutoRemoveSubTagsFlag = {}
    self.tagItemsNumCache = {}
    self.realDataList = {}
end

function WrapTagListCtrl:SetTagList(listTags, funcGetTagDatas, ownerFuncGetTagDatas)
    self.curMaxIndex = 0
    for i = 1, #listTags do
        self.curMaxIndex = self.curMaxIndex + 1
        listTags[i].tagID = listTags[i].staticId or "TagID_" .. self.curMaxIndex
        listTags[i].isTag = true
    end
    self.listTags = listTags
    self.funcGetTagDatas = funcGetTagDatas
    self.ownerFuncGetTagDatas = ownerFuncGetTagDatas
    TableUtility.TableClear(self.listSubTags)
    TableUtility.TableClear(self.tagItemsNumCache)
    TableUtility.TableClear(self.listTagStatus)
    TableUtility.TableClear(self.listAutoRemoveSubTagsFlag)
end

function WrapTagListCtrl:SetColNum(colNum)
    self.colNum = colNum
end

function WrapTagListCtrl:SetSubTagList(parentTagID, listSubTags, autoRemoveSubTags)
    local subTag = nil
    for i = 1, #listSubTags do
        self.curMaxIndex = self.curMaxIndex + 1
        subTag = listSubTags[i]
        subTag.tagID = subTag.staticId or "TagID_" .. self.curMaxIndex
        subTag.parentTagID = parentTagID
        subTag.isTag = true
    end
    self.listSubTags[parentTagID] = listSubTags
    self.listAutoRemoveSubTagsFlag[parentTagID] = autoRemoveSubTags
end

function WrapTagListCtrl:HandleClickFoldTag(cellData)
    if cellData.isTag then
        self:SetTagOpen(cellData.tagID, not cellData.isTagOpen)
        return
    end
    redlog("Cell is not a tag!")
end

function WrapTagListCtrl:ResetTagStatus()
    TableUtility.TableClear(self.listTagStatus)
    if not self.listTags then
        self:UpdateList(true)
        return
    end
    for i = 1, #self.listTags do
        self.listTags[i].isTagOpen = true
    end
    self:UpdateList(true)
end

function WrapTagListCtrl:IsTagOpen(tagID)
    local isOpen = self.listTagStatus[tagID]
    return isOpen == nil or isOpen
end

function WrapTagListCtrl:SetTagOpen(tagID, isOpen, doNotRefresh)
    if self:IsTagOpen(tagID) == isOpen then
        return
    end
    self.listTagStatus[tagID] = isOpen
    if not doNotRefresh then
        self:UpdateList(false)
    end
end

function WrapTagListCtrl:GetTagItemsNum(tagData)
    if not self.funcGetTagDatas or not self.ownerFuncGetTagDatas then
        return 0
    end
    local categoryCache = self.tagItemsNumCache[self.category.staticData.id]
    if not categoryCache then
        categoryCache = {}
        self.tagItemsNumCache[self.category.staticData.id] = categoryCache
    end
    if categoryCache[tagData.tagID] then
        return categoryCache[tagData.tagID]
    end
    if not self.listAutoRemoveSubTagsFlag[tagData.tagID] then
        local listSubTags = self.listSubTags[tagData.tagID]
        if listSubTags then
            local totalNum = 0
            for i = 1, #listSubTags do
                totalNum = totalNum + self:GetTagItemsNum(listSubTags[i])
            end
            categoryCache[tagData.tagID] = totalNum
            return totalNum
        end
    end
    local itemsInTag, isTag = self.funcGetTagDatas(self.ownerFuncGetTagDatas, tagData)
    if isTag then
        local totalNum = 0
        for i = 1, #itemsInTag do
            totalNum = totalNum + self:GetTagItemsNum(itemsInTag[i])
        end
        categoryCache[tagData.tagID] = nil
        return totalNum
    end
    local itemNum = itemsInTag and #itemsInTag or 0
    categoryCache[tagData.tagID] = itemNum
    return itemNum
end

function WrapTagListCtrl:ClearTagNumCache(tagID)
    local categoryCache = self.tagItemsNumCache[self.category.staticData.id]
    if categoryCache then
        categoryCache[tagID] = nil
    end
end

function WrapTagListCtrl:ReUnitDataForCell(datas)
    local colNum = self.colNum or 1
    if not colNum or colNum < 2 then
        return datas
    end
    if self.unitData then
        TableUtility.ArrayClear(self.unitData)
    else
        self.unitData = {}
    end
    if not datas or not (0 < #datas) then
        return self.unitData
    end
    for i = 1, #datas do
        if datas[i].isTag then
            self.unitData[#self.unitData + 1] = datas[i]
        else
            local list = self.unitData[#self.unitData]
            if list.isTag or colNum <= #list then
                list = {}
                self.unitData[#self.unitData + 1] = list
            end
            list[#list + 1] = datas[i]
        end
    end
    return self.unitData
end

function WrapTagListCtrl:UpdateList(isLayOut)
    TableUtility.ArrayClear(self.realDataList)
    for i = 1, #self.listTags do
        self:AddTagItems(self.realDataList, self.listTags[i])
    end
    WrapTagListCtrl.super.ResetDatas(self, self:ReUnitDataForCell(self.realDataList), isLayOut)
end

function WrapTagListCtrl:ResetDatas(datas, isLayOut)
    redlog("Don't call ResetDatas() in WrapTagListCtrl! Use SetTagList() and SetSubTagList() to reset datas.")
end

function WrapTagListCtrl:AddTagItems(targatList, tagData)
    if not self.funcGetTagDatas or not self.ownerFuncGetTagDatas then
        return
    end
    tagData.isTagOpen = self:IsTagOpen(tagData.tagID)
    if self.listAutoRemoveSubTagsFlag[tagData.tagID] then
        self.listSubTags[tagData.tagID] = nil
        self.listAutoRemoveSubTagsFlag[tagData.tagID] = nil
    end
    local listSubTags = self.listSubTags[tagData.tagID]
    if listSubTags then
        if not (0 < #listSubTags) or not (0 < self:GetTagItemsNum(tagData)) then
            return
        end
        targatList[#targatList + 1] = tagData
        if not tagData.isTagOpen then
            return
        end
        for i = 1, #listSubTags do
            self:AddTagItems(targatList, listSubTags[i])
        end
        return
    end
    local itemsInTag, isSubTag = self.funcGetTagDatas(self.ownerFuncGetTagDatas, tagData)
    if not itemsInTag or not (0 < #itemsInTag) then
        return
    end
    if isSubTag then
        self:SetSubTagList(tagData.tagID, itemsInTag, true)
        if not (0 < self:GetTagItemsNum(tagData)) then
            return
        end
        targatList[#targatList + 1] = tagData
        if not tagData.isTagOpen then
            return
        end
        for i = 1, #itemsInTag do
            self:AddTagItems(targatList, itemsInTag[i])
        end
        return
    end
    targatList[#targatList + 1] = tagData
    if not tagData.isTagOpen then
        return
    end
    for i = 1, #itemsInTag do
        targatList[#targatList + 1] = itemsInTag[i]
    end
end
