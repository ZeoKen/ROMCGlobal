-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameObjectManagers/GOManager_SceneBossAnime.txt

GOManager_SceneBossAnime = class("GOManager_SceneBossAnime")

function GOManager_SceneBossAnime:ctor()
    self.animators = {}
    self.pendingAnimID = {}
    self.explicitlyPendingPlayAnimInfo = {}
    self.animStateRecord = {}
end

function GOManager_SceneBossAnime:Clear()
    TableUtility.TableClear(self.animators)
    TableUtility.TableClear(self.pendingAnimID)
    TableUtility.TableClear(self.explicitlyPendingPlayAnimInfo)
end

function GOManager_SceneBossAnime:RegisterGameObject(obj)
    if not obj then
        return
    end
    local objID = obj.ID
    Debug_AssertFormat(0 < objID, "RegisterSceneBossAnime({0}) invalid id: {1}", obj, objID)
    self.animStateRecord[objID] = nil
    local animator = obj:GetComponentProperty(0) or obj:GetComponent(Animator)
    if not animator then
        return
    end
    self.animators[objID] = animator
    if not self.explicitlyPendingPlayAnimInfo or not self.explicitlyPendingPlayAnimInfo[objID] then
        if not self.pendingAnimID or not self.pendingAnimID[objID] then
            local abyssAnime = FunctionAbyssLake.Me():GetObjState(objID)
            if abyssAnime then
                self:PlayAnimation(objID, abyssAnime, 1)
            end
        else
            self:SwitchToAnimation(objID, self.pendingAnimID[objID])
        end
    else
        self:PlayAnimation(objID, self.explicitlyPendingPlayAnimInfo[objID][1],
            self.explicitlyPendingPlayAnimInfo[objID][2])
        self.explicitlyPendingPlayAnimInfo[objID] = nil
    end
    return true
end

function GOManager_SceneBossAnime:UnregisterGameObject(obj)
    local objID = obj.ID
    Debug_AssertFormat(0 < objID, "UnregisterSceneBossAnime({0}) invalid id: {1}", obj, objID)
    self.animators[objID] = nil
    self.animStateRecord[objID] = nil
    return true
end

function GOManager_SceneBossAnime:PlayAnimation(objID, anim, progress)
    if not progress then
        progress = 0
    end
    local animator = self.animators[objID]
    FunctionAbyssLake.Me():RecordObjState(objID, anim)
    if not animator then
        redlog("播放Boss动画失败", tostring(objID), tostring(anim))
        return
    end
    if not anim or not anim:find("show:") then
        GameObjectUtil.SetBehaviourEnabled(animator, true)
        animator:Play(anim, -1, progress)
        self.animStateRecord[objID] = anim
    else
        animator.gameObject:SetActive(tonumber(anim:sub(6)) == 1)
    end
    return true
end

function GOManager_SceneBossAnime:StopAnimation(objID)
    local animator = self.animators[objID]
    if animator then
        GameObjectUtil.SetBehaviourEnabled(animator, false)
        return true
    else
        return
    end
end

function GOManager_SceneBossAnime:SwitchToAnimation(objID, anim)
    return self:PlayAnimation(objID, anim, 1)
end

function GOManager_SceneBossAnime:ClearPendingAnimID()
    TableUtility.TableClear(self.pendingAnimID)
end

function GOManager_SceneBossAnime:SetPendingAnimID(data)
    TableUtility.TableClear(self.pendingAnimID)
    if not data or data.mapid ~= SceneProxy.Instance:GetCurMapID() or not data.animeid then
        return
    end
    for i = 1, #data.animeid do
        self:AddPendingAnimID(data.animeid[i])
    end
end

function GOManager_SceneBossAnime:AddPendingAnimID(id)
    local animData = id and Table_SceneBossAnime[id]
    if animData then
        self.pendingAnimID[animData.ObjID] = animData.Name
        self:SwitchToAnimation(animData.ObjID, animData.Name)
        return
    else
        return
    end
end

function GOManager_SceneBossAnime:ExplicitlyPlaySceneAnime(objID, name, progress)
    progress = math.clamp(progress or 0, 0, 1)
    if not self:PlayAnimation(objID, name, progress) then
        self.explicitlyPendingPlayAnimInfo[objID] = { name, progress }
    end
end

function GOManager_SceneBossAnime:GetAnimator(objID)
    return self.animators[objID]
end

function GOManager_SceneBossAnime:GetCurAnimState(objID)
    return self.animStateRecord[objID]
end

function GOManager_SceneBossAnime:PlayAnimationByID(configID)
    if configID and Table_SceneBossAnime[configID] then
        local objID = Table_SceneBossAnime[configID].ObjID
        local name = Table_SceneBossAnime[configID].Name
        self:PlayAnimation(objID, name, 1)
    end
end
