-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Utility/CommonFunHelper.txt

CommonFunHelper = class("CommonFunHelper")

function CommonFunHelper.HasBuffID(userid, buffid)
    local creature = SceneCreatureProxy.FindCreature(userid)
    if creature then
        return creature.data:HasBuffID(buffid)
    else
        return false
    end
end

local function _GetProperty(userid, attrname)
    local creature = SceneCreatureProxy.FindCreature(userid)
    if creature then
        return creature.data:GetProperty(attrname)
    else
        return 0
    end
end

function CommonFunHelper.GetUserHP(userid)
    return _GetProperty(userid, "Hp")
end

function CommonFunHelper.GetProperty(userid, attrname)
    return _GetProperty(userid, attrname)
end

function CommonFunHelper.GetBuffEffectByType(userid, typeParam)
    local creature = SceneCreatureProxy.FindCreature(userid)
    if creature then
        return creature.data:GetBuffEffectByType(typeParam)
    else
        return nil
    end
end

function CommonFunHelper.GetBuffLayer(userid, buffid)
    local creature = SceneCreatureProxy.FindCreature(userid)
    if creature then
        return creature:GetBuffLayer(buffid)
    else
        return 0
    end
end

function CommonFunHelper.HasBuffLayer(userid, buffid, layer)
    local creature = SceneCreatureProxy.FindCreature(userid)
    if creature then
        return creature.data:HasBuffLayer(buffid, layer)
    else
        return false
    end
end
