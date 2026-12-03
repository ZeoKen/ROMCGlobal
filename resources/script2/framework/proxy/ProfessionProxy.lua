-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/ProfessionProxy.txt

local _TableClear = TableUtility.TableClear
local _TableShallowCopy = TableUtility.TableShallowCopy
local _ArrayFindIndex = TableUtility.ArrayFindIndex
ProfessionProxy = class("ProfessionProxy", pm.Proxy)
ProfessionProxy.Instance = nil
ProfessionProxy.NAME = "ProfessionProxy"
ProfessionProxy.RootClass = { [1] = 1, [150] = 150 }
ProfessionProxy.NoviceC2S = { [1] = 1000, [150] = 2000 }
ProfessionProxy.NoviceBranches = { [1000] = 1, [2000] = 1 }
ProfessionProxy.CommonClass = 500
ProfessionProxy.ClassState = {
    State1 = 1,
    State2 = 2,
    State3 = 3,
    State4 = 4,
    State5 = 5,
    State6 = 6,
    State7 = 7,
    State8 = 8
}
local TICKETPACKAGECHECK, _GameConfigHeroShop = nil

function ProfessionProxy:ctor(proxyName, data)
    TICKETPACKAGECHECK = GameConfig.PackageMaterialCheck.buy_profession
    _GameConfigHeroShop = GameConfig.HeroShop and GameConfig.HeroShop.Items
    self.proxyName = proxyName or ProfessionProxy.NAME
    if ProfessionProxy.Instance == nil then
        ProfessionProxy.Instance = self
    end
    self.professionMap = {}
    self.raceFaceInfo = {}
    self:ParseStaticInfo()
    self:ParseProfession()
    self.fashionSetIndex = 1
end

function ProfessionProxy:ReInit()
    TICKETPACKAGECHECK = GameConfig.PackageMaterialCheck.buy_profession
    _GameConfigHeroShop = GameConfig.HeroShop and GameConfig.HeroShop.Items
    self.professionMap = {}
    self.raceFaceInfo = {}
    self:ParseStaticInfo()
    self:ParseProfession()
    self.fashionSetIndex = 1
end

function ProfessionProxy:ParseStaticInfo()
    ProfessionProxy.humanNovice = 1
    ProfessionProxy.doramNovice = 150
    ProfessionProxy.humanTypical1st = 11
    ProfessionProxy.doramTypical1st = 151
    ProfessionProxy.MultiSexJob1st = { 41 }
    ProfessionProxy.superNovice = GameConfig.SuperNovice.ClassId
    ProfessionProxy.moshentandoushiJob = 203
    ProfessionProxy.shenlongdoushiJob = 213
    ProfessionProxy.ninjaJob = 163
    ProfessionProxy.xiudoumodaoshiJob = 223
    ProfessionProxy.marksman = 173
    ProfessionProxy.SoulLinker = 183
    ProfessionProxy.Tawkwon = 193
    ProfessionProxy.Thanatos = 605
    ProfessionProxy.NedHoge = 615
    ProfessionProxy.Saitama = 625
    ProfessionProxy.Genos = 635
    ProfessionProxy.Hela = 645
    ProfessionProxy.RichMan = 655
    ProfessionProxy.Rathgricy = 665
    ProfessionProxy.Jormungandr = 675
    ProfessionProxy.Heinrich = 685
    ProfessionProxy.Elf = 695
    ProfessionProxy.Thor = 705
    ProfessionProxy.Fenrir = 715
    ProfessionProxy.Khalitzburg = 725
    ProfessionProxy.SaraIrena = 735
    ProfessionProxy.Elynia = 745
    ProfessionProxy.Cook = 755
    ProfessionProxy.Morocc = 765
    ProfessionProxy.Sunshine = 775
    ProfessionProxy.Nameless = 785
    ProfessionProxy.Kafra = 795
    ProfessionProxy.Ais = 815
    ProfessionProxy.Bell = 805
    ProfessionProxy.Oscar = 825
    ProfessionProxy.Himemmeth = 835
    ProfessionProxy.Monokuma = 845
    ProfessionProxy.EnojimaJunko = 855
    ProfessionProxy.specialDepthJobs = {
        ProfessionProxy.moshentandoushiJob, ProfessionProxy.shenlongdoushiJob,
        ProfessionProxy.ninjaJob, ProfessionProxy.xiudoumodaoshiJob, ProfessionProxy.marksman,
        ProfessionProxy.SoulLinker, ProfessionProxy.Tawkwon, ProfessionProxy.Thanatos,
        ProfessionProxy.NedHoge, ProfessionProxy.Saitama, ProfessionProxy.Genos,
        ProfessionProxy.Hela, ProfessionProxy.RichMan, ProfessionProxy.Rathgricy,
        ProfessionProxy.Jormungandr, ProfessionProxy.Heinrich, ProfessionProxy.Elf,
        ProfessionProxy.Thor, ProfessionProxy.Fenrir, ProfessionProxy.Khalitzburg,
        ProfessionProxy.SaraIrena, ProfessionProxy.Elynia, ProfessionProxy.Cook,
        ProfessionProxy.Morocc, ProfessionProxy.Sunshine, ProfessionProxy.Nameless,
        ProfessionProxy.Kafra, ProfessionProxy.Ais, ProfessionProxy.Bell, ProfessionProxy.Oscar,
        ProfessionProxy.Himemmeth, ProfessionProxy.Monokuma, ProfessionProxy.EnojimaJunko
    }
    ProfessionProxy.specialJobs = {
        ProfessionProxy.superNovice, ProfessionProxy.moshentandoushiJob,
        ProfessionProxy.shenlongdoushiJob, ProfessionProxy.xiudoumodaoshiJob,
        ProfessionProxy.ninjaJob, ProfessionProxy.marksman, ProfessionProxy.SoulLinker,
        ProfessionProxy.Tawkwon, ProfessionProxy.Thanatos, ProfessionProxy.NedHoge,
        ProfessionProxy.Saitama, ProfessionProxy.Genos, ProfessionProxy.Hela,
        ProfessionProxy.RichMan, ProfessionProxy.Rathgricy, ProfessionProxy.Jormungandr,
        ProfessionProxy.Heinrich, ProfessionProxy.Elf, ProfessionProxy.Thor, ProfessionProxy.Fenrir,
        ProfessionProxy.Khalitzburg, ProfessionProxy.SaraIrena, ProfessionProxy.Elynia,
        ProfessionProxy.Cook, ProfessionProxy.Morocc, ProfessionProxy.Sunshine,
        ProfessionProxy.Nameless, ProfessionProxy.Kafra, ProfessionProxy.Ais, ProfessionProxy.Bell,
        ProfessionProxy.Oscar, ProfessionProxy.Himemmeth, ProfessionProxy.Monokuma,
        ProfessionProxy.EnojimaJunko
    }
    for i = #ProfessionProxy.specialJobs, 1, -1 do
        if not Table_Class[ ProfessionProxy.specialJobs[i] ] then
            table.remove(ProfessionProxy.specialJobs, i)
        end
    end
    if not ProfessionProxy.specialJobsRawType then
        ProfessionProxy.specialJobsRawType = {}
        for i = 1, #ProfessionProxy.specialJobs do
            local sp = ProfessionProxy.specialJobs[i]
            ProfessionProxy.specialJobsRawType[math.floor(sp / 10)] = 1
        end
    end
    if not ProfessionProxy.specialJobBranches then
        ProfessionProxy.specialJobBranches = {}
        for i = 1, #ProfessionProxy.specialJobs do
            local sp = ProfessionProxy.specialJobs[i]
            local typeBranch = Table_Class[sp] and Table_Class[sp].TypeBranch or nil
            if typeBranch then
                ProfessionProxy.specialJobBranches[typeBranch] = 1
            end
        end
    end
    ProfessionProxy.typical4th = 15
    if not Table_Class[ProfessionProxy.typical4th]
        or Table_Class[ProfessionProxy.typical4th].IsOpen == 0 then
        ProfessionProxy.Forbid4th = true
    else
        ProfessionProxy.Forbid4th = false
    end
end

function ProfessionProxy:ParseProfession()
    self.professTreeByTypes = {}
    local rootClass, rootProfession = nil
    for k, v in pairs(ProfessionProxy.RootClass) do
        rootClass = Table_Class[k]
        rootProfession = ProfessionData.new(rootClass)
        if rootClass then
            self.professionMap[k] = rootProfession
            for i = 1, #rootClass.AdvanceClass do
                self:_ParseProfession(rootClass.AdvanceClass[i], 1, rootProfession)
            end
        end
    end
    local specialJobId = nil
    for i = 1, #ProfessionProxy.specialJobs do
        specialJobId = ProfessionProxy.specialJobs[i]
        if ProfessionProxy.IsHumanRace(specialJobId) then
            rootProfession = self.professionMap[ProfessionProxy.humanNovice]
        elseif ProfessionProxy.IsDoramRace(specialJobId) then
            rootProfession = self.professionMap[ProfessionProxy.doramNovice]
        end
        self:_ParseProfession(specialJobId, 3, rootProfession)
    end
end

function ProfessionProxy:_ParseProfession(classid, depth, rootProfession)
    local class = Table_Class[classid]
    if not class then
        return
    end
    local new = ProfessionData.new
    local value = class
    local value2 = depth or 1
    do
        local profession = new(value, value2)
        self.professionMap[class.id] = profession
        local tree = ProfessionTree.new(rootProfession, profession)
        self:ParseNextProfession(tree, profession)
        self.professTreeByTypes[class.Type] = tree
    end
end

function ProfessionProxy:ParseNextProfession(tree, profession)
    local data = profession.data
    local class, p = nil
    if not data.AdvanceClass then
        return
    end
    for i = 1, #data.AdvanceClass do
        class = Table_Class[ data.AdvanceClass[i] ]
        if class ~= nil then
            p = ProfessionData.new(class)
            self.professionMap[class.id] = p
            profession:AddNext(p)
            self:ParseNextProfession(tree, p)
        end
    end
end

function ProfessionProxy:GetProfessionTreeByType(t)
    if t == 0 then
        return nil
    else
        return self.professTreeByTypes[t]
    end
end

function ProfessionProxy:GetProfessionTreeByClassId(classID)
    local class = Table_Class[classID]
    return class and self:GetProfessionTreeByType(class.Type) or nil
end

function ProfessionProxy:GetDepthByClassId(classID)
    local tree = self:GetProfessionTreeByClassId(classID)
    if not tree then
        return 0
    end
    local p = tree:GetProfessDataByClassID(classID)
    if p then
        return p.depth
    else
        return
    end
end

function ProfessionProxy:GetThisIdPreviousId(id)
    for k, v in pairs(Table_Class) do
        local advanceTable = v.AdvanceClass
        if advanceTable then
            for k1, v1 in pairs(advanceTable) do
                if id == v1 then
                    return v.id
                end
            end
        end
    end
    return nil
end

function ProfessionProxy:GetThisIdJiuZhiTiaoJianLevel(id)
    local conf = Table_Class[id]
    if conf and conf.AdvancedJobOccupation then
        return conf.AdvancedJobOccupation
    end
    redlog("ProfessionProxy:GetThisIdJiuZhiTiaoJianLevel", id, "找不到AdvancedJobOccupation字段")
    if ProfessionProxy.GetSpecialJobDepth(id) == 4 then
        return 70
    end
    local previousId = self:GetThisIdPreviousId(id)
    if not previousId then
        helplog("GetThisIdJiuZhiTiaoJianLevel(id) 检查配置表")
        return
    end
    local previousData = Table_Class[previousId]
    if not previousData.MaxPeak then
        return Table_Class[id].MaxJobLevel - previousData.MaxJobLevel
    end
    local doublePreId = self:GetThisIdPreviousId(previousId)
    if not doublePreId then
        helplog("GetThisIdJiuZhiTiaoJianLevel(id) 检查配置表 id:" .. id
            .. "\t和这个id相关联的地方配置有误！！！")
        return
    end
    local minus = Table_Class[doublePreId].MaxPeak or Table_Class[doublePreId].MaxJobLevel
    return previousData.MaxPeak - minus
end

function ProfessionProxy:GetThisIdJiuZhiBaseLevel(id)
    local classConfig = Table_Class[id]
    if not classConfig then
        return
    end
    if not classConfig.AdvancedOccupation or not classConfig.AdvancedOccupation.BaseLv then
        return
    else
        return classConfig.AdvancedOccupation.BaseLv
    end
end

function ProfessionProxy:GetThisJobLevelForClient(id, level)
    if ProfessionProxy.IsHero(id) then
        return level
    end
    if id ~= 1 and id ~= 1 then
        if id % 10 == 1 then
            return level - 10
        end
        if id % 10 == 2 then
            return level - 50
        end
        if id % 10 == 3 then
            return level - 90
        end
        if id % 10 == 4 then
            return level - 160
        end
        if id % 10 == 5 then
            return level - 220
        end
        helplog("服务器发了错误的东西！！")
    end
    if level < 0 then
        helplog("服务器发了错误的东西！！ 请后端大佬检查代码！！ ")
    end
    return level
end

function ProfessionProxy:GetPreviousProfess(pro)
    local p = self.professionMap[pro]
    if p then
        return p.parentProfession
    else
        return nil
    end
end

function ProfessionProxy:GetAllDepth2PlusJobs()
    self.depth2PlusJobs = self.depth2PlusJobs or {}
    if next(self.depth2PlusJobs) then
        return self.depth2PlusJobs
    end
    for id, _ in pairs(Table_Class) do
        if 2 <= self.GetJobDepth(id) then
            table.insert(self.depth2PlusJobs, id)
        end
    end
    return self.depth2PlusJobs
end

function ProfessionProxy:RecvUpdateBranchInfoUserCmd(data)
    BranchInfoSaveProxy.Instance:RecvUpdateBranchInfoUserCmd(data)
end

function ProfessionProxy:RecvProfessionChangeUserCmd(data)
    self.topScrollViewIconTable = nil
    self.multiProfessionList = nil
end

function ProfessionProxy:RecvProfessionBuyUserCmd(data)
    ServiceNUserProxy.Instance:CallProfessionQueryUserCmd(nil)
end

function ProfessionProxy:SetCurProfessionUserInfo(data)
    self.CurProfessionUserInfo = data
end

function ProfessionProxy:GetCurProfessionUserInfo()
    return self.CurProfessionUserInfo or nil
end

function ProfessionProxy.GetProfessionName(prof, sex)
    local Table_Class2 = Table_Class[prof]
    local rslt = ""
    if not Table_Class2 then
        return rslt
    end
    if not sex then
        sex = 1
    end
    if sex == 2 then
        rslt = Table_Class2.NameZhFemale
    end
    if StringUtil.IsEmpty(rslt) then
        rslt = Table_Class2.NameZh
    end
    return rslt
end

function ProfessionProxy.GetProfessionNameFromSocialData(socialData)
    if type(socialData) == "table" then
        return ProfessionProxy.GetProfessionName(socialData.profession, socialData.gender)
    else
        return ""
    end
end

function ProfessionProxy.GetProfessionNameEn(prof, sex)
    local Table_Class2 = Table_Class[prof]
    local rslt = ""
    if not Table_Class2 then
        return rslt
    end
    if not sex then
        sex = 1
    end
    if sex == 2 then
        rslt = Table_Class2.NameEnFemale
    end
    if StringUtil.IsEmpty(rslt) then
        rslt = Table_Class2.NameEn
    end
    return rslt
end

function ProfessionProxy:RecvProfessionQueryUserCmd(data)
    xdlog("RecvProfessionQueryUserCmd")
    self.topScrollViewIconTable = nil
    self.multiProfessionList = nil
    self.ProfessionQueryUserTable = {}
    local Instance = ProfessionProxy.Instance
    local SetCurTypeBranch = Instance.SetCurTypeBranch
    local curbranch
    if data == nil or data.body == nil then
        curbranch = false
    else
        curbranch = data.body.curbranch
    end
    SetCurTypeBranch(Instance, curbranch)
    if self.server_novice_branch_convert_patch then
        TableUtility.TableClear(self.server_novice_branch_convert_patch)
    else
        self.server_novice_branch_convert_patch = {}
    end
    if data ~= nil and data.body ~= nil and data.body.items ~= nil then
        local items = data.body.items
        local str = [[ProfessionQueryUserCmd: 
]]
        local formatStr = "Branch:%s, Prof:%s"
        for i = 1, #items do
            local data2 = items[i]
            str = str .. string.format(formatStr, data2.branch, data2.profession) .. "\n"
            local client_use_novice_branch = self.NoviceC2S[data2.profession]
            if client_use_novice_branch and data2.branch ~= client_use_novice_branch then
                self.server_novice_branch_convert_patch[client_use_novice_branch] = data2.branch
                data2.branch = client_use_novice_branch
            end
        end
        xdlog(str)
    end
    if data ~= nil and data.body ~= nil and data.body.items ~= nil then
        local items = data.body.items
        local haveFoundOriginBranch = false
        for i = 1, #items do
            local data2 = items[i]
            if data2.isbuy == nil then
                helplog("isbuy 服务器没发！！！！")
            end
            local Isjust1stJob = nil
            local branch, ProcessNoviceBranchValueS2C = self.ProcessNoviceBranchValueS2C(data2.branch,
                data2.profession)
            Isjust1stJob = ProcessNoviceBranchValueS2C
            data2.branch = branch
            self.ProfessionQueryUserTable[data2.branch] = {}
            self.ProfessionQueryUserTable[data2.branch].branch = data2.branch
            self.ProfessionQueryUserTable[data2.branch].profession = data2.profession
            self.ProfessionQueryUserTable[data2.branch].joblv = data2.joblv
            self.ProfessionQueryUserTable[data2.branch].isbuy = data2.isbuy
            if data2.branch == self.curTypeBranch then
                self.ProfessionQueryUserTable[data2.branch].iscurrent = true
            end
            if Isjust1stJob == true then
                self.ProfessionQueryUserTable[data2.branch].Isjust1stJob = true
            end
            if data2.isbuy == false then
                haveFoundOriginBranch = true
            end
        end
        local haveFoundCurrentProf = false
        local curId = MyselfProxy:GetMyProfession()
        for _, v in pairs(self.ProfessionQueryUserTable) do
            if v.profession == curId then
                haveFoundCurrentProf = true
                break
            end
        end
        if not haveFoundCurrentProf then
            local curClassData = Table_Class[curId]
            if haveFoundOriginBranch == false
                or not self.ProfessionQueryUserTable[curClassData.TypeBranch] then
                self.ProfessionQueryUserTable[curClassData.TypeBranch] = {}
                self.ProfessionQueryUserTable[curClassData.TypeBranch].branch = curClassData.TypeBranch
                self.ProfessionQueryUserTable[curClassData.TypeBranch].profession = curId
                self.ProfessionQueryUserTable[curClassData.TypeBranch].joblv = MyselfProxy.Instance:JobLevel()
                self.ProfessionQueryUserTable[curClassData.TypeBranch].isbuy = false
                self.ProfessionQueryUserTable[curClassData.TypeBranch].iscurrent = true
                ProfessionProxy.Instance:SetCurTypeBranch(curClassData.TypeBranch)
            elseif self.ProfessionQueryUserTable[curClassData.TypeBranch].profession < curId then
                self.ProfessionQueryUserTable[curClassData.TypeBranch].profession = curId
                self.ProfessionQueryUserTable[curClassData.TypeBranch].joblv = MyselfProxy.Instance:JobLevel()
                self.ProfessionQueryUserTable[curClassData.TypeBranch].iscurrent = true
                ProfessionProxy.Instance:SetCurTypeBranch(curClassData.TypeBranch)
            end
        end
        if not self.curTypeBranch and self.GetJobDepth() == 1 then
            local curClassData = Table_Class[curId]
            local tempBranchData = Table_Branch[curClassData.TypeBranch]
            local raw_brotherList = string.split(tempBranchData.brother_list, ",")
            local brotherBranch, brotherBranchData = nil
            for i = 1, #raw_brotherList do
                brotherBranch = tonumber(raw_brotherList[i])
                brotherBranchData = Table_Branch[brotherBranch]
                if (not brotherBranchData.gender or brotherBranchData.gender == self:GetCurSex())
                    and self.ProfessionQueryUserTable[brotherBranch] then
                    self.ProfessionQueryUserTable[brotherBranch].iscurrent = true
                    ProfessionProxy.Instance:SetCurTypeBranch(brotherBranch)
                    break
                end
            end
        end
        self.hasdora = false
        self.hashuman = false
        self.hasdora2nd = false
        self.hashuman2nd = false
        for _, v in pairs(self.ProfessionQueryUserTable) do
            local prof = v.profession
            if not ProfessionProxy.IsDoramRace(prof) or ProfessionProxy.IsNovice(prof) then
                if ProfessionProxy.IsHumanRace(prof) and not ProfessionProxy.IsNovice(prof) then
                    self.hashuman = true
                    if 2 <= self.GetJobDepth(prof) then
                        self.hashuman2nd = true
                    end
                end
            else
                self.hasdora = true
                if 2 <= self.GetJobDepth(prof) then
                    self.hasdora2nd = true
                end
            end
        end
    end
    if data ~= nil and data.body ~= nil and data.body.datas ~= nil then
        local raceInfo = data.body.datas
        for i = 1, #raceInfo do
            local data2 = raceInfo[i]
            if not self.raceFaceInfo[data2.race] then
                self.raceFaceInfo[data2.race] = {}
            end
            self.raceFaceInfo[data2.race].hair = data2.hair
            self.raceFaceInfo[data2.race].eye = data2.eye
        end
    end
    local str = ""
    local format = "JobID：%s, BranchID:%s, isBuy:%s, isCurrent:%s, Isjust1stJob:%s"
    for k, v in pairs(self.ProfessionQueryUserTable) do
        str = str
            .. string.format(format, v.profession, v.branch, v.isbuy, v.iscurrent, v.Isjust1stJob)
            .. "\n"
    end
    helplog(str)
end

function ProfessionProxy:HasMPInfo()
    if not self.ProfessionQueryUserTable then
        return
    end
    local c = 0
    for k, v in pairs(self.ProfessionQueryUserTable) do
        c = c + 1
    end
    return 1 < c
end

function ProfessionProxy:GetProfessionRaceFaceInfo(race)
    if self.raceFaceInfo[race] then
        return self.raceFaceInfo[race].hair, self.raceFaceInfo[race].eye
    end
    if not GameConfig.Profession.race_info or not GameConfig.Profession.race_info[race] then
        return
    end
    local defaultRaceInfo = GameConfig.Profession.race_info[race]
    if self:GetCurSex() == 1 then
        return defaultRaceInfo.male_hair, defaultRaceInfo.male_eye
    else
        return defaultRaceInfo.female_hair, defaultRaceInfo.female_eye
    end
end

function ProfessionProxy:ReplaceUserDataByProfession(userdata, profession)
    local ori_profession = userdata:Get(UDEnum.PROFESSION)
    local sex = userdata:Get(UDEnum.SEX)
    local ori_race = self.GetRaceByProfession(ori_profession)
    local race = self.GetRaceByProfession(profession)
    if race == ori_race then
        return
    end
    local classpfn = Table_Class[profession]
    local body = sex == 1 and classpfn.MaleBody or classpfn.FemaleBody
    local hair, eye = self:GetProfessionRaceFaceInfo(race)
    return body, hair, eye
end

function ProfessionProxy.GetOriginalEye(eyeid, bodyid)
    local eyeSex = nil
    local bodyData = Table_Body[bodyid]
    local bodyFeature = bodyData and bodyData.Feature
    if bodyFeature and 0 < bodyFeature & FeatureDefines_Body.Fashion then
        if 0 < bodyFeature & FeatureDefines_Body.Female then
            local Female = Asset_Role.Gender.Female
            eyeSex = Female or Asset_Role.Gender.Male
        else
            eyeSex = Asset_Role.Gender.Male
        end
    end
    local eyeConfig = Table_Eye[eyeid]
    if not eyeSex or not eyeConfig or eyeConfig.Sex == eyeSex then
        return eyeid
    end
    local pairItem = eyeConfig.PairItemID
    return pairItem
end

function ProfessionProxy:GetProfessionQueryUserTable()
    return self.ProfessionQueryUserTable or {}
end

function ProfessionProxy:GetHighestProfessionByTypeBranch(typeBranch)
    if not self.ProfessionQueryUserTable then
        return
    end
    return self.ProfessionQueryUserTable[typeBranch]
        and self.ProfessionQueryUserTable[typeBranch].profession
end

function ProfessionProxy:HasHumanNoviceInfo()
    if not self.ProfessionQueryUserTable then
        return
    end
    if not self.ProfessionQueryUserTable[0]
        or self.ProfessionQueryUserTable[0].profession ~= self.humanNovice then
        return
    else
        return true
    end
end

function ProfessionProxy:HasDoramNoviceInfo()
    if not self.ProfessionQueryUserTable then
        return
    end
    if not self.ProfessionQueryUserTable[0]
        or self.ProfessionQueryUserTable[0].profession ~= self.doramNovice then
        return
    else
        return true
    end
end

function ProfessionProxy:GetGeneraData()
    local datas = {}
    for i = 1, #GameConfig.BaseAttrConfig do
        local data = {}
        local single = GameConfig.BaseAttrConfig[i]
        local prop = Game.Myself.data.props:GetPropByName(single)
        local extraP = MyselfProxy.Instance.extraProps:GetPropByName(single)
        local data2 = {}
        data2.prop = prop
        data2.extraP = extraP
        if self.attr then
            data2.addData = self.attr[prop.propVO.id] or 0
            local maxProp = Game.Myself.data.props:GetPropByName("Max" .. data2.prop.propVO.name)
            maxProp = maxProp and maxProp.propVO or nil
            maxProp = maxProp and maxProp.id or -999
            data2.maxAddData = self.attr[maxProp] or 0
        end
        data2.type = BaseAttributeView.cellType.normal
        table.insert(datas, data2)
    end
    return datas
end

function ProfessionProxy:SetCurTypeBranch(curTypeBranch)
    self.curTypeBranch = curTypeBranch
end

function ProfessionProxy:GetCurTypeBranch()
    return self.curTypeBranch
end

function ProfessionProxy:GetFixedData()
    local datas = AdventureDataProxy.Instance:GetAllFixProp()
    if 0 < #datas then
        table.sort(datas,
            function(l, r)
                return l.prop.propVO.id < r.prop.propVO.id
            end)
    end
    return datas
end

function ProfessionProxy:IsThisIdYiJiuZhi(id)
    if not id then
        return false
    end
    local curOcc = Game.Myself.data:GetCurOcc()
    self.curProfessionId = curOcc.profession
    if self.curProfessionId == id then
        return true
    end
    local curProfessionData = Table_Class[self.curProfessionId]
    local thisIdClassData = Table_Class[id]
    if curProfessionData == nil then
        return false
    end
    if thisIdClassData == nil then
        return false
    end
    local serverData = ProfessionProxy.Instance:GetProfessionQueryUserTable()[thisIdClassData.TypeBranch]
    if serverData then
        return id <= serverData.profession
    end
    if self.GetJobDepth(id) ~= 1 then
        return false
    end
    local AdvanceClass = thisIdClassData.AdvanceClass
    do
        local sData = nil
        for k, v in pairs(AdvanceClass) do
            sData = Table_Class[v]
                and ProfessionProxy.Instance:GetProfessionQueryUserTable()[Table_Class[v].TypeBranch]
            if sData and id <= sData.profession then
                return true
            end
        end
    end
    return false
end

function ProfessionProxy:IsThisIdYiGouMai(id)
    local curOcc = Game.Myself.data:GetCurOcc()
    if not curOcc or not curOcc.professionData or not curOcc.professionData.TypeBranch then
        return false
    end
    self.curProfessionId = curOcc.profession
    local S_ProfessionDatas = ProfessionProxy.Instance:GetProfessionQueryUserTable()
    for k, v in pairs(S_ProfessionDatas) do
        if v.iscurrent then
            self.curTypeBranch = v.branch
        end
    end
    local jobDepth = self.GetJobDepth(id)
    if jobDepth == 1 then
        local Table_Class2 = Table_Class[id]
        local SClassData = nil
        for k, v in pairs(ProfessionProxy.Instance:GetProfessionQueryUserTable()) do
            SClassData = Table_Class[v.profession]
            if SClassData and Table_Class2.Type == SClassData.Type then
                return true
            end
        end
    elseif 2 <= jobDepth then
        local thisIdClassData = Table_Class[id]
        local thisIdBranch = thisIdClassData and thisIdClassData.TypeBranch
        local S_table = ProfessionProxy.Instance:GetProfessionQueryUserTable()
        if S_table[thisIdBranch] ~= nil and not S_table[thisIdBranch].Isjust1stJob then
            return true
        end
        if not thisIdClassData or self.curTypeBranch ~= thisIdClassData.TypeBranch then
            return false
        end
        return self.GetJobDepth(self.curProfessionId) ~= 1
    elseif jobDepth == 0 then
        local thisIdBranch = Table_Class[id].TypeBranch
        local S_table = ProfessionProxy.Instance:GetProfessionQueryUserTable()
        local prof
        if S_table[thisIdBranch] ~= nil and self.GetRaceByProfession(prof) == Table_Class[id].Race then
            return true
        end
    end
    return false
end

function ProfessionProxy:IsThisNoviceIdYiGouMai(id)
    if not ProfessionProxy.IsNovice(id) then
        return
    end
    local S_table = ProfessionProxy.Instance:GetProfessionQueryUserTable()
    if self.IsHumanRace(id) then
        for k, v in pairs(S_table) do
            if self.IsHumanRace(v.profession) then
                return true
            end
        end
        return
    end
    if not self.IsDoramRace(id) then
        return
    end
    for k, v in pairs(S_table) do
        if self.IsDoramRace(v.profession) then
            return true
        end
    end
end

function ProfessionProxy:Isjust1stJob(id)
    local thisIdBranch = Table_Class[id].TypeBranch
    local S_table = ProfessionProxy.Instance:GetProfessionQueryUserTable()
    if S_table[thisIdBranch] == nil or not S_table[thisIdBranch].Isjust1stJob then
        return
    else
        return true
    end
end

function ProfessionProxy:IsThisIdKeGouMai(id)
    if not ProfessionProxy.ProfInSale(id) then
        return false
    end
    if ProfessionProxy.IsNovice(id) then
        return true
    end
    local jobDepth = self.GetJobDepth(id)
    if jobDepth == 1 then
        return false
    end
    if jobDepth == 2 or ProfessionProxy.GetSpecialJobDepth(id) == 3 then
        if self.IsDoramRace(id) and self.hasdora2nd then
            return true
        end
        if self.IsHumanRace(id) and self.hashuman2nd then
            return true
        end
    elseif ProfessionProxy.IsHero(id) then
        return true
    end
    return false
end

function ProfessionProxy:CheckHeroCanBuy(profId)
    local profData = profId and Table_Class[profId]
    local advanceClass = profData and profData.HeroAdvanceClass
    if not advanceClass or not (0 < #advanceClass) then
        return true
    end
    for i = 1, #advanceClass do
        if self:IsThisIdYiJiuZhi(advanceClass[i]) then
            return true, profData.HeroAdvanceClass
        end
    end
    return false, profData.HeroAdvanceClass
end

function ProfessionProxy:isOriginProfession(id)
    local thisClassData = Table_Class[id]
    if thisClassData == nil then
        return false
    end
    local S_data = ProfessionProxy.Instance:GetProfessionQueryUserTable()
    local isOriginProfession = false
    for k, v in pairs(S_data) do
        if v.isbuy == false
            and Table_Class[v.profession].Type == thisClassData.Type
            and Table_Class[v.profession].Race == thisClassData.Race then
            isOriginProfession = true
            break
        end
    end
    return isOriginProfession
end

function ProfessionProxy:IsMPOpen()
    if FunctionUnLockFunc.Me():CheckCanOpen(9006) == false then
        return false
    end
    local isOpen = false
    local S_data = ProfessionProxy.Instance:GetProfessionQueryUserTable()
    for k, v in pairs(S_data) do
        if 3 <= self.GetJobDepth(v.profession) then
            isOpen = true
        end
    end
    return isOpen
end

function ProfessionProxy:HasDepth2Class()
    local isOpen = false
    local S_data = ProfessionProxy.Instance:GetProfessionQueryUserTable()
    for k, v in pairs(S_data) do
        if 2 <= self.GetJobDepth(v.profession) then
            isOpen = true
        end
    end
    return isOpen
end

function ProfessionProxy:GetRightMoneyNumberAndMoneyTypeForThisId(id)
    if not GameConfig.SystemForbid.OpenJapanMultiJobs then
        return
    end
    local isOriginProfession = self:isOriginProfession(id)
    if isOriginProfession then
        local needmoney = GameConfig.Profession.price_zeny or 10000
        return needmoney, Table_Item[100]
    end
    if self:IsThisIdFirstBoughtOtherBranchId(id) then
        local needmoney = GameConfig.Profession.price_zeny_other_first or 2000000
        local item_100 = Table_Item[100]
        return needmoney, Table_Item[100]
    end
    local allProfTicket = GameConfig.Profession.all_profession_ticket or 6553
    return 1, Table_Item[allProfTicket]
end

function ProfessionProxy:GetJapanRightMoneyNumberAndMoneyTypeForThisId(id)
    local isOriginProfession = self:isOriginProfession(id)
    if isOriginProfession then
        local needmoney = GameConfig.Profession.price_zeny or 10000
        return needmoney, Table_Item[100]
    end
    if self:IsThisIdFirstBoughtOtherBranchId(id) then
        local needmoney = GameConfig.Profession.price_zeny_other_first or 2000000
        local item_100 = Table_Item[100]
        return needmoney, Table_Item[100]
    end
    local allProfTicket = GameConfig.Profession.all_profession_ticket or 6553
    return 1, Table_Item[allProfTicket]
end

function ProfessionProxy:GetMoneyNumberAndMoneyTypeForPurchaseThisId(id)
    if GameConfig.ProfessionExchangeTicket == nil then
        if ApplicationInfo.IsRunOnEditor() then
            MsgManager.FloatMsg(nil, "策划没有上传  GameConfig.ProfessionExchangeTicket！！！！")
        end
    else
        local typeBranch = self.GetTypeBranchFromProf(id)
        local branchConfig = Table_Branch[typeBranch]
        local ticketID = branchConfig and branchConfig.item
        if ticketID and 0 < BagProxy.Instance:GetItemNumByStaticID(ticketID, TICKETPACKAGECHECK) then
            return 1, Table_Item[ticketID]
        end
    end
    if ProfessionProxy.Instance:isOriginProfession(id) then
        return GameConfig.Profession.price_zeny, Table_Item[100]
    end
    local isHero = self.IsHero(id)
    local collaborHero = GameConfig.Profession.collabor_hero
    local isCollabor = not not (collaborHero and 0 < _ArrayFindIndex(collaborHero, id))
    if isHero then
        if isCollabor then
            local typeBranch = self.GetTypeBranchFromProf(id)
            local branchConfig = Table_Branch[typeBranch]
            allProfTicket = branchConfig and branchConfig.item
        else
            allProfTicket = GameConfig.Profession.hero_ticket_id
        end
    else
        allProfTicket = GameConfig.Profession.all_profession_ticket or 6553
    end
    if allProfTicket then
        return 1, Table_Item[allProfTicket]
    else
        return
    end
end

function ProfessionProxy:JudgeTicketAndShowOrHide(id, callback)
    if not GameConfig.SystemForbid.OpenJapanMultiJobs then
        return false
    end
    local Ihaveticket = false
    local branch = Table_Class[id].TypeBranch
    local ticketName = ""
    local branch2 = Table_Class[id].TypeBranch
    if ProfessionProxy.IsNovice(id) then
        branch2 = ProfessionProxy.NoviceC2S[id]
    end
    local branchConfig = Table_Branch[branch2]
    local NameZh = Table_Item[branchConfig.item].NameZh
    ticketName = NameZh or ""
    if not branchConfig
        or not branchConfig.item
        or not (0 < BagProxy.Instance:GetItemNumByStaticID(branchConfig.item, TICKETPACKAGECHECK)) then
        return Ihaveticket
    end
    do
        local customtext = Table_Sysmsg[25540].Text
        local replacestr = ticketName
        customtext = string.format(customtext, replacestr)
        local dont = LocalSaveProxy.Instance:GetDontShowAgain(25540)
        if dont == nil then
            MsgManager.DontAgainConfirmMsgByIDWithCustomText(customtext, 25540,
                function()
                    ServiceNUserProxy.Instance:CallProfessionBuyUserCmd(branch2, true)
                end,
                function()
                    self:PurchaseLogic(id, callback)
                end)
        else
            ServiceNUserProxy.Instance:CallProfessionBuyUserCmd(branch2, true)
        end
    end
    return Ihaveticket
end

function ProfessionProxy.CanChangeProfession(failPrompt)
    if ((HomeManager.Me())):IsAtHome() then
        return true
    end
    local mapid = Game.MapManager:GetMapID()
    local canChangeMaps = GameConfig.Profession and GameConfig.Profession.canChangeFieldMap
    if canChangeMaps and 0 < _ArrayFindIndex(canChangeMaps, mapid) then
        return true
    end
    local mapType = Table_Map[mapid].Type
    local canChange = false
    if mapType == 4 or mapType == 6 then
        canChange = true
    elseif mapType == 3 then
        local dungeonIns = DungeonProxy.Instance
        if dungeonIns.roguelikeRaid then
            local subScenes = SceneProxy.Instance.currentScene.subScenes
            local curRoomIndex = dungeonIns.roguelikeRaid.curRoomIndex
            if subScenes and curRoomIndex and 0 < curRoomIndex then
                mapid = subScenes[curRoomIndex]
            end
        end
        canChange = Table_MapRaid and Table_MapRaid[mapid] and Table_MapRaid[mapid].ChangeClass == 1
    end
    if failPrompt and not canChange then
        MsgManager.ShowMsgByID(failPrompt)
    end
    return canChange
end

function ProfessionProxy.CanChangeProfession4NewPVPRule(failPrompt)
    local _ArrayFindIndex = TableUtility.ArrayFindIndex
    if ((HomeManager.Me())):IsAtHome() then
        return true
    end
    local isRogue = Game.MapManager:IsPVEMode_Roguelike()
    if isRogue then
        local raid = DungeonProxy.Instance.roguelikeRaid
        local curRoomType
        if raid and curRoomType == 7 then
            return true
        end
    end
    if Game.MapManager:IsPVPMode_AsyncPvpRaid_InBattle() then
        if failPrompt then
            MsgManager.ShowMsgByID(failPrompt)
        end
        return false, false
    end
    local mapid = Game.MapManager:GetMapID()
    local raidid = Game.MapManager:GetRaidID()
    local canChange = true
    if raidid == 0 then
        local canChangeMaps = GameConfig.Profession and GameConfig.Profession.canChangeFieldMap
        if canChangeMaps and 0 < _ArrayFindIndex(canChangeMaps, mapid) then
            return true, true
        end
    elseif Table_MapRaid and Table_MapRaid[raidid] then
        local canChangeRaidType = GameConfig.Profession and GameConfig.Profession.canChangeRaidType
        local forbidChangeEquipRaidType = GameConfig.Profession
            and GameConfig.Profession.forbidChangeEquipRaidType
        local raidType = Table_MapRaid[raidid].Type
        if not forbidChangeEquipRaidType
            or not raidType
            or not (0 < _ArrayFindIndex(forbidChangeEquipRaidType, raidType)) then
            canChange = canChangeRaidType
                and raidType
                and 0 < _ArrayFindIndex(canChangeRaidType, raidType)
        else
            if failPrompt then
                MsgManager.ShowMsgByID(failPrompt)
            end
            return false, false
        end
    end
    if failPrompt and not canChange then
        MsgManager.ShowMsgByID(failPrompt)
    end
    return canChange, true
end

function ProfessionProxy:PurchaseFunc(id, callback)
    if not self.CanChangeProfession4NewPVPRule(25389) then
        return
    end
    local isOriginProfession = self:isOriginProfession(id)
    local branch = Table_Class[id].TypeBranch
    if ProfessionProxy.IsNovice(id) then
        branch = ProfessionProxy.NoviceC2S[id]
    end
    local branchConfig = Table_Branch[branch]
    if branchConfig
        and branchConfig.item
        and 0 < BagProxy.Instance:GetItemNumByStaticID(branchConfig.item, TICKETPACKAGECHECK) then
        local ticketConfig = Table_Item[branchConfig.item]
        local costStr = ticketConfig.NameZh
        MsgManager.ConfirmMsgByID(43287,
            function()
                ServiceNUserProxy.Instance:CallProfessionBuyUserCmd(branch, true)
            end,
            nil, nil, costStr)
        return
    end
    if isOriginProfession then
        local needmoney = GameConfig.Profession.price_zeny or 0
        if MyselfProxy.Instance:GetROB() < needmoney then
            local sysMsgID = 25419
            local item_100 = Table_Item[100]
            MsgManager.ShowMsgByID(sysMsgID, item_100.NameZh)
        else
            local item_100 = Table_Item[100]
            local costStr = item_100.NameZh .. "x" .. needmoney
            MsgManager.ConfirmMsgByID(9630,
                function()
                    ServiceNUserProxy.Instance:CallProfessionBuyUserCmd(branch, true)
                end,
                nil, nil, costStr, Table_Class[id].NameZh)
        end
    else
        local allProfTicket = nil
        local isHero = self.IsHero(id)
        if isHero then
            local collaborHero = GameConfig.Profession.collabor_hero
            local isCollabor = not not (collaborHero and 0 < _ArrayFindIndex(collaborHero, id))
            if isCollabor and callback then
                callback()
                return
            end
            allProfTicket = GameConfig.Profession.hero_ticket_id
        else
            local all_profession_ticket = GameConfig.Profession.all_profession_ticket
            allProfTicket = all_profession_ticket or 6553
        end
        local allProfTicketItem = Table_Item[allProfTicket]
        if not allProfTicketItem
            or not (0 < BagProxy.Instance:GetItemNumByStaticID(allProfTicket, TICKETPACKAGECHECK)) then
            if callback then
                callback()
            end
        else
            local costStr = string.format(ZhString.Friend_RecallRewardItem, 1,
                allProfTicketItem.NameZh)
            MsgManager.ConfirmMsgByID(9630,
                function()
                    if isHero then
                        local typeBranch = ProfessionProxy.GetTypeBranchFromProf(id)
                        ServiceSceneUser3Proxy.Instance:CallHeroBuyUserCmd(typeBranch)
                    else
                        ServiceNUserProxy.Instance:CallProfessionBuyUserCmd(branch, true)
                    end
                end,
                nil, nil, costStr, Table_Class[id].NameZh)
        end
    end
end

function ProfessionProxy:PurchaseLogic(id, callback)
    local isOriginProfession = self:isOriginProfession(id)
    local needmoney, moneyType = self:GetRightMoneyNumberAndMoneyTypeForThisId(id)
    local classData = Table_Class[id]
    if not classData then
        helplog("!!!这个id找不到没法买！")
        return
    end
    local branch = classData.TypeBranch
    if isOriginProfession then
        if MyselfProxy.Instance:GetROB() < needmoney then
            local sysMsgID = 25419
            local item_100 = Table_Item[100]
            MsgManager.ShowMsgByID(sysMsgID, item_100.NameZh)
        else
            helplog("1branch:" .. branch)
            ServiceNUserProxy.Instance:CallProfessionBuyUserCmd(branch, true)
        end
        return true
    end
    if self:IsThisIdFirstBoughtOtherBranchId(id) then
        if MyselfProxy.Instance:GetROB() < needmoney then
            local sysMsgID = 25419
            local item_100 = Table_Item[100]
            MsgManager.ShowMsgByID(sysMsgID, item_100.NameZh)
        else
            helplog("2branch:" .. branch)
            ServiceNUserProxy.Instance:CallProfessionBuyUserCmd(branch, true)
        end
        return true
    end
    do
        local allProfTicket = GameConfig.Profession.all_profession_ticket or 6553
        if moneyType.id ~= allProfTicket then
            return
        end
        local allProfTicketItem = Table_Item[allProfTicket]
        if not allProfTicketItem
            or not (0 < BagProxy.Instance:GetItemNumByStaticID(allProfTicket, TICKETPACKAGECHECK)) then
            if callback then
                callback()
            end
        else
            local costStr = string.format(ZhString.Friend_RecallRewardItem, 1,
                allProfTicketItem.NameZh)
            MsgManager.ConfirmMsgByID(9630,
                function()
                    ServiceNUserProxy.Instance:CallProfessionBuyUserCmd(branch, true)
                end,
                nil, nil, costStr, Table_Class[id].NameZh)
        end
    end
end

function ProfessionProxy:TryPurchaseHero(id)
    local ticketID = GameConfig.Profession.hero_ticket_id or 6971
    return 0 < BagProxy.Instance:GetItemNumByStaticID(ticketID, TICKETPACKAGECHECK) or false
end

function ProfessionProxy:IsThisIdFirstBoughtOtherBranchId(id)
    if BranchMgr.IsJapan() then
        local isUseZeny = MyselfProxy.Instance:getVarByType(Var_pb.EVARTYPE_FIRST_DIFF_BRANCH_MONEY_BUY)
        if not isUseZeny or isUseZeny.value ~= 1 then
            return false
        else
            return false
        end
    end
    local S_data = ProfessionProxy.Instance:GetProfessionQueryUserTable()
    local originProfession = nil
    for k, v in pairs(S_data) do
        if v.isbuy == false then
            originProfession = v.profession
        end
    end
    if not originProfession then
        helplog("if originProfession == false then")
        return true
    end
    for k, v in pairs(S_data) do
        if v.isbuy == true and Table_Class[originProfession].Type ~= Table_Class[v.profession].Type then
            return false
        end
    end
    return true
end

function ProfessionProxy:NeedShowSelfData(targetBranch)
    local currentBranch = ProfessionProxy.Instance:GetCurTypeBranch()
    return currentBranch == targetBranch
end

function ProfessionProxy:NeedShowSaveInfoData(targetBranch)
    local cursaveData = BranchInfoSaveProxy.Instance:GetUsersaveData(targetBranch)
    return cursaveData and true or false
end

function ProfessionProxy:SetTopScrollChooseID(id)
    self.topScrollChooseID = id
end

function ProfessionProxy:GetTopScrollChooseID()
    return self.topScrollChooseID
end

function ProfessionProxy:ShouldThisIdVisible(id)
    if 0 < ProfessionProxy.GetSpecialJobDepth(id) then
        return true
    end
    local find2ndJobId = id - id % 10 + 2
    return (self:IsThisIdYiJiuZhi(find2ndJobId) or not (3 <= self.GetJobDepth(id))) and true
        or false
end

function ProfessionProxy:GetThisIdChuShiId(id)
    local TypeBranch = Table_Class[id] and Table_Class[id].TypeBranch
    return TypeBranch and Table_Branch[TypeBranch] and Table_Branch[TypeBranch].base_id
end

function ProfessionProxy:GetThisJobIdXi(id)
    if not Table_Class or not Table_Class[id] then
        helplog("无该系职业" .. id)
        return
    end
    local result = math.modf(Table_Class[id].TypeBranch / 10 % 100)
    if result == 0 then
        helplog("该系职业" .. id .. "\t\t居然为0")
    end
    return result
end

function ProfessionProxy:GetAllProfessionDatasOfRace(race)
    self.raceProfessionMap = self.raceProfessionMap or {}
    if not next(self.raceProfessionMap) then
        for _, data in pairs(Table_Class) do
            if data.Race then
                self.raceProfessionMap[data.Race] = self.raceProfessionMap[data.Race] or {}
                table.insert(self.raceProfessionMap[data.Race], data)
            end
        end
    end
    return race and self.raceProfessionMap[race]
end

function ProfessionProxy:GetTopScrollViewIconTable()
    if self.topScrollViewIconTable then
        return self.topScrollViewIconTable
    end
    self.topScrollViewIconTable = {}
    local S_data = ProfessionProxy.Instance:GetProfessionQueryUserTable()
    local hashuman, hasdora = nil
    for _, v in pairs(S_data) do
        local prof = v.profession
        if not ProfessionProxy.IsDoramRace(prof) or ProfessionProxy.IsNovice(prof) then
            if ProfessionProxy.IsHumanRace(prof) and not ProfessionProxy.IsNovice(prof) then
                hashuman = true
            end
        else
            hasdora = true
        end
    end
    if hashuman then
        for k, v in pairs(Table_Class) do
            if self.GetJobDepth(v.id) == 1 and not self.IsDoramRace(v.id) then
                local thisXi = self:GetThisJobIdXi(v.id)
                local job = {}
                job.id = v.id
                job.Type = thisXi
                job.isGrey = true
                job.order = v.Type
                table.insert(self.topScrollViewIconTable, job)
            end
        end
        local prof, v = nil
        for i = 1, #ProfessionProxy.specialJobs do
            prof = ProfessionProxy.specialJobs[i]
            if ProfessionProxy.IsHumanRace(prof) then
                v = Table_Class[prof]
                if v then
                    local thisXi = self:GetThisJobIdXi(v.id)
                    local job = {}
                    job.id = v.id
                    job.Type = thisXi
                    job.isGrey = true
                    job.order = v.Type
                    table.insert(self.topScrollViewIconTable, job)
                end
            end
        end
    elseif not Table_Class
        or not Table_Class[ProfessionProxy.humanNovice]
        or not Table_Class[ProfessionProxy.humanTypical1st] then
        helplog("人族(初心者)没配，请检查配置表")
    else
        local v0 = Table_Class[ProfessionProxy.humanNovice]
        local v = Table_Class[ProfessionProxy.humanTypical1st]
        local thisXi = self:GetThisJobIdXi(v.id)
        local job = {}
        job.id = v0.id
        job.Type = thisXi
        job.isGrey = true
        job.order = v.Type
        table.insert(self.topScrollViewIconTable, job)
    end
    if hasdora then
        for k, v in pairs(Table_Class) do
            if self.GetJobDepth(v.id) == 1 and self.IsDoramRace(v.id) then
                local thisXi = self:GetThisJobIdXi(v.id)
                local job = {}
                job.id = v.id
                job.Type = thisXi
                job.isGrey = true
                job.order = v.Type
                table.insert(self.topScrollViewIconTable, job)
            end
        end
        local prof, v = nil
        for i = 1, #ProfessionProxy.specialJobs do
            prof = ProfessionProxy.specialJobs[i]
            if ProfessionProxy.IsDoramRace(prof) then
                v = Table_Class[prof]
                if v then
                    local thisXi = self:GetThisJobIdXi(v.id)
                    local job = {}
                    job.id = v.id
                    job.Type = thisXi
                    job.isGrey = true
                    job.order = v.Type
                    table.insert(self.topScrollViewIconTable, job)
                end
            end
        end
    elseif not Table_Class
        or not Table_Class[ProfessionProxy.doramNovice]
        or not Table_Class[ProfessionProxy.doramTypical1st] then
        helplog("多兰族(初心喵)没配，请检查配置表")
    else
        local v0 = Table_Class[ProfessionProxy.doramNovice]
        local v = Table_Class[ProfessionProxy.doramTypical1st]
        local thisXi = self:GetThisJobIdXi(v.id)
        local job = {}
        job.id = v0.id
        job.Type = thisXi
        job.isGrey = true
        job.order = v.Type
        table.insert(self.topScrollViewIconTable, job)
    end
    local cacheForbiddenProf = ProfessionProxy.GetBannedProfessions()
    local unLockFunc = FunctionUnLockFunc.Me()
    local ipairs2 = ipairs
    local value = GameConfig.MenuUnlockProfession or {}
    for _, menuId in ipairs2(value) do
        if not unLockFunc:CheckCanOpen(menuId) then
            local menuData = Table_Menu[menuId]
            if menuData and menuData.event and menuData.event.type == "unlockprofession" then
                local ipairs3 = ipairs
                local value2 = menuData.event.param or {}
                for _, professionId in ipairs3(value2) do
                    cacheForbiddenProf[professionId] = 1
                end
            end
        end
    end
    if cacheForbiddenProf and next(cacheForbiddenProf) then
        for i = #self.topScrollViewIconTable, 1, -1 do
            if self.topScrollViewIconTable[i]
                and nil ~= cacheForbiddenProf[self.topScrollViewIconTable[i].id] then
                table.remove(self.topScrollViewIconTable, i)
            end
        end
    end
    local curOcc = Game.Myself.data:GetCurOcc()
    local curProfessionId = curOcc.profession
    local chushiid = 0
    for k, v in pairs(S_data) do
        if v.isbuy == false then
            chushiid = self:GetThisIdChuShiId(v.profession)
        end
    end
    for k, v in pairs(self.topScrollViewIconTable) do
        if v.id == chushiid then
            v.order = 999999
            v.isGrey = false
        elseif self:IsThisIdYiGouMai(v.id) then
            v.isGrey = false
            v.order = 1000 - v.Type
        else
            v.isGrey = true
            v.order = -v.Type
        end
    end
    table.sort(self.topScrollViewIconTable,
        function(l, r)
            return l.order > r.order
        end)
    return self.topScrollViewIconTable
end

function ProfessionProxy:GetValidJobList()
    if self.multiProfessionList then
        TableUtility.ArrayClear(self.multiProfessionList)
    else
        self.multiProfessionList = {}
    end
    local S_data = ProfessionProxy.Instance:GetProfessionQueryUserTable()
    local hashuman, hasdora = nil
    local humanDepth = 0
    local doramDepth = 0
    for k, v in pairs(S_data) do
        local prof = v.profession
        if ProfessionProxy.IsDoramRace(prof) then
            hasdora = true
            local jobDepth = self.GetJobDepth(prof)
            if doramDepth < jobDepth then
                doramDepth = jobDepth
            end
        elseif ProfessionProxy.IsHumanRace(prof) then
            hashuman = true
            local jobDepth = self.GetJobDepth(prof)
            if humanDepth < jobDepth then
                humanDepth = jobDepth
            end
        end
        local classConfig = Table_Class[prof]
        local jobBranch = k
        local branchInfo = Table_Branch[jobBranch]
        if classConfig then
            if not branchInfo or not branchInfo.gender or branchInfo.gender == self:GetCurSex() then
                local data = {}
                data.id = prof
                data.isUnlock = true
                data.branch = jobBranch
                data.order = classConfig and classConfig.Type
                if not self.multiProfessionList[jobBranch]
                    or self.multiProfessionList[jobBranch].id < data.id then
                    self.multiProfessionList[jobBranch] = data
                end
            end
        end
    end
    if 1 <= humanDepth and S_data[0] and S_data[0].profession == ProfessionProxy.humanNovice then
        self.multiProfessionList[0] = nil
    end
    if 1 <= doramDepth and S_data[0] and S_data[0].profession == ProfessionProxy.doramNovice then
        self.multiProfessionList[0] = nil
    end
    for k, v in pairs(self.multiProfessionList) do
        if S_data[k] and S_data[k].isbuy == false then
            local branchConfig = Table_Branch[k]
            if branchConfig then
                local raw_brotherList = string.split(branchConfig.brother_list, ",")
                for i = 1, #raw_brotherList do
                    local branchid = tonumber(raw_brotherList[i])
                    local targetBranchInfo = Table_Branch[branchid]
                    if targetBranchInfo then
                        if not targetBranchInfo.gender
                            or targetBranchInfo.gender == self:GetCurSex() then
                            local proList = targetBranchInfo
                                and string.split(targetBranchInfo.profession_list, ",")
                            if proList then
                                local classConfig = Table_Class[tonumber(proList[1])]
                                local data = {}
                                data.id = targetBranchInfo.base_id
                                data.baseid = targetBranchInfo.base_id
                                data.isUnlock = true
                                data.branch = branchid
                                data.order = classConfig and classConfig.Type
                                if not self.multiProfessionList[branchid] then
                                    self.multiProfessionList[branchid] = data
                                    xdlog("添加假分支", classConfig.id, branchid, classConfig.Type)
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    if hashuman then
        if 1 <= humanDepth then
            for k, v in pairs(Table_Branch) do
                if not self.multiProfessionList[k] and not ProfessionProxy.IsNovice(v.base_id) then
                    if not v.gender or v.gender == self:GetCurSex() then
                        local proList = string.split(v.profession_list, ",")
                        local targetClass = proList and tonumber(proList[1])
                        local classConfig = targetClass and Table_Class[targetClass]
                        if classConfig and not ProfessionProxy.IsDoramRace(classConfig.id) then
                            local jobData = {}
                            jobData.id = targetClass
                            jobData.baseid = v.base_id
                            jobData.advClass = targetClass
                            jobData.isUnlock = false
                            jobData.branch = classConfig.TypeBranch
                            jobData.order = classConfig.Type
                            self.multiProfessionList[k] = jobData
                        end
                    end
                end
            end
            local prof, v = nil
            for i = 1, #ProfessionProxy.specialJobs do
                prof = ProfessionProxy.specialJobs[i]
                if ProfessionProxy.IsHumanRace(prof) and not ProfessionProxy.IsHero(prof) then
                    v = Table_Class[prof]
                    if v then
                        local jobBranch = v.TypeBranch
                        local jobData = {}
                        jobData.id = v.id
                        jobData.baseid = Table_Branch[jobBranch].base_id
                        jobData.isUnlock = false
                        jobData.order = v.Type
                        jobData.branch = jobBranch
                        if not self.multiProfessionList[jobBranch] then
                            self.multiProfessionList[jobBranch] = jobData
                        end
                    end
                end
            end
        end
    elseif not Table_Class
        or not Table_Class[ProfessionProxy.humanNovice]
        or not Table_Class[ProfessionProxy.humanTypical1st] then
        helplog("人族(初心者)没配，请检查配置表")
    else
        local v0 = Table_Class[ProfessionProxy.humanNovice]
        local v = Table_Class[ProfessionProxy.humanTypical1st]
        local jobBranch = v0.TypeBranch
        local jobData = {}
        jobData.id = v0.id
        jobData.baseid = v0.id
        jobData.isUnlock = false
        jobData.order = v.Type
        jobData.branch = jobBranch
        self.multiProfessionList[jobBranch] = jobData
    end
    if hasdora then
        if S_data[0] and S_data.profession == ProfessionProxy.doramNovice then
            local v0 = Table_Class[S_data.profession]
            local advClass = v0.AdvanceClass
            for k, v in pairs(Table_Class) do
                if ProfessionProxy.GetJobDepth(v.id) == 0
                    and self.IsDoramRace(v.id)
                    and _ArrayFindIndex(advClass, v.id) == 0 then
                    local jobData = {}
                    jobData.id = v.id
                    jobData.baseid = Table_Branch[v.TypeBranch].base_id
                    jobData.isUnlock = false
                    jobData.order = v.Type
                    jobData.branch = v.TypeBranch
                    self.multiProfessionList[v.TypeBranch] = jobData
                end
            end
        end
        local prof, v = nil
        for i = 1, #ProfessionProxy.specialJobs do
            prof = ProfessionProxy.specialJobs[i]
            if ProfessionProxy.IsDoramRace(prof) and not ProfessionProxy.IsHero(prof) then
                v = Table_Class[prof]
                if v then
                    local jobBranch = v.TypeBranch
                    local jobData = {}
                    jobData.id = v.id
                    jobData.baseid = Table_Branch[jobBranch].base_id
                    jobData.isUnlock = false
                    jobData.order = v.Type
                    jobData.branch = jobBranch
                    if not self.multiProfessionList[jobBranch] then
                        self.multiProfessionList[jobBranch] = jobData
                    end
                end
            end
        end
    elseif not Table_Class
        or not Table_Class[ProfessionProxy.doramNovice]
        or not Table_Class[ProfessionProxy.doramTypical1st] then
        helplog("多兰族(初心喵)没配，请检查配置表")
    else
        local v0 = Table_Class[ProfessionProxy.doramNovice]
        local v = Table_Class[ProfessionProxy.doramTypical1st]
        local jobBranch = v.TypeBranch
        local jobData = {}
        jobData.id = v0.id
        jobData.baseid = v0.id
        jobData.isUnlock = false
        jobData.order = v.Type
        jobData.branch = jobBranch
        self.multiProfessionList[jobBranch] = jobData
    end
    for k, v in pairs(Table_Branch) do
        if v.profession_skill and not self.multiProfessionList[k] then
            local proList = string.split(v.profession_list, ",")
            local targetClass = proList and tonumber(proList[1])
            local jobData = {}
            jobData.id = targetClass
            jobData.baseid = v.base_id
            jobData.advClass = targetClass
            jobData.isUnlock = false
            jobData.branch = k
            jobData.order = math.modf(k / 10)
            self.multiProfessionList[k] = jobData
        end
    end
    self:RefreshBannedProfList()
    if self.forbiddenProfMap and next(self.forbiddenProfMap) then
        for id, _ in pairs(self.forbiddenProfMap) do
            local classConfig = Table_Class[id]
            local jobBranch = classConfig and classConfig.TypeBranch
            if not S_data[jobBranch]
                and not self:CheckBranchShowValid(id)
                and self.multiProfessionList[jobBranch] then
                self.multiProfessionList[jobBranch] = nil
            end
        end
    end
    local curOcc = Game.Myself.data:GetCurOcc()
    local curProfessionId = curOcc.profession
    local curTypeBranch = ProfessionProxy.GetTypeBranchFromProf(curProfessionId)
    local chushiid = 0
    for k, v in pairs(S_data) do
        if v.isbuy == false then
            self:GetThisIdChuShiId(v.profession)
        end
    end
    for k, v in pairs(self.multiProfessionList) do
        if k == curTypeBranch then
            v.order = 99999
        elseif self:IsThisIdYiGouMai(v.id) then
            if self.IsDoramRace(v.id) then
                v.order = 2000 - k
            else
                v.order = 4000 - k
            end
        elseif self.IsDoramRace(v.id) then
            v.order = -k - 2000
        else
            v.order = -k
        end
    end
    local tempList = {}
    for k, v in pairs(self.multiProfessionList) do
        local classType = math.modf(v.branch / 10)
        local profTypeList = tempList[classType] or { Type = classType }
        if not profTypeList.order or v.order > profTypeList.order then
            profTypeList.order = v.order
        end
        local branchList = profTypeList.branchList or {}
        table.insert(branchList, v)
        profTypeList.branchList = branchList
        tempList[classType] = profTypeList
    end
    for k, v in pairs(tempList) do
        local branchList = v.branchList
        table.sort(branchList,
            function(l, r)
                return l.branch < r.branch
            end)
    end
    local str = ""
    local format = "职业大分支 %s, 子BranchType:%s，排序"
    for k, v in pairs(tempList) do
        if v.branchList and 0 < #v.branchList then
            local branchStr = ""
            for i = 1, #v.branchList do
                branchStr = branchStr .. v.branchList[i].branch .. "/"
            end
            str = str .. string.format(format, k, branchStr, v.order) .. "\n"
        end
    end
    xdlog(str)
    local result = {}
    for k, v in pairs(tempList) do
        table.insert(result, v)
    end
    table.sort(result,
        function(l, r)
            if not l.order or not r.order then
                return
            end
            return l.order > r.order
        end)
    return result
end

function ProfessionProxy:GetMultiProfessionList()
    return self.multiProfessionList or {}
end

function ProfessionProxy:RefreshBannedProfList()
    local cache_forbidden_Prof = ProfessionProxy.GetBannedProfessions()
    local unLockFunc = FunctionUnLockFunc.Me()
    local ipairs2 = ipairs
    local value = GameConfig.MenuUnlockProfession or {}
    for _, menuId in ipairs2(value) do
        if not unLockFunc:CheckCanOpen(menuId) then
            local menuData = Table_Menu[menuId]
            if menuData and menuData.event and menuData.event.type == "unlockprofession" then
                local ipairs3 = ipairs
                local value2 = menuData.event.param or {}
                for _, professionId in ipairs3(value2) do
                    cache_forbidden_Prof[professionId] = 1
                end
            end
        end
    end
    self.forbiddenProfMap = {}
    _TableShallowCopy(self.forbiddenProfMap, cache_forbidden_Prof)
end

function ProfessionProxy:CheckProfIsBanned(classid)
    if not self.forbiddenProfMap then
        return false
    end
    return nil ~= self.forbiddenProfMap[classid]
end

function ProfessionProxy:DoesThisIdCanBuyBranch(id, branch)
    if self.GetJobDepth(id) ~= 1 then
        helplog("GetThisIdCanBuyBranch reviewCode id:" .. id)
    end
    for k, v in pairs(Table_Class[id].AdvanceClass) do
        if Table_Class[v] and Table_Class[v].TypeBranch == branch then
            return true
        end
    end
    return false
end

function ProfessionProxy:GetCurSex()
    local userData = Game.Myself.data.userdata
    if not userData then
        return 1
    end
    local gender = userData:Get(UDEnum.SEX)
    return gender or 1
end

function ProfessionProxy:SafeSetColor(object, colorKey)
    if ColorUtil[colorKey] then
        object = ColorUtil.CareerFlag4
    else
        helplog("策划配置表问题！！！请策划检查ColorUtil！！！表中缺乏colorKey：" .. colorKey
            .. "！！！！")
    end
end

function ProfessionProxy:SafeGetColorFromColorUtil(colorKey)
    if ColorUtil[colorKey] then
        return ColorUtil[colorKey]
    end
    helplog("策划配置表问题！！！请策划检查ColorUtil！！！表中缺乏colorKey：" .. colorKey
        .. "！！！！")
    return Color(1, 1, 1, 1)
end

function ProfessionProxy.ProcessNoviceBranchValueS2C(branch, profession)
    local base_id = Table_Branch[branch] and Table_Branch[branch].base_id
    if not base_id or not Table_Class[base_id] or Table_Class[base_id].TypeBranch ~= 0 then
        return branch
    end
    if not profession or base_id == profession then
        return 0
    end
    if not Table_Class[profession] or not Table_Class[profession].TypeBranch then
        return branch
    else
        return Table_Class[profession].TypeBranch, true
    end
end

function ProfessionProxy.GetProfessDepthByClassID(classID)
    return classID % 10
end

ProfessionData = class("ProfessionData")

function ProfessionData:ctor(data, depth)
    if not data then
        return
    end
    self.id = data.id
    self.data = data
    self.depth = depth or 0
    self.nextProfessions = {}
    self.parentProfession = nil
end

function ProfessionData:GetNextByBranch(typeBranch)
    return self.nextProfessions[typeBranch]
end

function ProfessionData:AddNext(profession)
    profession:SetParent(self)
    profession.depth = self.depth + 1
    self.nextProfessions[profession.data.TypeBranch] = profession
end

function ProfessionData:SetParent(parent)
    self.parentProfession = parent
end

ProfessionTree = class("ProfessionTree")

function ProfessionTree:ctor(root, transferRoot)
    self.root = root
    self.transferRoot = transferRoot
end

function ProfessionTree:GetProfessDataByClassID(classID)
    if self.transferRoot then
        return self:RecurseFindClass(self.transferRoot, classID)
    else
        return nil
    end
end

function ProfessionTree:RecurseFindClass(profess, classID)
    if not profess then
        return nil
    end
    if profess.id == classID then
        return profess
    end
    do
        local find = nil
        for branch, profession in pairs(profess.nextProfessions) do
            find = self:RecurseFindClass(profession, classID)
            if find then
                return find
            end
        end
    end
    return nil
end

function ProfessionTree:InitSkillPath(classID)
    if self.classID ~= classID then
        self.classID = classID
        self.paths = {}
        self:RecurseParsePathByProfess(self.transferRoot, Table_Class[self.classID].TypeBranch)
        ProfessionTree.HandlePath(self.paths)
    end
end

function ProfessionTree:RecurseParsePathByProfess(data, typeBranch)
    if not data then
        return
    end
    do
        local skills = Table_Class[data.id].Skill
        if not skills then
            return
        end
        ProfessionTree.ParsePath(skills, self.paths, data.id)
        for k, v in pairs(data.nextProfessions) do
            if k == typeBranch then
                self:RecurseParsePathByProfess(v, typeBranch)
            end
        end
    end
end

function ProfessionTree.HandlePath(paths)
    local requiredID, values, value, posData, requiredData, combine, sortId, requiredIDs, multiSkill = nil
    local map = ReusableTable.CreateTable()
    for y, datas in pairs(paths) do
        for x, data in pairs(datas) do
            requiredIDs = data.requiredIDs
            if requiredIDs then
                for i = 1, #requiredIDs do
                    requiredID = data.requiredIDs[i]
                    if requiredID ~= nil then
                        values = map[requiredID]
                        if values == nil then
                            values = {}
                            map[requiredID] = values
                        end
                        value = values[x]
                        if value == nil then
                            value = {}
                            values[x] = value
                        end
                        sortId = math.floor(data.id / 1000)
                        value[#value + 1] = sortId
                        local pos = ProfessionTree.GetPos(requiredID, data.profession)
                        posData = pos or { 0, 0 }
                        requiredData = paths[ posData[2] ][ posData[1] ]
                        multiSkill = requiredData.multiSkill
                        if multiSkill == nil then
                            multiSkill = {}
                            requiredData.multiSkill = multiSkill
                        end
                        multiSkill[sortId] = 1
                    end
                end
            else
                requiredID = data.requiredID
                if requiredID ~= nil then
                    values = map[requiredID]
                    if values == nil then
                        values = {}
                        map[requiredID] = values
                    end
                    value = values[x]
                    if value == nil then
                        value = {}
                        values[x] = value
                    end
                    sortId = math.floor(data.id / 1000)
                    value[#value + 1] = sortId
                    if 1 < #value then
                        local pos = ProfessionTree.GetPos(requiredID, data.profession)
                        posData = pos or { 0, 0 }
                        requiredData = paths[ posData[2] ][ posData[1] ]
                        combine = requiredData.combine
                        if combine == nil then
                            combine = {}
                            requiredData.combine = combine
                            combine[ value[1] ] = 1
                        end
                        combine[sortId] = 1
                    end
                end
            end
        end
    end
    ReusableTable.DestroyAndClearTable(map)
end

function ProfessionTree.ParsePath(skills, paths, profession)
    if not skills then
        return
    end
    do
        local skill, posData, path, requiredID, requiredSkills = nil
        for i = 1, #skills do
            skill = skills[i]
            posData = ProfessionTree.GetPos(skill, profession)
            skill = Table_Skill[skill]
            if posData then
                path = paths[ posData[2] ]
                if path == nil then
                    path = {}
                    paths[ posData[2] ] = path
                end
                if skill.Contidion then
                    local skills2 = skill.Contidion.skills
                    requiredSkills = skills2 or nil
                else
                    requiredSkills = nil
                end
                if skill.Contidion then
                    local skillid = skill.Contidion.skillid
                    requiredID = skillid or nil
                else
                    requiredID = nil
                end
                if requiredID then
                    requiredID = math.floor(requiredID / 1000) * 1000 + 1
                end
                path[ posData[1] ] = {
                    id = skill.id,
                    requiredID = requiredID,
                    profession = profession
                }
                if requiredSkills then
                    local skills2 = {}
                    local skillid = 0
                    for i2 = 1, #requiredSkills do
                        skillid = math.floor(requiredSkills[i2] / 1000) * 1000 + 1
                        skills2[#skills2 + 1] = skillid
                    end
                    path[ posData[1] ] = {
                        id = skill.id,
                        requiredIDs = skills2,
                        profession = profession
                    }
                end
            end
        end
    end
end

function ProfessionTree.GetPos(skillid, profession)
    local data = Table_SkillMould[skillid]
    if data == nil then
        return nil
    end
    local pos = data.Pos
    if pos ~= nil and 0 < #pos then
        return pos
    end
    pos = data.ProfessionPos
    if pos == nil or profession == nil then
        return nil
    else
        return pos[profession]
    end
end

function ProfessionProxy.IsDoramForbidden()
    return not Table_Class
        or not Table_Class[ProfessionProxy.doramNovice]
        or GameConfig.roleDolanOpen == 0
end

function ProfessionProxy.GetJobDepth(profession)
    local curId = profession or MyselfProxy:GetMyProfession()
    return curId == 1 and 0 or curId % 10
end

function ProfessionProxy.GetSpecialJobDepth(profession)
    local curId = profession or MyselfProxy:GetMyProfession()
    local rawType = math.floor(curId / 10)
    return nil == ProfessionProxy.specialJobsRawType[rawType] and -1 or curId % 10
end

function ProfessionProxy.GetRaceByProfession(profId)
    if not profId then
        profId = MyselfProxy:GetMyProfession()
    end
    if ProfessionProxy.IsHumanRace(profId) then
        return ECHARRACE.ECHARRACE_HUMAN
    end
    if ProfessionProxy.IsDoramRace(profId) then
        return ECHARRACE.ECHARRACE_CAT
    else
        return
    end
end

function ProfessionProxy.IsHumanRace(profId)
    return ProfessionProxy.CheckRace(profId or MyselfProxy:GetMyProfession(),
        ECHARRACE.ECHARRACE_HUMAN)
end

function ProfessionProxy.IsDoramRace(profId)
    return ProfessionProxy.CheckRace(profId or MyselfProxy:GetMyProfession(),
        ECHARRACE.ECHARRACE_CAT)
end

function ProfessionProxy.IsNovice(profId)
    if not profId then
        profId = MyselfProxy:GetMyProfession()
    end
    return profId == ProfessionProxy.humanNovice or profId == ProfessionProxy.doramNovice
end

function ProfessionProxy.CheckRace(profId, race)
    local profData = profId and Table_Class[profId]
    return profData ~= nil and profData.Race == race
end

function ProfessionProxy:GetMaxHeroFeatureLv()
    if nil ~= self.maxHeroFeatureLv then
        return self.maxHeroFeatureLv
    end
    self.maxHeroFeatureLv = GameConfig.Profession.max_hero_featureLv or 7
    return self.maxHeroFeatureLv
end

function ProfessionProxy:GetMidHeroFeatureLv()
    if nil ~= self.midHeroFeatureLv then
        return self.midHeroFeatureLv
    end
    self.midHeroFeatureLv = GameConfig.Profession.hero_featureMidLv or 4
    return self.midHeroFeatureLv
end

function ProfessionProxy.IsHero(profId)
    local profData = profId and Table_Class[profId]
    return profData and profData.FeatureSkill ~= nil
end

function ProfessionProxy.GetBoughtProfessionIdThroughBranch(branch)
    if nil ~= ProfessionProxy.NoviceBranches[branch]
        or nil ~= ProfessionProxy.specialJobBranches[branch] then
        return Table_Branch[branch].base_id
    end
    for k, v in pairs(Table_Class) do
        if v.TypeBranch == branch and v.id % 10 == 2 then
            return v.id
        end
    end
end

function ProfessionProxy.GetAllBranchProfessionId()
    local professionArray = {}
    local forbidBranch = ProfessionProxy.GetBannedBranches()
    for k, _ in pairs(Table_Branch) do
        if k < 1000
            and nil == forbidBranch[k]
            and ProfessionProxy.GetBoughtProfessionIdThroughBranch(k) then
            TableUtility.InsertSort(professionArray,
                ProfessionProxy.GetBoughtProfessionIdThroughBranch(k),
                function(a, b)
                    return a < b
                end)
        end
    end
    return professionArray
end

function ProfessionProxy.GetTypeBranchFromProf(profId)
    if not profId then
        profId = MyselfProxy.Instance:GetMyProfession()
    end
    local NoviceC2S = ProfessionProxy.NoviceC2S[profId]
    if NoviceC2S then
        return NoviceC2S
    end
    return Table_Class[profId] and Table_Class[profId].TypeBranch
end

function ProfessionProxy.GetTypeBranchBaseIdFromProf(profId)
    local tb = ProfessionProxy.GetTypeBranchFromProf(profId)
    return tb and Table_Branch[tb] and Table_Branch[tb].base_id
end

function ProfessionProxy.TypeBranchS2C(typeBranch)
    if nil == ProfessionProxy.NoviceBranches[typeBranch] then
        return typeBranch
    else
        return 0
    end
end

function ProfessionProxy.ProfInSale(profId)
    local TypeBranch = ProfessionProxy.GetTypeBranchFromProf(profId)
    local Table_Branch2 = Table_Branch[TypeBranch]
    if not Table_Branch2 then
        return Table_Branch2
    end
    return Table_Branch[TypeBranch].no_sale ~= 1
end

function ProfessionProxy.ProfEquipShield(profId)
    return ProfessionProxy.GetTypeBranchFromProf(profId) == 12
        and 2 <= ProfessionProxy.GetJobDepth(profId)
end

function ProfessionProxy.IsTaekwon()
    local TypeBranch = ProfessionProxy.GetTypeBranchFromProf()
    return TypeBranch == 131
end

local cache_forbidden_Prof = {}

function ProfessionProxy.GetBannedProfessions()
    _TableClear(cache_forbidden_Prof)
    for pro, funcStateId in pairs(Game.Config_ProfessionForbidMap) do
        if FunctionNpcFunc.Me():CheckSingleFuncForbidState(funcStateId) then
            cache_forbidden_Prof[pro] = 1
        end
    end
    return cache_forbidden_Prof
end

local cache_forbidden_Branch = {}

function ProfessionProxy.GetBannedBranches()
    _TableClear(cache_forbidden_Branch)
    for branchid, funcStateId in pairs(Game.Config_BranchForbidMap) do
        if FunctionNpcFunc.Me():CheckSingleFuncForbidState(funcStateId) then
            cache_forbidden_Branch[branchid] = 1
        end
    end
    return cache_forbidden_Branch
end

function ProfessionProxy:IsFastTransGemGet()
    return self.isFastTransGemGet or false
end

function ProfessionProxy:RecvFastTransGemQueryUserCmd(data)
    self.isFastTransGemGet = data.ischoose
end

function ProfessionProxy:GetTransferProfStaticData(id)
    if self.transferProfStaticData then
        return self.transferProfStaticData[id]
    end
    self.transferProfStaticData = {}
    for _, d in pairs(Table_ClassShowUI) do
        self.transferProfStaticData[d.classid] = d
    end
    return self.transferProfStaticData[id]
end

function ProfessionProxy:GetTransferProfStaticDataByAnyProf(id)
    local tb = ProfessionProxy.GetTypeBranchFromProf(id)
    if not tb then
        return
    end
    local cId = self:GetShowUiClassIdByTypeBranch(tb)
    if cId then
        return self:GetTransferProfStaticData(cId)
    else
        return
    end
end

function ProfessionProxy:GetShowUiClassIdByTypeBranch(typeBranch)
    if self.transferProfTypeBranchClassIdMap then
        return self.transferProfTypeBranchClassIdMap[typeBranch]
    end
    self.transferProfTypeBranchClassIdMap = {}
    do
        local tb = nil
        for _, d in pairs(Table_ClassShowUI) do
            tb = ProfessionProxy.GetTypeBranchFromProf(d.classid)
            if tb then
                self.transferProfTypeBranchClassIdMap[tb] = d.classid
            end
        end
    end
    return self.transferProfTypeBranchClassIdMap[typeBranch]
end

local transferProfIconFields = { "Firsticon", "Thirdicon" }

function ProfessionProxy:GetTransferProfListByIconName(name)
    if self.transferProfIconNameProfMap then
        return self.transferProfIconNameProfMap[name]
    end
    self.transferProfIconNameProfMap = {}
    do
        local list, d, field = nil
        for i = 1, #Table_ClassShowUI do
            d = Table_ClassShowUI[i]
            for j = 1, #transferProfIconFields do
                field = transferProfIconFields[j]
                if not StringUtil.IsEmpty(d[field]) then
                    local transferProfIconNameProfMap = self.transferProfIconNameProfMap[ d[field] ]
                    list = transferProfIconNameProfMap or {}
                    TableUtility.ArrayPushBack(list, d.classid)
                    self.transferProfIconNameProfMap[ d[field] ] = list
                end
            end
        end
        for _, lst in pairs(self.transferProfIconNameProfMap) do
            table.sort(lst)
        end
    end
    return self.transferProfIconNameProfMap[name]
end

function ProfessionProxy:GetDefaultTeamRoleByPro(proid)
    local profession = Table_Class[proid]
    return profession and profession.TeamFunction and profession.TeamFunction.default
end

function ProfessionProxy:GetTeamRolesByPro(proid)
    local profession = Table_Class[proid]
    return profession and profession.TeamFunction and profession.TeamFunction.selects
end

function ProfessionProxy:GetSkillPointSolution(proid)
    local profession = Table_Class[proid]
    return profession and profession.SkillPointSolution
end

function ProfessionProxy.IsThanatos(profId)
    if not profId then
        profId = MyselfProxy:GetMyProfession()
    end
    return profId == ProfessionProxy.Thanatos
end

function ProfessionProxy:InitFirstTransferClass()
    if self.firstTransferInited then
        return
    end
    self.firstTransferInited = true
    self.subClassMap = {}
    self.groupClassList = {}
    local _MyRace = MyselfProxy.Instance:GetMyRace()
    local list = nil
    local _Gender = self:GetCurSex()
    for k, v in pairs(Table_TransferClass) do
        local gender = Table_Class[v.id].gender
        local matchGender = nil == gender or gender == _Gender
        if v.GroupClassID ~= v.id and matchGender then
            local subClassMap = self.subClassMap[v.GroupClassID]
            list = subClassMap or {}
            list[#list + 1] = v.id
            self.subClassMap[v.GroupClassID] = list
        end
        if Table_Class[v.id] then
            if Table_Class[v.id].Race == _MyRace then
                self.groupClassList[#self.groupClassList + 1] = v.GroupClassID
            end
        else
            redlog("TransferClass配置错误classid： ", v.id)
        end
    end
    for _, list2 in pairs(self.subClassMap) do
        table.sort(list2)
    end
    TableUtility.ArrayUnique(self.groupClassList)
    table.sort(self.groupClassList)
    local staticData = Table_TransferClass[self.bornProfession]
    if staticData then
        self.firstSelectionViewIndex = _ArrayFindIndex(self.groupClassList, staticData.GroupClassID)
        if self.firstSelectionViewIndex == 0 then
            self.firstSelectionViewIndex = 1
        end
    else
        self.firstSelectionViewIndex = 1
    end
end

function ProfessionProxy:GetGroupClassList()
    return self.groupClassList
end

function ProfessionProxy:GetFirstSelectionViewIndex()
    return self.firstSelectionViewIndex
end

function ProfessionProxy:GetSubClassList(groupid)
    return self.subClassMap[groupid]
end

function ProfessionProxy:HandleChooseNewProfessionMess(server_born_profession)
    self.bornProfession = server_born_profession
    helplog("bornProfession result ", self.bornProfession)
end

function ProfessionProxy:SaveChooseClassID(id)
    self.chooseTryClassid = id
end

function ProfessionProxy:TryUseNewClassID()
    if self.chooseTryClassid then
        ServiceMessCCmdProxy.Instance:CallChooseNewProfessionMessCCmd(nil, self.chooseTryClassid)
        self.chooseTryClassid = nil
        return
    else
        return
    end
end

function ProfessionProxy:GetClassState(id)
    local curOcc = Game.Myself.data:GetCurOcc()
    local curProfessionId = curOcc.profession
    local typeBranch = ProfessionProxy.GetTypeBranchFromProf(id)
    local curTypeBranch = ProfessionProxy.Instance:GetCurTypeBranch()
    if id == curProfessionId then
        return ProfessionProxy.ClassState.State3
    end
    if self:IsThisIdYiJiuZhi(id) and self:CheckJobSwitchValid(id) then
        return ProfessionProxy.ClassState.State1
    end
    if self:IsThisIdYiJiuZhi(id) and self:CheckJobSwitchValid(id) == false then
        return ProfessionProxy.ClassState.State2
    end
    if not self.IsHero(id) and self:GetThisIdPreviousId(id) == curProfessionId then
        if typeBranch == curTypeBranch
            or self:isOriginProfession(id) and self.GetBrotherBranch(typeBranch) == curTypeBranch
            or nil ~= ProfessionProxy.NoviceBranches[curTypeBranch] then
            if self:NeedShowJinJie(id) then
                return ProfessionProxy.ClassState.State4
            else
                return ProfessionProxy.ClassState.State5
            end
        end
    end
    if not self:IsThisIdYiGouMai(id) or self:IsThisIdYiJiuZhi(id) ~= false then
        if self:IsThisIdYiGouMai(id) ~= false or not self:IsThisIdKeGouMai(id) then
            return ProfessionProxy.ClassState.State8
        end
        if self:IsMPOpen() or ProfessionProxy.IsHero(id) then
            return ProfessionProxy.ClassState.State6
        else
            return ProfessionProxy.ClassState.State8
        end
    elseif 2 < self.GetJobDepth(id) then
        return ProfessionProxy.ClassState.State8
    else
        return ProfessionProxy.ClassState.State7
    end
end

function ProfessionProxy:CheckJobSwitchValid(id)
    for k, v in pairs(self.ProfessionQueryUserTable) do
        if v.profession == id then
            return true
        end
    end
    return false
end

function ProfessionProxy:NeedShowJinJie(id)
    local S_ProfessionDatas = self:GetProfessionQueryUserTable()
    local previousId = self:GetThisIdPreviousId(id)
    local userData = Game.Myself.data.userdata
    local nowRoleLevel = userData:Get(UDEnum.ROLELEVEL)
    if not userData:Get(UDEnum.PROFESSION) then
        local curProf = 0
    end
    if previousId ~= MyselfProxy.Instance:GetMyProfession() then
        return false
    end
    local tiaojianlevel = self:GetThisIdJiuZhiTiaoJianLevel(id)
    local previouslevel = self:GetThisJobLevelForClient(previousId, MyselfProxy.Instance:JobLevel())
    local baseLvLimit = self:GetThisIdJiuZhiBaseLevel(id) or 0
    if tiaojianlevel == nil then
        helplog("if tiaojianlevel == nil then 请策划检查配置表")
        return false
    end
    if previouslevel == nil then
        helplog("if previouslevel == nil then")
        return false
    end
    if not (tiaojianlevel <= previouslevel) or not (baseLvLimit <= nowRoleLevel) then
        return false
    end
    return id % 10 ~= 1 or not (nowRoleLevel < 40)
end

function ProfessionProxy:NeedShowNoviceJinjie()
    local curProf = MyselfProxy.Instance:GetMyProfession()
    if not ProfessionProxy.IsNovice(curProf) then
        return false
    end
    local jobLevel = self:GetThisJobLevelForClient(curProf, MyselfProxy.Instance:JobLevel())
    local nowRoleLevel = Game.Myself.data.userdata:Get(UDEnum.ROLELEVEL)
    xdlog(jobLevel, nowRoleLevel)
    if not (10 <= jobLevel) or not (10 <= nowRoleLevel) then
        return
    else
        return true
    end
end

autoImport("NewRechargeHeroData")

function ProfessionProxy:UpdateRechargeHeroList(heroShowUserCmd)
    if self.rechargeHeroList then
        TableUtility.ArrayClear(self.rechargeHeroList)
    else
        self.rechargeHeroList = {}
    end
    local infos = heroShowUserCmd.infos
    for i = 1, #infos do
        local heroProfessionInfo = infos[i]
        local branchid = heroProfessionInfo.branch
        if _GameConfigHeroShop[branchid] then
            local d = NewRechargeHeroData.new(branchid)
            if d.sort then
                d:UpdateServerInfo(heroProfessionInfo)
                table.insert(self.rechargeHeroList, d)
            end
        else
            LogUtility.Error(string.format("GameConfig中未找到英雄职业Branch的配置:%s", branchid))
        end
    end
    table.sort(self.rechargeHeroList,
        function(a, b)
            if a.sort == b.sort then
                return a.classid > b.classid
            else
                return a.sort > b.sort
            end
        end)
end

function ProfessionProxy:GetRechargeHeroList()
    if self.outRechargeHeroList then
        TableUtility.TableClear(self.outRechargeHeroList)
    else
        self.outRechargeHeroList = {}
    end
    local d = nil
    if not self.rechargeHeroList then
        return self.outRechargeHeroList
    end
    for i = 1, #self.rechargeHeroList do
        d = self.rechargeHeroList[i]
        if d:GetLeftTime() then
            table.insert(self.outRechargeHeroList, d)
        end
    end
    return self.outRechargeHeroList
end

function ProfessionProxy:IsRechargeHeroDateNew(branchid)
    local d = nil
    if not self.rechargeHeroList then
        return
    end
    for i = 1, #self.rechargeHeroList do
        d = self.rechargeHeroList[i]
        if d.branchId == branchid then
            return d:IsDateNew()
        end
    end
end

function ProfessionProxy:IsSeeRechargeHero(branchid)
    local key = "RechargeHero" .. branchid
    return FunctionPlayerPrefs.Me():GetBool(key) == true
end

function ProfessionProxy:SeenRechargeHero(branchid)
    local key = "RechargeHero" .. branchid
    FunctionPlayerPrefs.Me():SetBool(key, true)
end

function ProfessionProxy.GetBrotherBranch(branchid)
    local branchConfig = Table_Branch[branchid]
    if not branchConfig then
        return
    end
    local raw_brotherList = string.split(branchConfig.brother_list, ",")
    local result = {}
    for i = 1, #raw_brotherList do
        local brotherBranch = tonumber(raw_brotherList[i])
        local branchInfo = Table_Branch[brotherBranch]
        local gender = branchInfo and branchInfo.gender
        if not gender or gender == MyselfProxy.Instance:GetMySex() then
            table.insert(result, brotherBranch)
        end
    end
    local item
    if #result == 1 then
        item = result[1]
    else
        item = false
    end
    return item
end

function ProfessionProxy.GetProfList(branchid)
    local branchConfig = Table_Branch[branchid]
    if not branchConfig then
        return
    end
    local result = {}
    local proList = string.split(branchConfig.profession_list, ",")
    if not proList then
        return result
    end
    for i = 1, #proList do
        table.insert(result, tonumber(proList[i]))
    end
    return result
end

function ProfessionProxy:CheckBranchShowValid(classid)
    local isTF = EnvChannel.IsTFBranch()
    local classConfig = Table_Class[classid]
    if not classConfig then
        return
    end
    local startTime, endTime = nil
    if isTF then
        startTime = classConfig.TFShowStartTime
        endTime = classConfig.TFShowEndTime
    else
        startTime = classConfig.ShowStartTime
        endTime = classConfig.ShowEndTime
    end
    if not startTime or not endTime then
        return true
    end
    if KFCARCameraProxy.Instance:CheckDateValid(startTime, endTime) then
        xdlog("时间合法", typeBranch)
        return true
    else
        return false
    end
end

function ProfessionProxy:RechargeHeroNewDate()
    local checkList = self:GetRechargeHeroList()
    if not checkList then
        return nil
    end
    for i = 1, #checkList do
        local heroData = checkList[i]
        if heroData:IsNew() then
            return heroData.newdate
        end
    end
    return nil
end

function ProfessionProxy:HasDoramProf()
    local S_table = ProfessionProxy.Instance:GetProfessionQueryUserTable()
    for k, v in pairs(S_table) do
        local prof = v.profession
        if ProfessionProxy.IsDoramRace(prof) then
            return true
        end
    end
end

function ProfessionProxy:RecvSwitchFashionEquipRecordItemCmd(data)
    local index = data.index
    xdlog("当前的幻化栏位", index)
    self.fashionSetIndex = index
end

function ProfessionProxy:GetCurFashionSetIndex()
    return self.fashionSetIndex
end

function ProfessionProxy:SetCurFashionSetIndex(index)
    if not index then
        self.fashionSetIndex = index
    end
end

function ProfessionProxy.ShieldPosCanEquipWeapon(profId, craeture)
    local result
    if ProfessionProxy.GetTypeBranchFromProf(profId) == 681 then
        result = craeture.data:ShieldPosCanEquipWeapon()
    else
        result = false
    end
    return result
end

function ProfessionProxy:GetClassPreviewFirstRowTable()
    if not Table_TransferClass then
        redlog("缺少表格Table_TransferClass")
        return
    end
    local _MyRace = MyselfProxy.Instance:GetMyRace()
    local groupClass = {}
    for typeBranch, info in pairs(Table_TransferClass) do
        if not groupClass[info.GroupClassID] and Table_Class[info.GroupClassID].Race == _MyRace then
            groupClass[info.GroupClassID] = 1
        end
    end
    local result = {}
    for groupid, _ in pairs(groupClass) do
        table.insert(result, groupid)
    end
    table.sort(result,
        function(l, r)
            return l < r
        end)
    return result
end

function ProfessionProxy.IsSunshine(profId)
    if not profId then
        profId = MyselfProxy:GetMyProfession()
    end
    return profId == ProfessionProxy.Sunshine
end
