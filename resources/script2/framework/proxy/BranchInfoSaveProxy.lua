-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/BranchInfoSaveProxy.txt

autoImport("UserSaveInfoData")
BranchInfoSaveProxy = class("BranchInfoSaveProxy", pm.Proxy)
BranchInfoSaveProxy.Instance = nil
BranchInfoSaveProxy.NAME = "BranchInfoSaveProxy"

function BranchInfoSaveProxy:ctor(proxyName, data)
    self.proxyName = proxyName or BranchInfoSaveProxy.NAME
    if BranchInfoSaveProxy.Instance == nil then
        BranchInfoSaveProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self.recordDatas = {}
end

function BranchInfoSaveProxy:HasInfo()
    return self.hasDetailedInfo
end

function BranchInfoSaveProxy:HasRecordData(id)
    return self.recordDatas[id] ~= nil
end

function BranchInfoSaveProxy:RecvUpdateBranchInfoUserCmd(data)
    self.hasDetailedInfo = data.has_detail and data.has_detail ~= 0
    for i = 1, #data.datas do
        local sdata = data.datas[i]
        local single = UserSaveInfoData.new(sdata)
        self.recordDatas[sdata.id] = single
    end
end

function BranchInfoSaveProxy:ClearDetailInfo()
    self.hasDetailedInfo = nil
    TableUtility.TableClear(self.recordDatas)
end

function BranchInfoSaveProxy:GetProfession(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetProfession()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetHeroFeatureLv(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetHeroFeatureLv()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetRoleID(id)
    if self.recordDatas[id] then
        return self.recordDatas[id].roleid
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetRoleName(id)
    if self.recordDatas[id] then
        return self.recordDatas[id].rolename
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetUnusedSkillPoint(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetUnusedSkillPoint()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetProfessionSkill(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetProfessionSkill()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetEquipedSkills(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetEquipedSkills()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetEquipedAutoSkills(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetEquipedAutoSkills()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetBeingSkill(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetBeingSkill()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetBeingInfo(id, beingid)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetBeingInfo(beingid)
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetBeingsArray(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetBeingsArray()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetUsedPoints(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetUsedPoints()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetLearnItemCost(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetLearnItemCost()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetJobLevel(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetJobLevel()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetProfessionType(id)
    if not self.recordDatas[id] then
        return nil
    end
    local profession = self.recordDatas[id]:GetProfession()
    profession = Table_Class[profession]
    return profession and profession.Type or 0
end

function BranchInfoSaveProxy:GetProfessionTypeBranch(id)
    if not self.recordDatas[id] then
        return nil
    end
    local profession = self.recordDatas[id]:GetProfession()
    profession = Table_Class[profession]
    return profession and profession.TypeBranch or 0
end

function BranchInfoSaveProxy:GetAstrobleByID(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetAstroble()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetUserDataByID(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetUserData()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetProps(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetProps()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetUsersaveData(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetActiveStars(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetActiveStars()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetContribute(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetContribute()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetGoldMedal(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetGoldMedal()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetSkillData(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetSkillData()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetPersonalArtifactId(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetPersonalArtifactId()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetGemData(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetGemData()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetSkillOpts(id, opts, skillid)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetSkillOpts(opts, skillid)
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetMultiSkillInvalidOption(id, optionType, skillid)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetMultiSkillInvalidOption(optionType, skillid)
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetExtract(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetExtractData()
    else
        return nil
    end
end

function BranchInfoSaveProxy:GetEquipInfo(id, bagType)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetRoleEquipsSaveDatas(bagType)
    else
        return
    end
end

function BranchInfoSaveProxy:GetMasterSkillProfessData(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetMasterSkillProfessData()
    else
        return
    end
end

function BranchInfoSaveProxy:GetEquipMasterSkillFamilyId(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetEquipMasterSkillFamilyId()
    else
        return
    end
end

function BranchInfoSaveProxy:GetInheritSkillProfessDatas(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetInheritSkillProfessDatas()
    else
        return
    end
end

function BranchInfoSaveProxy:GetInheritSkillLoadSkills(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetInheritSkillLoadSkills()
    else
        return
    end
end

function BranchInfoSaveProxy:GetExtendedCostPoints(id)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetExtendedCostPoints()
    else
        return
    end
end

function BranchInfoSaveProxy:GetTotalCostPointAttrs(id, costPoint)
    if self.recordDatas[id] then
        return self.recordDatas[id]:GetTotalCostPointAttrs(costPoint)
    else
        return
    end
end

function BranchInfoSaveProxy:GetRecordEquipUnloadCards(id)
    local equipInfo = self:GetEquipInfo(id, BagProxy.BagType.RoleEquip)
    local unloadCards = FunctionMultiProfession.Me():GetEquipsUnloadCards(equipInfo)
    return unloadCards
end

function BranchInfoSaveProxy:GetRecordEquipCardsUnloadMoney(id)
    local unloadCards = self:GetRecordEquipUnloadCards(id)
    local money = 0
    local config = GameConfig.EquipRecover.Card
    for i = 1, #unloadCards do
        local card = unloadCards[i]
        money = money + config[card.staticData.Quality]
    end
    return money
end
