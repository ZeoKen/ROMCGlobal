-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/MainSubviews/MainViewAddTrace.txt

MainViewAddTrace = class("MainViewAddTrace", SubView)
MainViewAddTrace.TraceMaxNum = 10

function MainViewAddTrace:Init()
    self:MapEvent()
    self:UpdateTraceList()
end

function MainViewAddTrace:UpdateTraceList()
    local items = MyselfProxy.Instance:GetTraceItems()
    for i = 1, #items do
        self:AddOrUpdateTraceItem(items[i].itemid, items[i].monsterid)
    end
end

function MainViewAddTrace:MapEvent()
    self:AddListenEvt(ServiceEvent.NUserQueryTraceList, self.HandQueryTraceList)
    self:AddListenEvt(ItemEvent.ItemUpdate, self.HandleItemUpdate)
    self:AddListenEvt(MainViewEvent.AddItemTrace, self.HandleAddItemTrace)
    self:AddListenEvt(MainViewEvent.CancelItemTrace, self.HandCancelTrace)
end

function MainViewAddTrace:HandQueryTraceList(note)
    self:UpdateTraceList()
end

function MainViewAddTrace:HandleItemUpdate(note)
    self:UpdateTraceList()
end

function MainViewAddTrace:HandleAddItemTrace(note)
    local datas = note.body
    for i = 1, #datas do
        self:AddOrUpdateTraceItem(datas[i].itemid, datas[i].monsterid, true)
    end
end

function MainViewAddTrace:HandCancelTrace(note)
    local ids = note.body
    if type(ids) == "number" then
        ids = { ids }
    end
    for i = 1, #ids do
        QuestProxy.Instance:RemoveTraceCell(QuestDataType.QuestDataType_ITEMTR, ids[i])
    end
    ServiceNUserProxy.Instance:CallUpdateTraceList(nil, ids)
end

function MainViewAddTrace:AddOrUpdateTraceItem(itemid, monsterid, withTip)
    if not monsterid then
        local odata = GainWayTipProxy.Instance:GetItemOriginMonster(itemid)
        if not odata then
            printRed(string.format("Table_ItemOrigin 表中没有找到id为%s的道具 该道具没有获取途径",
                itemid))
            return
        end
        monsterid = odata.monsterID
    end
    local originsMap = GainWayTipProxy.Instance:GetMonsterOrderOriMap(monsterid)
    local origins = originsMap and originsMap[1]
    local origin = origins and origins[1]
    if not origin then
        return
    end
    do
        local items = MyselfProxy.Instance:GetTraceItems()
        local traceItem = MyselfProxy.Instance:GetTraceItemByItemId(itemid)
        if not traceItem and #items >= MainViewAddTrace.TraceMaxNum then
            MsgManager.ShowMsgByIDTable(540)
            return
        end
        local Table_Item2 = Table_Item[itemid]
        local monsterData = Table_Monster[monsterid]
        if Table_Item2 == nil or monsterData == nil then
            return
        end
        local hasNum, traceData
        if traceItem and traceItem.monsterid == monsterid then
            hasNum = BagProxy.Instance:GetItemNumByStaticID(itemid)
            traceData = {
                type = QuestDataType.QuestDataType_ITEMTR,
                questDataStepType = QuestDataStepType.QuestDataStepType_KILL,
                id = Table_Item2.id,
                map = origin.mapID,
                pos = TableUtil.Array2Vector3(origin.pos),
                traceTitle = Table_Item2.NameZh,
                traceInfo = string.format(ZhString.MainViewAddTrace_ItemTraceInfo,
                    monsterData.NameZh, hasNum),
                whetherTrace = 1,
                params = { monster = monsterid }
            }
            QuestProxy.Instance:AddTraceCells({ traceData })
            return
        end
        local item = { itemid = itemid, monsterid = monsterid }
        ServiceNUserProxy.Instance:CallUpdateTraceList({ item })
        if withTip then
            MsgManager.ShowMsgByIDTable(541, Table_Item2.NameZh)
        end
        hasNum = BagProxy.Instance:GetItemNumByStaticID(itemid)
        traceData = {
            type = QuestDataType.QuestDataType_ITEMTR,
            questDataStepType = QuestDataStepType.QuestDataStepType_KILL,
            id = Table_Item2.id,
            map = origin.mapID,
            pos = TableUtil.Array2Vector3(origin.pos),
            traceTitle = Table_Item2.NameZh,
            traceInfo = string.format(ZhString.MainViewAddTrace_ItemTraceInfo, monsterData.NameZh,
                hasNum),
            whetherTrace = 1,
            params = { monster = monsterid }
        }
        QuestProxy.Instance:AddTraceCells({ traceData })
    end
end

function MainViewAddTrace:AddOrUpdateKapuraFightTrace()

end

function MainViewAddTrace:RemoveKapuraFightTrace()

end
