-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/FunctionCheck/FunctionUnLockFunc.txt

FunctionUnLockFunc = class("FunctionUnLockFunc")
autoImport("ConditionCheck")
LockFuncReason = { MenuLock = "MenuLock", Interface = "Interface" }
MenuUnlockType = { View = 1, NpcFunction = 2 }
local SpeicalMenuIds = {
    Astrolabe = { 5001, 5002 },
    EvaluateLink = { 9007 },
    MenuUnlock = { 9651 },
    ServantHire = { 3050 },
    NoviceTarget2023 = { 9696 },
    PrestigeSkill = { 18630 }
}
FunctionUnLockFunc.ClientInputForbiddenType = {
    ClientStartIndex = 50,
    ChatRoom = 50,
    BoothName = 51,
    TeamOption_Name = 52,
    TeamOption_Desc = 53
}

function FunctionUnLockFunc.Me()
    if nil == FunctionUnLockFunc.me then
        FunctionUnLockFunc.me = FunctionUnLockFunc.new()
    end
    return FunctionUnLockFunc.me
end

function FunctionUnLockFunc:ctor()
    self.menuData = {}
    self:InitMenuUnLock()
    self:InitInterfaceData()
    self.enterBtnsMap = {}
    self.ErrorFuncStateList = {}
    self.ErrorFuncTimeList = {}
end

function FunctionUnLockFunc:InitMenuUnLock()
    for key, data in pairs(Table_Menu) do
        local mData = self.menuData[key]
        if not mData then
            mData = {}
            mData.checker = ConditionCheck.new()
            self.menuData[key] = mData
        end
        mData.staticData = data
        mData.checker:SetReason(LockFuncReason.MenuLock)
    end
    if BranchMgr.IsJapan() then
        SpeicalMenuIds.EvaluateLink[#SpeicalMenuIds.EvaluateLink + 1] = 10009932
    end
end

function FunctionUnLockFunc:GetMenuId(menuData)
    if not menuData then
        return
    end
    if menuData.staticData then
        return menuData.staticData.id
    end
    if menuData.interfaceData then
        return menuData.interfaceData.id
    else
        return
    end
end

function FunctionUnLockFunc:GetMenuData(menuid)
    return self.menuData[menuid]
end

function FunctionUnLockFunc:GetMenuDataByPanelID(panelId, unlockType)
    for _, mData in pairs(self.menuData) do
        if mData.staticData
            and mData.staticData.PanelID == panelId
            and mData.staticData.type == unlockType then
            return mData
        end
        if mData.interfaceData and mData.interfaceData.PanelID == panelId then
            return mData
        end
    end
end

function FunctionUnLockFunc:GetAllMenuDataByPanelID(panelId, unlockType)
    local result = {}
    for _, mData in pairs(self.menuData) do
        if mData.staticData and mData.staticData.PanelID == panelId then
            if unlockType == nil or mData.staticData.type == unlockType then
                table.insert(result, mData)
            end
        end
        if mData.interfaceData and mData.interfaceData.PanelID == panelId then
            table.insert(result, mData)
        end
    end
    return result
end

function FunctionUnLockFunc:InitInterfaceData()
    self.propMap = {}
    for _, iData in pairs(Table_InterfaceOpen) do
        if iData.Condition and iData.Condition.Prop then
            if iData.Condition.Prop.VarName then
                self.propMap[iData.Condition.Prop.VarName] = 1
            end
            if iData.PanelID then
                local mData = self:GetMenuDataByPanelID(iData.PanelID, MenuUnlockType.View)
                if not mData then
                    local key = "Interface" .. iData.PanelID
                    mData = {}
                    mData.checker = ConditionCheck.new()
                    self.menuData[key] = mData
                    iData.id = key
                end
                mData.interfaceData = iData
                self:SetReason(self:GetMenuId(mData), LockFuncReason.Interface)
            end
        end
    end
end

function FunctionUnLockFunc:SetReason(menuid, reason)
    local menuData = self.menuData[menuid]
    if menuData then
        menuData.checker:SetReason(reason)
    end
end

function FunctionUnLockFunc:RemoveReason(menuid, reason)
    local mData = self.menuData[menuid]
    if mData then
        mData.checker:RemoveReason(reason)
        return mData.checker:HasReason()
    else
        return false
    end
end

function FunctionUnLockFunc:ClearUselessButton()
    for key, buttons in pairs(self.enterBtnsMap) do
        for i = #buttons, 1, -1 do
            if Game.GameObjectUtil:ObjectIsNULL(buttons[i]) then
                table.remove(buttons, i)
            end
        end
        if #buttons == 0 then
            self.enterBtnsMap[key] = nil
        end
    end
end

function FunctionUnLockFunc:RegisteEnterBtn(menuid, button)
    local mData = self.menuData[menuid]
    if not mData or mData.staticData.Enterhide ~= 1 or self:CheckCanOpen(menuid) then
        self:ClearUselessButton()
        return
    end
    do
        local buttonMap = self.enterBtnsMap[menuid]
        if not buttonMap then
            self.enterBtnsMap[menuid] = {}
            buttonMap = self.enterBtnsMap[menuid]
        end
        table.insert(buttonMap, button)
        button.gameObject:SetActive(false)
        self:ClearUselessButton()
    end
end

function FunctionUnLockFunc:RegisteEnterBtnByPanelID(panelid, button)
    local allData = self:GetAllMenuDataByPanelID(panelid, nil)
    if #allData == 0 then
        return
    end
    local anyUnlocked = false
    local allHaveEnterhide = true
    for _, data in ipairs(allData) do
        if data.staticData and data.staticData.Enterhide ~= 1 then
            allHaveEnterhide = false
        end
        if self:CheckCanOpen(self:GetMenuId(data)) then
            anyUnlocked = true
            break
        end
    end
    if not allHaveEnterhide then
        return
    end
    if anyUnlocked then
        self:ClearUselessButton()
        return
    end
    for _, data in ipairs(allData) do
        local menuid = self:GetMenuId(data)
        local buttonMap = self.enterBtnsMap[menuid]
        if not buttonMap then
            self.enterBtnsMap[menuid] = {}
            buttonMap = self.enterBtnsMap[menuid]
        end
        local alreadyExist = false
        for _, btn in ipairs(buttonMap) do
            if btn == button then
                alreadyExist = true
                break
            end
        end
        if not alreadyExist then
            table.insert(buttonMap, button)
        end
    end
    button.gameObject:SetActive(false)
    self:ClearUselessButton()
end

function FunctionUnLockFunc:UnRegisteEnterBtn(menuid)
    local buttons = self.enterBtnsMap[menuid]
    if not buttons then
        return
    end
    for _, button in pairs(buttons) do
        if not Game.GameObjectUtil:ObjectIsNULL(button) then
            button.gameObject:SetActive(true)
        end
    end
    self.enterBtnsMap[menuid] = nil
    GameFacade.Instance:sendNotification(UIMenuEvent.UnRegisitButton)
end

function FunctionUnLockFunc:CheckCanOpen(menuid, withTip)
    if menuid == nil then
        return true
    end
    local menuData = self.menuData[menuid]
    if not menuData then
        return false
    end
    local open = not menuData.checker:HasReason()
    if withTip and not open then
        self:ErrorMsg(menuid)
    end
    return open
end

function FunctionUnLockFunc:CheckCanOpenByPanelId(panelId, withTip, unlockType)
    local allData = self:GetAllMenuDataByPanelID(panelId, unlockType)
    if #allData == 0 then
        return true
    end
    local firstLockedMenuId = nil
    for _, data in ipairs(allData) do
        local menuid = self:GetMenuId(data)
        if self:CheckCanOpen(menuid) then
            return true
        end
        if not firstLockedMenuId then
            firstLockedMenuId = menuid
        end
    end
    if withTip and firstLockedMenuId then
        self:ErrorMsg(firstLockedMenuId)
    end
    return false
end

function FunctionUnLockFunc:ErrorMsg(menuid)
    local mData = self:GetMenuData(menuid)
    if not mData then
        return
    end
    do
        local msgid, params = nil
        local reasons = mData.checker.reasons
        if type(reasons) == "table" then
            local _, reason = next(reasons)
            if reason == LockFuncReason.MenuLock then
                msgid = mData.staticData.sysMsg.id
                params = mData.staticData.sysMsg.params
            elseif reason == LockFuncReason.Interface and mData.interfaceData then
                msgid = mData.interfaceData.SysMsgID.id
                params = mData.interfaceData.SysMsgID.params
            end
        end
        if msgid then
            MsgManager.ShowMsgByIDTable(msgid, params)
        end
    end
end

function FunctionUnLockFunc:UnlockuSpecialMenuId(menuid)
    local Func_FindKey = TableUtil.FindKeyByValue
    if Func_FindKey(SpeicalMenuIds.Astrolabe, menuid) then
        if self:UnLockMenu(menuid) then
            AstrolabeProxy.Instance:UnlockPlateByMenuId(menuid)
            GameFacade.Instance:sendNotification(SystemUnLockEvent.UnlockAstrolabe, menuid)
        end
        return true
    end
    if self:IsEvaluateLinkType(menuid) then
        if ApplicationInfo.IsWindows() or not self:UnLockMenu(menuid) then
            return true
        end
        do
            local sysMsg = Table_Menu[menuid].sysMsg
            if not sysMsg or not sysMsg.id then
                self:_TryDoEvaluateLink(menuid)
            else
                MsgManager.ConfirmMsgByID(sysMsg.id,
                    function()
                        AppBundleConfig.JumpToAppReview()
                    end,
                    nil, nil)
            end
        end
        return true
    end
    if Func_FindKey(SpeicalMenuIds.MenuUnlock, menuid) then
        if self:UnLockMenu(menuid) then
            local manager_UnlockObj = Game.GameObjectManagers[Game.GameObjectType.MenuUnlockObj]
            manager_UnlockObj:UpdateGameobjectByMenuId(menuid, true)
        end
        return true
    end
    if Func_FindKey(SpeicalMenuIds.ServantHire, menuid) then
        if self:UnLockMenu(menuid) then
            FunctionClientGuide.Me():StartGuide("hireservant")
        end
    elseif Func_FindKey(SpeicalMenuIds.NoviceTarget2023, menuid) then
        if self:UnLockMenu(menuid) and not ISNoviceServerType then
            FunctionClientGuide.Me():StartGuide("novicetarget2023")
        end
    elseif Func_FindKey(SpeicalMenuIds.PrestigeSkill, menuid) then
        if self:UnLockMenu(menuid) then
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                { view = PanelConfig.CharactorProfessSkill })
        end
        return false
    elseif self:IsPrestigeUnlockMenu(menuid) then
        return false
    end
    return false
end

function FunctionUnLockFunc:IsEvaluateLinkType(menuid)
    local config = Table_Menu[menuid]
    return not (not config or config.type ~= 6)
end

function FunctionUnLockFunc:_TryDoEvaluateLink(menuid)
    if not BranchMgr.IsChina() then
        if BranchMgr.IsSEA() or BranchMgr.IsEU() then
            OverseaHostHelper:TXWYTrackEvent("job1")
        else
            OverseaHostHelper:AFTrack("1次転職完了")
        end
    end
    if ApplicationInfo.IsRunOnEditor() then
        MsgManager.RecommendScoreMsgTableParm(menuid)
    end
    local BundleID = AppBundleConfig.BundleID
    if GameConfig.BundleIDs and 0 < TableUtility.ArrayFindIndex(GameConfig.BundleIDs, BundleID) then
        MsgManager.RecommendScoreMsgTableParm(menuid)
    end
    local manager_UnlockObj = Game.GameObjectManagers[Game.GameObjectType.MenuUnlockObj]
    manager_UnlockObj:UpdateGameobjectByMenuId(menuid, b)
end

function FunctionUnLockFunc:UnLockMenu(menuid)
    if self:RemoveReason(menuid, LockFuncReason.MenuLock) then
        return false
    end
    Game.FacadeManager:Notify(UIMenuEvent.UnlockMenu)
    return true
end

function FunctionUnLockFunc:LockMenu(menuid)
    self:SetReason(menuid, LockFuncReason.MenuLock)
    GameFacade.Instance:sendNotification(UIMenuEvent.LockMenu)
end

function FunctionUnLockFunc:CheckProp(prop)
    if not prop or not self.propMap[prop.propVO.name] then
        return
    end
    for _, mData in pairs(self.menuData) do
        if mData.interfaceData then
            local condition = mData.interfaceData.Condition
            if condition.Prop and condition.Prop.VarName == prop.propVO.name then
                if prop:GetValue() == condition.Prop.value then
                    self:RemoveReason(self:GetMenuId(mData), LockFuncReason.Interface)
                else
                    self:SetReason(self:GetMenuId(mData), LockFuncReason.Interface)
                end
            end
        end
    end
end

function FunctionUnLockFunc:GetPanelConfigById(panelid)
    if self.panelConfigMap then
        return self.panelConfigMap[panelid]
    end
    self.panelConfigMap = {}
    for _, config in pairs(PanelConfig) do
        self.panelConfigMap[config.id] = config
    end
    return self.panelConfigMap[panelid]
end

function FunctionUnLockFunc.CheckForbiddenByFuncState(type_name, args)
    local _fobidden = Game[type_name]
    if not _fobidden then
        return false
    end
    if not args then
        return not FunctionUnLockFunc.checkFuncStateValid(_fobidden)
    end
    if _fobidden[args] then
        return not FunctionUnLockFunc.checkFuncStateValid(_fobidden[args])
    else
        return false
    end
end

function FunctionUnLockFunc.CheckNpcIsForbiddenByFuncState(npcID)
    local cacheMap = Game.Config_FuncStateNpcMap
    local id = cacheMap and cacheMap[npcID]
    if not id or not Table_FuncState[id] then
        return false
    else
        return not FunctionUnLockFunc.checkFuncStateValid(id)
    end
end

function FunctionUnLockFunc.checkFuncStateValid(id)
    local funcState = Table_FuncState[id]
    if funcState == nil then
        if not FunctionUnLockFunc.Me().ErrorFuncStateList[id] then
            redlog("Table_FuncState 数据不存在,错误ID： ", id)
            FunctionUnLockFunc.Me().ErrorFuncStateList[id] = 1
        end
        return false
    end
    local validtime = Table_FuncTime[funcState.TimeID]
    if nil == validtime then
        if not FunctionUnLockFunc.Me().ErrorFuncTimeList[id] then
            redlog("Table_FuncTime不存在，错误ID： ", funcState.TimeID)
            FunctionUnLockFunc.Me().ErrorFuncTimeList[id] = 1
        end
        return false
    end
    local curServer = ((FunctionLogin.Me())):getCurServerData()
    local curServerID = curServer and curServer.linegroup or 1
    local serverTime = ServerTime.CurServerTime() / 1000
    return 0 == TableUtility.ArrayFindIndex(funcState.ServerID, curServerID)
        or not (validtime.StartTimeStamp < serverTime)
        or not (serverTime < validtime.EndTimeStamp)
end

function FunctionUnLockFunc:TestServerInputFunc()
    self.ignoreClientInput = true
end

function FunctionUnLockFunc:ForbidInput(param)
    if not param then
        return
    end
    if param < FunctionUnLockFunc.ClientInputForbiddenType.ClientStartIndex
        and self.ignoreClientInput then
        return
    end
    local funcStateId = Game.Config_InputFuncState[param]
    if not funcStateId or FunctionUnLockFunc.checkFuncStateValid(funcStateId) then
        return
    end
    MsgManager.ShowMsgByIDTable(34024)
    return true
end

function FunctionUnLockFunc.checkFuncTimeValid(timeID)
    local timeConfig = Table_FuncTime[timeID]
    if not timeConfig then
        return false
    end
    local serverTime = ServerTime.CurServerTime() / 1000
    local curServer = ((FunctionLogin.Me())):getCurServerData()
    if not curServer.linegroup then
        local curServerID = 1
    end
    return not (timeConfig.StartTimeStamp < serverTime)
        or not (serverTime < timeConfig.EndTimeStamp)
end

function FunctionUnLockFunc:GetRelatedMenuIDByMenuID(menuList, menuid)
    local menuConfig = Table_Menu[menuid]
    if not menuConfig then
        return
    end
    do
        local condition = menuConfig.Condition
        if not condition or not condition.menu then
            table.insert(menuList, menuid)
        else
            local checkType = condition.menu[1]
            if checkType == 0 or checkType == 1 then
                for i = 2, #condition.menu do
                    local singleMenu = condition.menu[i]
                    if not self:CheckCanOpen(singleMenu) then
                        self:GetRelatedMenuIDByMenuID(menuList, condition.menu[i])
                    end
                end
            end
        end
    end
end

function FunctionUnLockFunc:IsPrestigeUnlockMenu(menuid)
    local config = GameConfig.Prestige.PrestigeUnlockMenu
    if not config then
        return false
    end
    for version, id in pairs(config) do
        if id == menuid and self:UnLockMenu(menuid) then
            GameFacade.Instance:sendNotification(UIMenuEvent.UnlockPrestige)
            return true
        end
    end
end
