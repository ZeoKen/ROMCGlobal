-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/DynamicUIPool/DynamicSceneBottomUIPool.txt

autoImport("SceneBottomNameFactionCell")
DynamicSceneBottomUIPool = class("DynamicSceneBottomUIPool")

function DynamicSceneBottomUIPool.Me()
    if nil == DynamicSceneBottomUIPool.me then
        DynamicSceneBottomUIPool.me = DynamicSceneBottomUIPool.new()
    end
    return DynamicSceneBottomUIPool.me
end

function DynamicSceneBottomUIPool:ctor()
    self.m_go = GameObject()
    self.m_go.name = "_dynamicSceneUIPool"
    self.m_go:SetActive(false)
    GameObject.DontDestroyOnLoad(self.m_go)
    self.creatingMap = {}
    self.m_showList = {}
    self.m_cacheList = {}
end

function DynamicSceneBottomUIPool:create(_id, _parent, _creature)
    if #self.m_cacheList == 0 then
        local resId = SceneBottomNameFactionCell.resId
        self.creatingMap[_id] = 1
        Game.CreatureUIManager:AsyncCreateUIAsset(_id, resId, _parent, self.loadNameFactionFinish,
            { _creature, _id, self }, nil, SceneBottomNameFactionCell.OpitimizedMode)
    else
        local newUI = _creature:GetSceneUI().roleBottomUI
        local luaIObj = self.m_cacheList[1]
        newUI.nameFactionCell = luaIObj
        local isVisible = newUI:isNameFactionVisible(_creature)
        luaIObj:setNameFactionVisible(isVisible)
        local creatureType = _creature:GetCreatureType()
        local showPre = creatureType == Creature_Type.Npc
        if showPre and FunctionQuest.Me():checkShowMonsterNamePre(_creature) then
            luaIObj:SetQuestPrefixName(_creature, true)
        end
        luaIObj:refreshData(_parent, _creature)
        newUI:RefreshBottomLayout()
        table.remove(self.m_cacheList, 1)
        table.insert(self.m_showList, luaIObj)
    end
end

function DynamicSceneBottomUIPool:removeWaiting(id)
    if self.creatingMap[id] then
        self.creatingMap[id] = nil
        Game.CreatureUIManager:RemoveCreatureWaitUI(id, SceneBottomNameFactionCell.resId)
        return true
    else
        return false
    end
end

function DynamicSceneBottomUIPool:getShowList()
    return self.m_showList
end

function DynamicSceneBottomUIPool.loadNameFactionFinish(obj, param)
    if not obj then
        return
    end
    local item = param[1]
    local item2 = param[2]
    do
        local self = param[3]
        self.creatingMap[item2] = nil
        local data = {}
        data[1] = obj
        data[2] = item
        local sceneUI = item:GetSceneUI()
        if not sceneUI then
            return
        end
        local bottomUI = sceneUI.roleBottomUI
        local luaObj = SceneBottomNameFactionCell.CreateAsArray(data)
        bottomUI.nameFactionCell = luaObj
        local isVisible = bottomUI:isNameFactionVisible(item)
        bottomUI.nameFactionCell:setNameFactionVisible(isVisible)
        local creatureType = item:GetCreatureType()
        local showPre = creatureType == Creature_Type.Npc
        if showPre and FunctionQuest.Me():checkShowMonsterNamePre(item) then
            bottomUI.nameFactionCell:SetQuestPrefixName(item, true)
        end
        bottomUI:RefreshBottomLayout()
        table.insert(DynamicSceneBottomUIPool.Me().m_showList, luaObj)
    end
end

function DynamicSceneBottomUIPool:cache(_value)
    for i = #self.m_showList, 1, -1 do
        if _value == self.m_showList[i] then
            _value:initSprite()
            SetParent(_value.gameObject, self.m_go.transform)
            table.insert(self.m_cacheList, self.m_showList[i])
            table.remove(self.m_showList, i)
            break
        end
    end
end

function DynamicSceneBottomUIPool:clear()
    for _, value in ipairs(self.m_showList) do
        self:cache(value)
    end
    self.m_showList = {}
    for i = #self.m_cacheList, 1, -1 do
        ReusableObject.Destroy(self.m_cacheList[i])
        table.remove(self.m_cacheList, i)
    end
    self.m_cacheList = {}
end
