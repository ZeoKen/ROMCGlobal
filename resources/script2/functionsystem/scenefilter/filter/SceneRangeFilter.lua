-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/SceneFilter/Filter/SceneRangeFilter.txt

SceneRangeFilter = class("SceneRangeFilter")
local FindCreature = SceneCreatureProxy.FindCreature

function SceneRangeFilter.Me()
    if nil == SceneRangeFilter.me then
        SceneRangeFilter.me = SceneRangeFilter.new()
    end
    return SceneRangeFilter.me
end

function SceneRangeFilter:ctor()

end

function SceneRangeFilter.CheckNotTeam(creature)
    if creature:GetCreatureType() == Creature_Type.Player then
        return not TeamProxy.Instance:IsInMyTeam(creature.data.id)
    end
    return creature:GetCreatureType() ~= Creature_Type.Pet
        or creature.data.ownerID == Game.Myself.data.id
        or not TeamProxy.Instance:IsInMyTeam(creature.data.ownerID)
end

function SceneRangeFilter.CheckSameTeam(creature)
    if creature:GetCreatureType() == Creature_Type.Player then
        return TeamProxy.Instance:IsInMyTeam(creature.data.id)
    end
    if creature:GetCreatureType() ~= Creature_Type.Pet then
        return false
    end
    if TeamProxy.Instance:IsInMyTeam(creature.data.id) then
        return true
    end
    if creature.data.ownerID == Game.Myself.data.id then
        return false
    else
        return TeamProxy.Instance:IsInMyTeam(creature.data.ownerID)
    end
end

function SceneRangeFilter.CheckSameGuild(creature)
    if creature:GetCreatureType() == Creature_Type.Player then
        return GuildProxy.Instance:CheckPlayerInMyGuild(creature.data.id)
    end
    if creature:GetCreatureType() ~= Creature_Type.Pet
        or creature.data.ownerID == Game.Myself.data.id then
        return false
    else
        return GuildProxy.Instance:CheckPlayerInMyGuild(creature.data.ownerID)
    end
end

function SceneRangeFilter.CheckNotTeamOther(creature)
    if creature:GetCreatureType() == Creature_Type.Me then
        return false
    end
    local playerID = creature.data.id
    if creature:GetCreatureType() == Creature_Type.Pet then
        playerID = creature.data.ownerID
    end
    local proposeID = WeddingProxy.Instance:Get_Courtship_PlayerId()
    if proposeID and proposeID == playerID then
        return false
    end
    return not TeamProxy.Instance:IsInMyTeam(playerID) and playerID ~= Game.Myself.data.id
end

function SceneRangeFilter.CheckNotGuildOther(creature)
    if creature:GetCreatureType() == Creature_Type.Me then
        return false
    end
    local playerID = creature.data.id
    if creature:GetCreatureType() == Creature_Type.Pet then
        playerID = creature.data.ownerID
    end
    local proposeID = WeddingProxy.Instance:Get_Courtship_PlayerId()
    if proposeID and proposeID == playerID then
        return false
    end
    return not GuildProxy.Instance:CheckPlayerInMyGuild(playerID)
        and playerID ~= Game.Myself.data.id
end

function SceneRangeFilter.CheckAll(creature)
    return true
end

function SceneRangeFilter.CheckAllOther(creature)
    if creature:GetCreatureType() == Creature_Type.Pet then
        return creature.data.ownerID ~= Game.Myself.data.id
    else
        return creature:GetCreatureType() ~= Creature_Type.Me
    end
end

function SceneRangeFilter.CheckSelf(creature)
    if creature:GetCreatureType() == Creature_Type.Pet then
        return creature.data.ownerID == Game.Myself.data.id
    else
        return creature:GetCreatureType() == Creature_Type.Me
    end
end

function SceneRangeFilter.CheckBoothOther(creature)
    if creature:GetCreatureType() == Creature_Type.Me then
        return false
    end
    if creature:GetCreatureType() ~= Creature_Type.Pet then
        return creature:IsInBooth()
    end
    if creature.data.ownerID == Game.Myself.data.id then
        return false
    end
    local owner = FindCreature(creature.data.ownerID)
    if owner == nil then
        return false
    else
        return owner:IsInBooth()
    end
end
