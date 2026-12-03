-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/CreatureUI/CreatureUIManager.txt

CreatureUIManager = class("CreatureUIManager")
local uiAssetManager = nil
local ArrayClearWithCount = TableUtility.ArrayClearWithCount

function CreatureUIManager:ctor()
    self.waitQueue = {}
    self.frameLoadCount = 1
    uiAssetManager = Game.AssetManager_UI
end

function CreatureUIManager:Update(time, deltaTime)
    for i = 1, self.frameLoadCount do
        if 0 < #self.waitQueue then
            local loadData = table.remove(self.waitQueue, 1)
            if loadData then
                self:_CreateUIAsset(loadData[2], loadData[3], loadData[4], loadData[5], loadData[6])
                if type(loadData[7]) == "function" then
                    loadData[7](loadData[5])
                end
                self:DestroyArray(loadData)
            end
        end
    end
end

function CreatureUIManager:_CreateUIAsset(resourceId, parent, call, callArgs, useMovePool)
    local asset = nil
    if useMovePool then
        asset = uiAssetManager:CreateSceneUIAssetOpimized(resourceId, parent)
    else
        asset = uiAssetManager:CreateSceneUIAsset(resourceId, parent)
    end
    if call then
        call(asset, callArgs)
    end
end

function CreatureUIManager:IsInWaitingQueue(creatureId, resourceId)
    for i = 1, #self.waitQueue do
        local single = self.waitQueue[i]
        if single[1] == creatureId and single[2] == resourceId then
            return true
        end
    end
end

function CreatureUIManager:AsyncCreateUIAsset(creatureId, resourceId, parent, call, callArgs,
    argsDeleter, useMovePool)
    if self:IsInWaitingQueue(creatureId, resourceId) then
        return
    end
    local data = ReusableTable.CreateArray()
    data[1] = creatureId
    data[2] = resourceId
    data[3] = parent
    data[4] = call
    data[5] = callArgs
    if useMovePool == nil then
        useMovePool = false
    end
    data[6] = useMovePool
    data[7] = argsDeleter
    table.insert(self.waitQueue, data)
end

function CreatureUIManager:RemoveCreatureWaitUI(creatureId, resourceId)
    for i = #self.waitQueue, 1, -1 do
        local data = self.waitQueue[i]
        if data and data[1] == creatureId and data[2] == resourceId then
            local data2 = table.remove(self.waitQueue, i)
            if type(data2[7]) == "function" then
                data2[7](data2[5])
            end
            self:DestroyArray(data2)
        end
    end
end

function CreatureUIManager:DestroyArray(arr)
    ArrayClearWithCount(arr, 7)
    ReusableTable.DestroyAndClearArray(arr)
end
