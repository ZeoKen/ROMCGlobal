-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Asset/AssetManager_UI.txt

AssetManager_UI = class("AssetManager_UI")
local GetFromUIPool = GOLuaPoolManager.GetFromUIPool
local AddToUIPool = GOLuaPoolManager.AddToUIPool
local GetFromChatPool = GOLuaPoolManager.GetFromChatPool
local GetFromSceneUIPool = GOLuaPoolManager.GetFromSceneUIPool
local GetFromSceneUIMovePool = GOLuaPoolManager.GetFromSceneUIMovePool
local GetFromeAstrolabePool = GOLuaPoolManager.GetFromAstrolabePool

function AssetManager_UI:ctor(assetManager)
    self.assetManager = assetManager
end

function AssetManager_UI:LoadAsset(path, type, callback, owner, custom)
    self.assetManager:LoadAsset(path, type, callback, owner, custom)
end

function AssetManager_UI:UnLoadAsset(path)
    self.assetManager:UnloadAsset(path)
end

function AssetManager_UI:_LoadAndCreate(path, parent)
    local asset = self.assetManager.resManager:SLoad(path)
    if asset == nil then
        return nil
    end
    local go = GameObject.Instantiate(asset)
    LuaGameObject.TrimNameClone(go)
    if not Slua.IsNull(parent) and not Slua.IsNull(go) then
        go.transform:SetParent(parent.transform, false)
    end
    return go
end

function AssetManager_UI:CreateAsset(path, parent)
    local go = GetFromUIPool(Game.GOLuaPoolManager, path, parent)
    if go == nil then
        return self:_LoadAndCreate(path, parent)
    else
        return go
    end
end

function AssetManager_UI:CreateChatAsset(path, parent)
    local go = GetFromChatPool(Game.GOLuaPoolManager, path, parent)
    if go == nil then
        return self:_LoadAndCreate(path, parent)
    else
        return go
    end
end

function AssetManager_UI:CreateSceneUIAsset(path, parent)
    local go = GetFromSceneUIPool(Game.GOLuaPoolManager, path, parent)
    if go == nil then
        return self:_LoadAndCreate(path, parent)
    end
    go.gameObject:SetActive(true)
    return go
end

function AssetManager_UI:CreateAstrolabeAsset(path, parent)
    local go = GetFromeAstrolabePool(Game.GOLuaPoolManager, path, parent)
    if go == nil then
        return self:_LoadAndCreate(path, parent)
    else
        return go
    end
end

function AssetManager_UI:CreateSceneUIAssetOpimized(path, parent)
    local go = GetFromSceneUIMovePool(Game.GOLuaPoolManager, path, parent)
    if go == nil then
        return self:CreateSceneUIAsset(path, parent)
    else
        return go
    end
end
