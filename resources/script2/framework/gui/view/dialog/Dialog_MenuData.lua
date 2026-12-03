-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Dialog/Dialog_MenuData.txt

Dialog_MenuData = class("Dialog_MenuData")
Dialog_MenuData_Type = { NpcFunc = 1, Task = 2, CustomFunc = 3, Option = 4, PveRaidEntrance = 5 }

function Dialog_MenuData:ctor()
    self:Reset()
end

function Dialog_MenuData:Reset()
    self:Set_Name("")
    self:Set_CloseDialogWhenClick(true)
end

function Dialog_MenuData:Set_Name(name)
    self.name = name
end

function Dialog_MenuData:Set_State(state)
    self.state = state
end

function Dialog_MenuData:Set_CloseDialogWhenClick(closeDialog)
    self.closeDialog = closeDialog
end

function Dialog_MenuData:Set_WaitCloseDialogWhenClick(waitClose)
    self.waitClose = waitClose
end

function Dialog_MenuData:Set_CusetomClickCall(clickCall, clickCallParam)
    self.menuType = Dialog_MenuData_Type.CustomFunc
    self.clickCall = clickCall
    self.clickCallParam = clickCallParam
end

function Dialog_MenuData:Set_ByNpcFunctionConfig(typeid, param, paramname, npcinfo, endfunc)
    self.menuType = Dialog_MenuData_Type.NpcFunc
    local isImplemented = FunctionNpcFunc.Me():getFunc(typeid)
    if not isImplemented then
        self:Set_State(NpcFuncState.InActive)
        return
    end
    local isOpen = FunctionUnLockFunc.Me():CheckCanOpenByPanelId(typeid, false,
        MenuUnlockType.NpcFunction)
    if not isOpen then
        self:Set_State(NpcFuncState.InActive)
        return
    end
    self.npcFuncData = Table_NpcFunction[typeid]
    if self.npcFuncData == nil then
        self:Set_State(NpcFuncState.InActive)
        return
    end
    if self.npcFuncData.Parama.HideButton and self.npcFuncData.Parama.HideButton == 1 then
        self:Set_State(NpcFuncState.InActive)
        return
    end
    if FunctionNpcFunc.Me():CheckFuncStatelist(typeid) then
        self:Set_State(NpcFuncState.InActive)
        return
    end
    local state, othername = FunctionNpcFunc.Me():CheckFuncState(self.npcFuncData.NameEn, npcinfo,
        param, typeid)
    self:Set_State(state)
    if othername then
        self:Set_Name(othername)
    elseif paramname then
        self:Set_Name(paramname)
    else
        self:Set_Name(self.npcFuncData.NameZh)
    end
    self.param = param
    self.key = self.npcFuncData.NameEn
    self.endfunc = endfunc
end

function Dialog_MenuData:Set_ByTask(task)
    self.menuType = Dialog_MenuData_Type.Task
    local sData = task.staticData
    if not sData.Prefixion or sData.Prefixion == "" then
        self:Set_Name(task.staticData.Name)
    else
        self:Set_Name(string.format("[%s]%s", sData.Prefixion, sData.Name))
    end
    self.task = task
end

function Dialog_MenuData:Set_ByOption(option)
    self.menuType = Dialog_MenuData_Type.Option
    self.name = option.text
    self.optionid = option.id
end

function Dialog_MenuData:SetIcon_ByOption(iconPath)
    self.icon = iconPath
end

function Dialog_MenuData:Set_ByPveRaidEntrance(pvePassInfo)
    self.menuType = Dialog_MenuData_Type.PveRaidEntrance
    local name = pvePassInfo.staticEntranceData.name
    local difficultyName = pvePassInfo.staticEntranceData:GetDifficultyDesc()
    name = string.format("%s %s", name, difficultyName)
    self:Set_Name(name)
    if pvePassInfo.open then
        self:Set_State(NpcFuncState.Active)
    else
        self:Set_State(NpcFuncState.Grey)
    end
    self.pvePassInfo = pvePassInfo
end
