-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/SaveInfoProxy.txt

SaveInfoProxy = class("SaveInfoProxy", pm.Proxy)
SaveInfoProxy.Instance = nil
SaveInfoProxy.NAME = "SaveInfoProxy"
SaveInfoEnum = { Branch = SceneUser2_pb.ETypeBranch, Record = SceneUser2_pb.ETypeRecord }

function SaveInfoProxy:ctor(proxyName, data)
    self.proxyName = proxyName or SaveInfoProxy.NAME
    if SaveInfoProxy.Instance == nil then
        SaveInfoProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self.savedLastTab = 1
    self.savedLastBranchID = -1
end

local _BranchInfoSaveProxy = BranchInfoSaveProxy
local _MultiProfessionSaveProxy = MultiProfessionSaveProxy

function SaveInfoProxy:CheckHasInfo(type)
    if not self:HasInfo(type) then
        ServiceNUserProxy.Instance:CallQueryProfessionDataDetailUserCmd(type)
    end
end

function SaveInfoProxy:HasInfo(type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:HasInfo()
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:HasInfo()
    else
        return
    end
end

function SaveInfoProxy:GetHeroFeatureLv(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetHeroFeatureLv(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetHeroFeatureLv(id)
    else
        return
    end
end

function SaveInfoProxy:GetPersonalArtifactId(save_id, save_type)
    local search_result, id = nil
    if save_type == SaveInfoEnum.Branch then
        search_result, id = BranchInfoSaveProxy.Instance:GetPersonalArtifactId(save_id)
    elseif save_type == SaveInfoEnum.Record then
        search_result, id = MultiProfessionSaveProxy.Instance:GetPersonalArtifactId(save_id)
    end
    return search_result, id
end

function SaveInfoProxy:SetSavedTabIndex(index)
    self.savedLastTab = index
end

function SaveInfoProxy:GetSavedTabIndex()
    return self.savedLastTab
end

function SaveInfoProxy:SetSavedLastBranchID(branch)
    self.savedLastBranchID = branch
end

function SaveInfoProxy:GetSavedLastBranchID()
    return self.savedLastBranchID
end

function SaveInfoProxy:GetProfession(id, type)
    if type == SaveInfoEnum.Branch then
        local pId = _BranchInfoSaveProxy.Instance:GetProfession(id)
        if pId % 10 ~= 1 or Table_Class[pId].TypeBranch == id then
            return _BranchInfoSaveProxy.Instance:GetProfession(id)
        end
        for k, v in pairs(Table_Class) do
            if v.TypeBranch == id and v.IsOpen then
                return v.id
            end
        end
        return _BranchInfoSaveProxy.Instance:GetProfession(id)
    elseif type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetProfession(id)
    else
        return
    end
end

function SaveInfoProxy:GetRoleID(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetRoleID(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetRoleID(id)
    else
        return
    end
end

function SaveInfoProxy:GetRoleName(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetRoleName(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetRoleName(id)
    else
        return
    end
end

function SaveInfoProxy:GetUnusedSkillPoint(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetUnusedSkillPoint(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetUnusedSkillPoint(id)
    else
        return
    end
end

function SaveInfoProxy:GetProfessionSkill(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetProfessionSkill(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetProfessionSkill(id)
    else
        return
    end
end

function SaveInfoProxy:GetEquipedSkills(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetEquipedSkills(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetEquipedSkills(id)
    else
        return
    end
end

function SaveInfoProxy:GetEquipedAutoSkills(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetEquipedAutoSkills(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetEquipedAutoSkills(id)
    else
        return
    end
end

function SaveInfoProxy:GetBeingSkill(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetBeingSkill(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetBeingSkill(id)
    else
        return
    end
end

function SaveInfoProxy:GetBeingInfo(id, beingid, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetBeingInfo(id, beingid)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetBeingInfo(id, beingid)
    else
        return
    end
end

function SaveInfoProxy:GetBeingsArray(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetBeingsArray(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetBeingsArray(id)
    else
        return
    end
end

function SaveInfoProxy:GetUsedPoints(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetUsedPoints(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetUsedPoints(id)
    else
        return
    end
end

function SaveInfoProxy:GetJobLevel(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetJobLevel(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetJobLevel(id)
    else
        return
    end
end

function SaveInfoProxy:GetProfessionType(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetProfessionType(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetProfessionType(id)
    else
        return
    end
end

function SaveInfoProxy:GetProfessionTypeBranch(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetProfessionTypeBranch(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetProfessionTypeBranch(id)
    else
        return
    end
end

function SaveInfoProxy:GetAstrobleByID(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetAstrobleByID(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetAstrobleByID(id)
    else
        return
    end
end

function SaveInfoProxy:GetUserDataByID(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetUserDataByID(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetUserDataByID(id)
    else
        return
    end
end

function SaveInfoProxy:GetProps(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetProps(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetProps(id)
    else
        return
    end
end

function SaveInfoProxy:GetUsersaveData(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetUsersaveData(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetUsersaveData(id)
    else
        return
    end
end

function SaveInfoProxy:GetSkillData(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetSkillData(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetSkillData(id)
    else
        return
    end
end

function SaveInfoProxy:GetGemData(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetGemData(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetGemData(id)
    else
        return
    end
end

function SaveInfoProxy:GetSkillOpts(id, type, opts, skillid)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetSkillOpts(id, opts, skillid)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetSkillOpts(id, opts, skillid)
    else
        return
    end
end

function SaveInfoProxy:GetMultiSkillInvalidOption(id, type, opts, skillid)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetMultiSkillInvalidOption(id, opts, skillid)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetMultiSkillInvalidOption(id, opts, skillid)
    else
        return
    end
end

function SaveInfoProxy:GetMasterSkillProfessData(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetMasterSkillProfessData(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetMasterSkillProfessData(id)
    else
        return
    end
end

function SaveInfoProxy:GetEquipMasterSkillFamilyId(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetEquipMasterSkillFamilyId(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetEquipMasterSkillFamilyId(id)
    else
        return
    end
end

function SaveInfoProxy:GetInheritSkillProfessDatas(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetInheritSkillProfessDatas(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetInheritSkillProfessDatas(id)
    else
        return
    end
end

function SaveInfoProxy:GetInheritSkillLoadSkills(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetInheritSkillLoadSkills(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetInheritSkillLoadSkills(id)
    else
        return
    end
end

function SaveInfoProxy:GetExtendedCostPoints(id, type)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetExtendedCostPoints(id)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetExtendedCostPoints(id)
    else
        return
    end
end

function SaveInfoProxy:GetTotalCostPointAttrs(id, type, costPoint)
    if type == SaveInfoEnum.Branch then
        return _BranchInfoSaveProxy.Instance:GetTotalCostPointAttrs(id, costPoint)
    end
    if type == SaveInfoEnum.Record then
        return _MultiProfessionSaveProxy.Instance:GetTotalCostPointAttrs(id, costPoint)
    else
        return
    end
end
