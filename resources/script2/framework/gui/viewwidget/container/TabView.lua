-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/ViewWidget/Container/TabView.txt

autoImport("CoreView")
TabView = class("TabView", CoreView)

function TabView:AddTabChangeEvent(obj, target, openCheck, callback)
    if not self.coreTabMap then
        self.coreTabMap = {}
    end
    local key = openCheck
    if type(openCheck) == "table" and openCheck.tab then
        key = openCheck.tab
    end
    if self.coreTabMap[key] then
        return
    end
    do
        local toggle = nil
        if obj then
            local togs = Game.GameObjectUtil:GetAllComponentsInChildren(obj, UIToggle, true)
            if 0 < #togs then
                toggle = togs[1]
            end
        end
        self.coreTabMap[key] = { check = openCheck, go = obj, tog = toggle, tar = target }
        if obj ~= nil then
            self:AddClickEvent(obj, self:GetToggleEvent(callback))
        end
    end
end

function TabView:GetToggleEvent(callback)
    if not self.coreToggleEvent then
        function self.coreToggleEvent(obj)
            if not self.coreTabMap then
                return
            end
            for k, v in pairs(self.coreTabMap) do
                if v.go == obj then
                    if self:TabChangeHandler(k) and type(callback) == "function" then
                        callback()
                    end
                    return
                end
            end
        end
    end
    return self.coreToggleEvent
end

function TabView:TabChangeHandler(key)
    if not self.coreTabMap then
        return nil
    end
    local tabObj = self.coreTabMap[key]
    if type(tabObj.check) ~= "table"
        or not tabObj.check.id
        or FunctionUnLockFunc.Me():CheckCanOpenByPanelId(tabObj.check.id, true) then
        if tabObj.tog ~= nil then
            tabObj.tog.value = true
        end
        for k, v in pairs(self.coreTabMap) do
            if v.tar then
                local gameObject = v.tar.gameObject
                gameObject:SetActive(k == key)
            end
        end
        return true
    end
    if tabObj.tog ~= nil then
        tabObj.tog.value = false
    end
    return false
end
