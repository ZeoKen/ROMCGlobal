-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/SceneFilter/Filter/SceneParamCondFilter.txt

SceneParamCondFilter = class("SceneParamCondFilter")

function SceneParamCondFilter.Me()
    if nil == SceneParamCondFilter.me then
        SceneParamCondFilter.me = SceneParamCondFilter.new()
    end
    return SceneParamCondFilter.me
end

function SceneParamCondFilter:ctor()

end

function SceneParamCondFilter.CheckParam_GUID(creature, paramCond)
    return false
end

function SceneParamCondFilter.CheckParam_LuaGameObjectType(luago, paramCond)
    local comp = luago and luago.transform and luago.transform:GetComponent(LuaGameObject)
    if not comp then
        return
    end
    local type = comp.type
    if not type then
        return type
    end
    return 0 < TableUtility.ArrayFindIndex(paramCond, comp.type)
end

function SceneParamCondFilter.CheckParam_LuaGameObjectID(luago, paramCond)
    local comp = luago and luago.transform and luago.transform:GetComponent(LuaGameObject)
    if not comp then
        return
    end
    local ID = comp.ID
    if not ID then
        return ID
    end
    return 0 < TableUtility.ArrayFindIndex(paramCond, comp.ID)
end
