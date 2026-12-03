-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/SceneFilter/Filter/SceneTargetFilter.txt

SceneTargetFilter = class("SceneTargetFilter")

function SceneTargetFilter.Me()
    if nil == SceneTargetFilter.me then
        SceneTargetFilter.me = SceneTargetFilter.new()
    end
    return SceneTargetFilter.me
end

function SceneTargetFilter:ctor()

end

function SceneTargetFilter.CheckIsPlayer(creature)
    if not creature then
        return false
    end
    return creature:GetCreatureType() == Creature_Type.Player
        or creature:GetCreatureType() == Creature_Type.Me
        or TeamProxy.Instance:IsInMyTeam(creature.data.id)
end

function SceneTargetFilter.CheckIsNpc(creature)
    if not creature then
        return false
    end
    if creature:GetCreatureType() == Creature_Type.PlotFakeNPlayer then
        return true
    end
    if creature:GetCreatureType() == Creature_Type.Npc then
        return creature.data:IsNpc()
    else
        return false
    end
end

function SceneTargetFilter.CheckIsMonster(creature)
    if not creature then
        return false
    end
    if creature:GetCreatureType() == Creature_Type.Npc then
        return creature.data:IsMonster()
    else
        return false
    end
end

function SceneTargetFilter.CheckIsPet(creature)
    if not creature then
        return false
    end
    if TeamProxy.Instance:IsInMyTeam(creature.data.id) then
        return false
    end
    return creature:GetCreatureType() == Creature_Type.Pet
end

function SceneTargetFilter.CheckIsPetPartner(creature)
    if not creature then
        return false
    end
    return creature:GetCreatureType() == Creature_Type.Pet
end

function SceneTargetFilter.CheckIsLuaGO(luago)
    local ok
    if luago then
        if type(luago) == "userdata" then
            ok = luago.transform and luago.transform:GetComponent(LuaGameObject) ~= nil
        else
            ok = false
        end
    else
        ok = luago
    end
    return ok
end

function SceneTargetFilter.CheckClassifyIsLuaGO(luago)
    return SceneTargetFilter.CheckIsLuaGO(luago)
end

function SceneTargetFilter.CheckClassifyIsCreature(creature)
    local ok
    if creature then
        if type(creature) == "table" then
            ok = creature.data and creature.data.id
        else
            ok = false
        end
    else
        ok = creature
    end
    return ok
end
