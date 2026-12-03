-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Main/Import.txt

autoImportPathMap = {}
mConfig_Special = {
    StageBagItemIndex = true,
    EquipFun = true,
    GameConfig = true,
    MapTeleport = true,
    CommonFun = true,
    ItemFun = true,
    TransferTeleport = true,
    SkillHelperFunc = true
}

function reAutoImport(moduleName)
    ClearTableFromG(moduleName)
    return autoImport(moduleName)
end

function ClearTableFromG(moduleName)
    local fullPath = autoImportPathMap[moduleName]
    if fullPath then
        _G[fullPath] = nil
        package.loaded[fullPath] = nil
    end
    autoImportPathMap[moduleName] = nil
    _G[moduleName] = nil
end

function autoImport(moduleName)
    local fullPath = autoImportPathMap[moduleName]
    if fullPath == nil then
        local moduleNameNovice = nil
        if ISNoviceServerType and moduleName ~= "Table_NoviceServer" then
            local p = moduleName:match("^Table_([%w_]+)$")
            local s = moduleName:match("^Scene_([%w_]+)$")
            if not p
                or BranchMgr.IsNO()
                or BranchMgr.IsNOTW()
                or BranchMgr.IsNOEN()
                or BranchMgr.IsNOKR() then
                if s then
                    moduleNameNovice = "Scene_" .. s .. "_NoviceServer"
                elseif mConfig_Special[moduleName]
                    and not BranchMgr.IsNO()
                    and not BranchMgr.IsNOTW()
                    and not BranchMgr.IsNOEN()
                    and not BranchMgr.IsNOKR() then
                    moduleNameNovice = moduleName .. "_NoviceServer"
                end
            else
                moduleNameNovice = "Table_" .. p .. "_NoviceServer"
            end
        end
        if moduleNameNovice then
            fullPath = MyLuaSrv.GetFullPath(moduleNameNovice)
            if fullPath == moduleNameNovice then
                fullPath = nil
            end
        end
        if nil == fullPath then
            fullPath = MyLuaSrv.GetFullPath(moduleName)
        end
        autoImportPathMap[moduleName] = fullPath
    end
    if nil ~= _G[fullPath] then
        return _G[fullPath]
    end
    if nil ~= package.loaded[fullPath] then
        return package.loaded[fullPath]
    end
    if fullPath == nil then
        return nil
    else
        return require(fullPath)
    end
end

function getFullPath(moduleName)
    local fullPath = autoImportPathMap[moduleName]
    if fullPath == nil then
        fullPath = MyLuaSrv.GetFullPath(moduleName)
        autoImportPathMap[moduleName] = fullPath
    end
    return fullPath
end
