-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Adventure/AdventureUtil.txt

AdventureUtil = {}

function AdventureUtil:CheckManualUpdateData(note, type)
    if not note then
        return false
    end
    local result = false
    local adventureType = note.update.type
    if type == "AdventureItemNormalListPage" then
        result = adventureType == SceneManual_pb.EMANUALTYPE_FASHION
            or adventureType == SceneManual_pb.EMANUALTYPE_CARD
            or adventureType == SceneManual_pb.EMANUALTYPE_SCENERY
            or adventureType == SceneManual_pb.EMANUALTYPE_COLLECTION
            or adventureType == SceneManual_pb.EMANUALTYPE_TOY
            or adventureType == SceneManual_pb.EMANUALTYPE_FURNITURE
            or adventureType == SceneManual_pb.EMANUALTYPE_EQUIP
    elseif type == "AdventureNpcListPage" then
        result = adventureType == SceneManual_pb.EMANUALTYPE_MONSTER
            or adventureType == SceneManual_pb.EMANUALTYPE_NPC
            or adventureType == SceneManual_pb.EMANUALTYPE_PRESTIGE
    elseif type == "AdventureResearchPage" then
        result = adventureType == SceneManual_pb.EMANUALTYPE_RESEARCH
    else
        if type ~= "AdventureTabItemListPage" then
            LogUtility.Error(string.format("[%s] CheckManualUpdateData() Error : type = %s is not case!",
                self.__cname, tostring(type)))
            return false
        end
        result = adventureType == SceneManual_pb.EMANUALTYPE_PET
            or adventureType == SceneManual_pb.EMANUALTYPE_MOUNT
    end
    return result, adventureType
end

function AdventureUtil:DelayCallback(note, callback)
    local data = note.body
    TimeTickManager.Me():CreateOnceDelayTick(100,
        function(owner, deltaTime)
            if callback then
                callback(data)
            end
        end,
        self)
end
