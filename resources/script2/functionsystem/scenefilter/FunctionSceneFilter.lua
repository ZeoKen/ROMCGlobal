-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/SceneFilter/FunctionSceneFilter.txt

autoImport("LBehaviorTree")
autoImport("SceneFilterDefine")
autoImport("SceneFilterNode")
autoImport("NpcMonsterUtility")
FunctionSceneFilter = class("FunctionSceneFilter")
FunctionSceneFilter.AllEffectFilter = 14789
FunctionSceneFilter.PeakEffectFilter = 14790

function FunctionSceneFilter.Me()
    if nil == FunctionSceneFilter.me then
        FunctionSceneFilter.me = FunctionSceneFilter.new()
    end
    return FunctionSceneFilter.me
end

function FunctionSceneFilter:ctor()
    self.enabled = false
    self.groupFilter = {}
    self.filterTree = LBehaviorTree.new("屏蔽决策树")
    self.filterTree:Run()
    local root = self.filterTree:GetRootNode(true)
    self.parallelNode = LParallelNode.new(tree)
    root:SetDirecteNode(self.parallelNode)
    self.checkFunc = {}
    self.checkFunc[SceneFilterDefine.Target.Player] = self.SceneAddRolesHandler
    self.checkFunc[SceneFilterDefine.Target.Npc] = self.SceneAddNpcsHandler
    self.checkFunc[SceneFilterDefine.Target.Pet] = self.SceneAddPetsHandler
    self.checkFunc[SceneFilterDefine.Target.Monster] = self.SceneAddNpcsHandler
    self.checkFunc[SceneFilterDefine.Target.LuaGO] = self.SceneCheckLuaGOHandler
    self.checkFunc[SceneFilterDefine.Target.FriendNpc] = self.SceneCheckFriendNpcHandler
end

function FunctionSceneFilter:GetGroupFilter(id)
    local conf = Table_ScreenFilter[id]
    if conf then
        return self.groupFilter[conf.Group]
    else
        return nil
    end
end

function FunctionSceneFilter:SetEnable(value)
    if self.enabled == value then
        return
    end
    self.enabled = value
    if value then
        EventManager.Me():AddEventListener(SceneUserEvent.SceneAddRoles, self.SceneAddRolesHandler,
            self)
        EventManager.Me():AddEventListener(SceneUserEvent.SceneAddNpcs, self.SceneAddNpcsHandler,
            self)
        EventManager.Me():AddEventListener(SceneUserEvent.SceneAddPets, self.SceneAddPetsHandler,
            self)
        EventManager.Me():AddEventListener(SceneUserEvent.SceneRemoveRoles,
            self.SceneRemoveCreaturesHandler, self)
        EventManager.Me():AddEventListener(SceneUserEvent.SceneRemoveNpcs,
            self.SceneRemoveNpcsHandler, self)
        EventManager.Me():AddEventListener(SceneUserEvent.SceneRemovePets,
            self.SceneRemoveCreaturesHandler, self)
        EventManager.Me():AddEventListener(TeamEvent.MemberEnterTeam, self.AddTeamHandler, self)
        EventManager.Me():AddEventListener(TeamEvent.MemberExitTeam, self.ExitTeamHandler, self)
        EventManager.Me():AddEventListener(TeamEvent.ExitTeam, self.MeExitTeamHandler, self)
        EventManager.Me():AddEventListener(MyselfEvent.MyselfSceneUIClear, self.MeSceneUIClear, self)
        EventManager.Me():AddEventListener(LoadSceneEvent.FinishLoadScene, self.MeChangedScene, self)
        EventManager.Me():AddEventListener(BoothEvent.OpenBooth, self.BoothHandler, self)
        EventManager.Me():AddEventListener(BoothEvent.CloseBooth, self.BoothHandler, self)
        EventManager.Me():AddEventListener(BigWorldClientEvent.ClientNpcLoaded,
            self.SceneAddNpcsHandler, self)
    else
        EventManager.Me():RemoveEventListener(SceneUserEvent.SceneAddRoles,
            self.SceneAddRolesHandler, self)
        EventManager.Me():RemoveEventListener(SceneUserEvent.SceneAddNpcs, self.SceneAddNpcsHandler,
            self)
        EventManager.Me():RemoveEventListener(SceneUserEvent.SceneRemoveRoles,
            self.SceneRemoveCreaturesHandler, self)
        EventManager.Me():RemoveEventListener(SceneUserEvent.SceneRemoveNpcs,
            self.SceneRemoveNpcsHandler, self)
        EventManager.Me():RemoveEventListener(SceneUserEvent.SceneRemovePets,
            self.SceneRemoveCreaturesHandler, self)
        EventManager.Me():RemoveEventListener(TeamEvent.MemberEnterTeam, self.AddTeamHandler, self)
        EventManager.Me():RemoveEventListener(TeamEvent.MemberExitTeam, self.ExitTeamHandler, self)
        EventManager.Me():RemoveEventListener(TeamEvent.ExitTeam, self.MeExitTeamHandler, self)
        EventManager.Me():RemoveEventListener(MyselfEvent.MyselfSceneUIClear, self.MeSceneUIClear,
            self)
        EventManager.Me():RemoveEventListener(LoadSceneEvent.FinishLoadScene, self.MeChangedScene,
            self)
        EventManager.Me():RemoveEventListener(BoothEvent.OpenBooth, self.BoothHandler, self)
        EventManager.Me():RemoveEventListener(BoothEvent.CloseBooth, self.BoothHandler, self)
        EventManager.Me():RemoveEventListener(BigWorldClientEvent.ClientNpcLoaded,
            self.SceneAddNpcsHandler, self)
    end
end

function FunctionSceneFilter:SceneRemoveCreaturesHandler(ids)
    for i = 1, #ids do
        SceneFilterProxy.Instance:RemoveCreature(ids[i])
    end
end

function FunctionSceneFilter:SceneRemoveNpcsHandler(ids)
    for i = 1, #ids do
        SceneFilterProxy.Instance:RemoveNpc(ids[i])
    end
end

function FunctionSceneFilter:MeChangedScene()
    self:CheckCreature(Game.Myself)
end

function FunctionSceneFilter:MeSceneUIClear()
    SceneFilterProxy.Instance:RemoveCreature(Game.Myself.data.id)
end

function FunctionSceneFilter:SceneAddRolesHandler(players)
    local myself = nil
    if not players then
        myself = Game.Myself
    end
    if not players then
        players = NSceneUserProxy.Instance:GetAll()
    end
    for k, v in pairs(players) do
        self:CheckCreature(v)
    end
    if myself then
        self:CheckCreature(myself)
    end
end

function FunctionSceneFilter:SceneAddNpcsHandler(npcs)
    if npcs == nil then
        self:CheckCreatures(NSceneNpcProxy.Instance:GetAll())
        self:CheckCreatures(NSceneNpcProxy.Instance:GetClientAll())
    else
        self:CheckCreatures(npcs)
    end
end

function FunctionSceneFilter:SceneAddPetsHandler(pets)
    if not pets then
        pets = NScenePetProxy.Instance:GetAll()
    end
    for k, v in pairs(pets) do
        self:CheckCreature(v)
    end
end

function FunctionSceneFilter:MeExitTeamHandler(evt)

end

function FunctionSceneFilter:AddTeamHandler(evt)
    local player = NSceneUserProxy.Instance:FindOtherRole(evt.data.id)
    self:CheckCreature(player)
end

function FunctionSceneFilter:ExitTeamHandler(evt)
    local player = NSceneUserProxy.Instance:FindOtherRole(evt.data.id)
    self:CheckCreature(player)
end

function FunctionSceneFilter:BoothHandler(evt)
    local player = evt.data
    if player == nil then
        return
    end
    self:CheckCreature(player)
    do
        local petIDs = player.data.petIDs
        if not petIDs then
            return
        end
        local _NScenePetProxy = NScenePetProxy.Instance
        local pet = nil
        for i = 1, #petIDs do
            pet = _NScenePetProxy:Find(petIDs[i])
            if pet ~= nil then
                self:CheckCreature(pet)
            end
        end
    end
end

function FunctionSceneFilter:CheckCreature(creature)
    if creature then
        self.filterTree.blackBoard.ftarget = creature
        self.filterTree:Update()
        self.filterTree.blackBoard.ftarget = nil
    end
end

function FunctionSceneFilter:CheckCreatures(map)
    for k, v in pairs(map) do
        self:CheckCreature(v)
    end
end

function FunctionSceneFilter:AddGroupFilter(groupFilter)
    if groupFilter and self.groupFilter[groupFilter.groupID] == nil then
        self.groupFilter[groupFilter.groupID] = groupFilter
    end
    if groupFilter:IsEnabled() == false then
        groupFilter:SetEnable(true)
    end
end

function FunctionSceneFilter:RemoveGroupFilter(groupFilter)
    if groupFilter and self.groupFilter[groupFilter.groupID] ~= nil then
        groupFilter:SetEnable(false)
    end
end

function FunctionSceneFilter:SetApplyDefaultSceneFilterId(filter)
    self.applyDefaultSceneFilterId = filter
end

function FunctionSceneFilter:StartFilter(id, creatures)
    if type(id) == "table" then
        for i = 1, #id do
            self:StartFilterById(id[i], creatures)
        end
    else
        self:StartFilterById(id, creatures)
    end
end

function FunctionSceneFilter:StartFilterById(id, creatures, counterwise)
    if id == FunctionSceneFilter.AllEffectFilter then
        self:FilterAllEffect(true)
        return
    end
    local groupFilter = self:GetGroupFilter(id)
    if not groupFilter and Table_ScreenFilter[id] then
        groupFilter = SceneFilterNode.new(self.filterTree, Table_ScreenFilter[id].Group, counterwise)
    end
    if groupFilter then
        self:AddGroupFilter(groupFilter)
        if groupFilter:AddFilter(id) then
            for i = 1, #Table_ScreenFilter[id].Targets do
                self.checkFunc[ Table_ScreenFilter[id].Targets[i] ](self)
            end
        end
        self:SetEnable(true)
    else
        errorLog(string.format("Table_ScreenFilter屏蔽表中找不到id %s", id))
    end
end

function FunctionSceneFilter:EndFilter(id)
    if type(id) == "table" then
        for k, v in pairs(id) do
            self:EndFilterById(v)
        end
    else
        self:EndFilterById(id)
    end
end

function FunctionSceneFilter:EndFilterById(id)
    if id == FunctionSceneFilter.AllEffectFilter then
        self:FilterAllEffect(false)
        return
    end
    local groupFilter = self:GetGroupFilter(id)
    if groupFilter then
        groupFilter:RemoveFilter(id)
        if not groupFilter:HasFilter() then
            self:RemoveGroupFilter(groupFilter)
        end
    end
    local allEnable = false
    for k, v in pairs(self.groupFilter) do
        if v:IsEnabled() == true then
            allEnable = true
            break
        end
    end
    if allEnable == false then
        self:SetEnable(false)
    end
end

function FunctionSceneFilter:StartFilterByGroup(group)
    local groupConfig = SceneFilterProxy.Instance.groupConfig[group]
    printData(groupConfig)
    for k, v in pairs(groupConfig) do
        self:StartFilter(v.id)
    end
end

function FunctionSceneFilter:EndFilterByGroup(group)
    local groupConfig = SceneFilterProxy.Instance.groupConfig[group]
    for k, v in pairs(groupConfig) do
        self:EndFilter(v.id)
    end
end

function FunctionSceneFilter:IsFilterBy(id)
    local grp = self:GetGroupFilter(id)
    if not grp then
        return false
    end
    return grp:GetFilter(id) ~= nil
end

function FunctionSceneFilter:ShutDownAll()
    self:SetEnable(false)
    for k, v in pairs(self.groupFilter) do
        v:RemoveAll()
        self:RemoveGroupFilter(v)
    end
end

local allEffectFilter = 0

function FunctionSceneFilter:FilterAllEffect(val)
    if val then
        allEffectFilter = allEffectFilter + 1
        if allEffectFilter == 1 then
            Game.EffectManager:Filter(EffectManager.FilterType.All)
        end
    else
        allEffectFilter = allEffectFilter - 1
        if allEffectFilter == 0 then
            Game.EffectManager:UnFilter(EffectManager.FilterType.All)
        end
        if allEffectFilter < 0 then
            allEffectFilter = 0
        end
    end
end

function FunctionSceneFilter:CheckLuaGO(luago)
    if luago then
        self.filterTree.blackBoard.ftarget = luago
        self.filterTree:Update()
        self.filterTree.blackBoard.ftarget = nil
    end
end

function FunctionSceneFilter:SceneCheckLuaGOHandler()
    local luagoMgrs = Game.GameObjectManagers
    for _, v in pairs(luagoMgrs) do
        if v.ForEachLuaGO then
            v:ForEachLuaGO(function(luago)
                self:CheckLuaGO(luago)
            end)
        end
    end
end

function FunctionSceneFilter:SceneCheckFriendNpcHandler(npcs)
    if not npcs then
        npcs = NSceneNpcProxy.Instance:GetAll()
    end
    local IsFriendNpcByData = NpcMonsterUtility.IsFriendNpcByData
    for k, v in pairs(npcs) do
        if IsFriendNpcByData(v.data and v.data.staticData) then
            self:CheckCreature(v)
        end
    end
end
