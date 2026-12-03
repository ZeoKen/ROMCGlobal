-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/DataStructures/Datas/PetData.txt

autoImport("Table_PetAvatar")
PetData = reusableClass("PetData", NpcData)
PetData.PoolSize = 50

function PetData:ctor()
    PetData.super.ctor(self)
    self.ownerID = nil
end

function PetData:GetHoldScale()
    return (not self.petStaticData or not self.petStaticData.BeHoldScale) and 1
        or self.petStaticData.BeHoldScale
end

function PetData:GetHoldDir()
    return (not self.petStaticData or not self.petStaticData.BeHoldDir) and 0
        or self.petStaticData.BeHoldDir
end

function PetData:GetHoldOffset()
    if not self.petStaticData or not self.petStaticData.BeHoldOffset then
        return PetData.super.GetHoldOffset(self)
    else
        return self.petStaticData.BeHoldOffset
    end
end

function PetData:GetCamp()
    if not self.ownerID then
        return RoleDefines_Camp.NEUTRAL
    end
    local owner = SceneCreatureProxy.FindCreature(self.ownerID)
    if owner then
        return owner.data:GetCamp()
    else
        return PetData.super.GetCamp(self)
    end
end

function PetData:GetTeamID()
    return PetData.super.GetTeamID(self)
end

function PetData:GetGroupTeamID()
    return PetData.super.GetGroupTeamID(self)
end

function PetData:SetOwnerID(ownerID)
    self.ownerID = ownerID
end

function PetData:GetDynamicSkillInfo(skillID)
    return CreatureSkillProxy.Instance:GetDynamicSkillInfoByID(self.staticData.id, skillID)
end

local PART_INDEX = { [5] = "Head", [6] = "Wing", [7] = "Face", [8] = "Tail", [10] = "Mouth" }

local function GetEquipId(id, cfg)
    if not cfg then
        return 0
    end
    for k, v in pairs(cfg) do
        local cfgId = v.id or v.FakeID / 1000
        if id == cfgId then
            return v.FakeID or v.id
        end
    end
    return 0
end

function PetData:GetDressParts()
    local parts = PetData.super.GetDressParts(self)
    if self.petStaticData == nil then
        return parts
    end
    local hasPreviewData = ((FunctionPet.Me())):ExistPreviewData()
    local userData
    if not self.useServerDressData and not hasPreviewData or userData == nil then
        return parts
    end
    local staticParts = NSceneNpcProxy.Instance:GetOrCreatePartsFromStaticData(self.staticData)
    local cloned = NpcData.super.GetDressParts(self, staticParts)
    local bodyID = self:GetBodyId()
    if 0 == cloned[Asset_Role.PartIndex.Body] then
        cloned[Asset_Role.PartIndex.Body] = bodyID
    end
    if not bodyID then
        return
    end
    local petAvatar = Table_PetAvatar[bodyID]
    local previewData = ((FunctionPet.Me())):GetPreviewData()
    for k, v in pairs(cloned) do
        local cfg_key = PART_INDEX[k]
        if v == 0 then
            cloned[k] = previewData
                and previewData[k]
                and petAvatar
                and GetEquipId(previewData[k], petAvatar[cfg_key])
                or parts[k]
        elseif petAvatar and cfg_key and petAvatar[cfg_key] then
            cloned[k] = previewData
                and previewData[k]
                and GetEquipId(previewData[k], petAvatar[cfg_key])
                or GetEquipId(v, petAvatar[cfg_key])
        end
    end
    return cloned
end

function PetData:IsSkillNpc()
    if self:IsPioneerNpc_Detail() then
        return true
    end
    if self:IsSkillNpc_Detail() then
        return not self:NoAccessable()
    end
    if self:IsShadowNpc_Detail() then
        return true
    end
    return self:IsGhostNpc_Detail() and true or false
end

function PetData:IsCopyNpc()
    return self:IsCopyNpc_Detail() and true or false
end

function PetData:IsFollowMaster()
    return self:IsFollowMaster_Detail() and true or false
end

function PetData:GetGuildData()
    if not self.ownerID then
        return PetData.super.GetGuildData(self)
    end
    if not self:IsCopyNpc() and not self:IsFollowMaster() and not self:IsPhantom() then
        return PetData.super.GetGuildData(self)
    end
    local owner = SceneCreatureProxy.FindCreature(self.ownerID)
    if owner then
        return owner.data:GetGuildData()
    else
        return PetData.super.GetGuildData(self)
    end
end

function PetData:DoConstruct(asArray, serverData)
    PetData.super.DoConstruct(self, asArray, serverData)
    if NpcMonsterUtility.IsPetByData(self.staticData) then
        self.type = NpcData.NpcType.Pet
    end
    self.petStaticData = Table_Pet[serverData.npcID]
end

function PetData:GetBodyId()
    local parts = NSceneNpcProxy.Instance:GetOrCreatePartsFromStaticData(self.staticData)
    local DressParts = NpcData.super.GetDressParts(self, parts)
    if 0 ~= DressParts[RoleDefines_EquipBodyIndex.Body] then
        return DressParts[RoleDefines_EquipBodyIndex.Body]
    end
    if not self.petStaticData or not Table_Monster[self.petStaticData.id] then
        return
    else
        return Table_Monster[self.petStaticData.id].Body
    end
end

function PetData:DoDeconstruct(asArray)
    PetData.super.DoDeconstruct(self, asArray)
    self.petStaticData = nil
end
