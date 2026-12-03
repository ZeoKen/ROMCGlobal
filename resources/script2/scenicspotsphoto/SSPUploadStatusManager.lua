-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/ScenicSpotsPhoto/SSPUploadStatusManager.txt

autoImport("NetIngScenicSpotPhoto")
autoImport("PhotoFileInfo")
SSPUploadStatusManager = class("SSPUploadStatusManager")
SSPUploadStatusManager.ins = nil

function SSPUploadStatusManager.Ins()
    if SSPUploadStatusManager.ins == nil then
        SSPUploadStatusManager.ins = SSPUploadStatusManager.new()
    end
    return SSPUploadStatusManager.ins
end

local arraySSID = {}
local indicator = 1
local ticketsCount = 1

function SSPUploadStatusManager:SyncUploadStatusToGameServer(s_scenic_spot_id)
    if s_scenic_spot_id == nil or not (0 < #s_scenic_spot_id) then
        return
    end
    for i = 1, #s_scenic_spot_id do
        local ssID = s_scenic_spot_id[i]
        if 0 < ssID then
            table.insert(arraySSID, ssID)
        end
    end
    self:DoSyncUploadStatusToGameServer()
end

function SSPUploadStatusManager:DoSyncUploadStatusToGameServer()
    if not (0 < #arraySSID) then
        return
    end
    if indicator <= #arraySSID then
        local endIndicator = math.min(indicator + ticketsCount - 1, #arraySSID)
        for i = indicator, endIndicator do
            local ssID = arraySSID[i]
            NetIngScenicSpotPhotoNew.Ins():CheckExist(Game.Myself.data.id, ssID,
                function()
                    self:RequestUploadOkSceneryUserCmd(ssID, 1)
                    ticketsCount = ticketsCount + 1
                    self:DoSyncUploadStatusToGameServer()
                end,
                function()
                    self:RequestUploadOkSceneryUserCmd(ssID, 2)
                    ticketsCount = ticketsCount + 1
                    self:DoSyncUploadStatusToGameServer()
                end,
                PhotoFileInfo.OldExtension)
            ticketsCount = ticketsCount - 1
            indicator = indicator + 1
        end
    else
        TableUtility.ArrayClear(arraySSID)
    end
end

function SSPUploadStatusManager:RequestUploadOkSceneryUserCmd(ss_id, status)
    ServiceNUserProxy.Instance:CallUploadOkSceneryUserCmd(ss_id, status)
end
