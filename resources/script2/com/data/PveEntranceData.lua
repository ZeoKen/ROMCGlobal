-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/PveEntranceData.txt

local daySeconds = 86400
local _DifficultyDescType_Roman = 9
PveEntranceData = class("PveEntranceData")

function PveEntranceData:ctor(id)
    self.id = id
    self.staticData = Table_PveRaidEntrance[id]
    if nil == self.staticData then
        redlog("Table_PveRaidEntrance 未配置id： ", id)
    end
    self.raidType = self.staticData.RaidType
    self.feature = GameConfig.Pve.RaidFeatureDesc and GameConfig.Pve.RaidFeatureDesc[self.raidType]
        or ""
    self.lv = self.staticData.RecommendLv
    self.name = self.staticData.Name
    if self:HasShopConfig() then
        self.shopid, self.shoptype = self.staticData.Shop.shopid, self.staticData.Shop.type
    end
    self.staticDifficultyDescType = self.staticData.DifficultyName[1]
    self.staticDifficulty = self.staticData.DifficultyName[2]
    if nil ~= Game.difficultyRaidMap[self.raidType] then
        self.difficultyIgoreType = self.staticDifficulty % 10000
        self.difficultyType = math.floor(self.staticDifficulty / 10000)
    end
    if self:IsRugelike() then
        self.difficultyType = self:IsHardMode() and Pve_Difficulty_Type.Normal
            or Pve_Difficulty_Type.Difficult
    end
    self.unlockMsgId = self.staticData.UnlockMsgId
    self.groupid = self.staticData.GroupId
    if nil == GameConfig.Pve.RaidType[self.groupid] then
        redlog("GameConfig未配置groupid: ", self.groupid)
    end
    self.configSortID = GameConfig.Pve.RaidType[self.groupid]
        and GameConfig.Pve.RaidType[self.groupid].sortID
    self.UnlockLv = self.staticData.UnlockLv
    if nil == self.configSortID then
        redlog("策划未配置GameConfig.Pve.RaidType 对应的sortID。错误GroupId | ID : ", self.groupid,
            self.id)
        self.configSortID = 1
    end
    self.difficultyRaid = self.staticData.Difficulty
    if not self:IsCrack() then
        self.showKillBoss = self.staticData.ShowKillBoss
        self:setMatchId()
        return
    end
    if GameConfig.CrackRaidReward
        and GameConfig.CrackRaidReward.RaidInfos
        and GameConfig.CrackRaidReward.RaidInfos[self.difficultyRaid] then
        self.crackRaidRewardRecommendLv = GameConfig.CrackRaidReward.RaidInfos[self.difficultyRaid].recommendLv
    end
    if not self.crackRaidRewardRecommendLv then
        redlog("PveEntranceData | 检查配置 GameConfig.CrackRaidReward.RaidInfos Difficulty:",
            self.difficultyRaid)
    end
    self.showKillBoss = self.staticData.ShowKillBoss
    self:setMatchId()
end

function PveEntranceData:HasSweepReward()
    if nil ~= self.hasSweepReward then
        return self.hasSweepReward
    end
    self.hasSweepReward = false
    do
        local reward_config = self.staticData and self.staticData.ClientRewards
        if not reward_config then
            return self.hasSweepReward
        end
        for i = 1, #reward_config do
            if reward_config[i].type == PveDropItemData.Type.E_Pve_Sweep then
                self.hasSweepReward = true
                break
            end
        end
    end
    return self.hasSweepReward
end

function PveEntranceData:IsLeftRewardType()
    return self.staticData.ChallengeContent == 2
end

function PveEntranceData:IsHardMode()
    return self.difficultyType == Pve_Difficulty_Type.Difficult
end

function PveEntranceData:HasShopConfig()
    local staticData = self.staticData
    return not (not staticData or not staticData.Shop or nil == next(staticData.Shop))
end

function PveEntranceData:setMatchId()
    if not self.staticData then
        return
    end
    local goalId = self.staticData.Goal
    if not goalId then
        return
    end
    if not Table_TeamGoals[goalId] then
        return
    end
    local matchRaidId = Table_TeamGoals[goalId].RaidType
    if not matchRaidId then
        return
    end
    if Table_MatchRaid[matchRaidId] then
        self.matchRaidId = Table_MatchRaid[matchRaidId].RaidConfigID
        return
    else
        return
    end
end

function PveEntranceData:GetMatchRaidId()
    return self.matchRaidId
end

function PveEntranceData:GetCatalogOrder()
    if nil ~= self.catalogOrder then
        return self.catalogOrder
    end
    local catalogs = self.staticData and self.staticData.Catalog
    local order = 100
    local catalogId = catalogs and catalogs[1]
    if not catalogId then
        self.catalogOrder = order
        return self.catalogOrder
    end
    do
        local catalogConfig = GameConfig.Pve.Catalog[catalogId]
        if type(catalogConfig) ~= "table" then
            self.catalogOrder = order
            return self.catalogOrder
        end
        order = catalogConfig.order
            or catalogConfig.Order
            or catalogConfig.sortorder
            or catalogConfig.sortOrder
            or 100
        self.catalogOrder = order
    end
    return self.catalogOrder
end

function PveEntranceData:IsPveCard()
    return self.raidType == PveRaidType.PveCard
end

function PveEntranceData:IsThanatos()
    return self.raidType == PveRaidType.Thanatos
end

function PveEntranceData:IsHeadWear()
    return self.raidType == PveRaidType.Headwear
end

function PveEntranceData:IsCrack()
    return self.raidType == PveRaidType.Crack
end

function PveEntranceData:IsBoss()
    return self.raidType == PveRaidType.Boss
end

function PveEntranceData:IsInfiniteTower()
    return self.raidType == PveRaidType.InfiniteTower
end

function PveEntranceData:IsElement()
    return self.raidType == PveRaidType.Element
end

function PveEntranceData:IsStarArk()
    return self.raidType == PveRaidType.StarArk
end

function PveEntranceData:IsRugelike()
    return self.raidType == PveRaidType.Rugelike
end

function PveEntranceData:IsRoadOfHero()
    return self.raidType == PveRaidType.RoadOfHero
end

function PveEntranceData:IsMemoryRaid()
    return self.raidType == PveRaidType.MemoryRaid
end

function PveEntranceData:IsBageLab()
    return self.raidType == PveRaidType.BageLab
end

function PveEntranceData:IsIceLab()
    return self.raidType == PveRaidType.IceLab
end

function PveEntranceData:IsMorrocIllusion()
    return self.raidType == PveRaidType.MorrocIllusion
end

function PveEntranceData:IsGeffenMagic()
    return self.raidType == PveRaidType.GeffenMagic
end

function PveEntranceData:IsGeffenMagicActive()
    if not self:IsGeffenMagic() then
        return false
    end
    local passInfo = PveEntranceProxy.Instance and PveEntranceProxy.Instance:GetPassInfo(self.id)
    local ok
    if passInfo == nil then
        ok = false
    else
        ok = not passInfo:Forbidden()
    end
    return ok
end

function PveEntranceData:IsHot()
    return (self:IsLotteryRaidActive() or self:IsGeffenMagicActive()) and true or false
end

function PveEntranceData:IsNewRaid()
    local openTime = self.groupid
        and GameConfig.Pve.RaidType[self.groupid]
        and GameConfig.Pve.RaidType[self.groupid].openTime
    if not openTime then
        return false
    end
    if StringUtil.IsEmpty(openTime) then
        return false
    end
    local dateTime = ClientTimeUtil.GetOSDateTime(openTime)
    local curServerTime = ServerTime.CurServerTime() / 1000
    local delta = curServerTime - dateTime
    return not (not (0 < delta) or not (delta < GameConfig.Pve.NewRaidInterval * daySeconds))
end

function PveEntranceData:IsNew()
    return self:IsNewRaid() or self:IsHot()
end

function PveEntranceData:IsLotteryRaidActive()
    if not self:IsLotteryRaid() then
        return false
    end
    local passInfo = PveEntranceProxy.Instance and PveEntranceProxy.Instance:GetPassInfo(self.id)
    local ok
    if passInfo == nil then
        ok = false
    else
        ok = not passInfo:Forbidden()
    end
    return ok
end

function PveEntranceData:IsRaidCombined()
    local status = PveEntranceProxy.Instance:GetRaidCombinedStatus(self.id)
    return status ~= ServerMergeStatus.None
end

function PveEntranceData:GetDifficultyDesc()
    if self.staticDifficultyDescType == _DifficultyDescType_Roman then
        return StringUtil.IntToRoman(self.difficultyIgoreType)
    else
        return GameConfig.Pve.Difficulty[self.staticDifficultyDescType][self.staticDifficulty]
    end
end

function PveEntranceData:IsNormalMaterials()
    return self.raidType == PveRaidType.NormalMaterials
end

function PveEntranceData:IsAstral()
    return self.raidType == PveRaidType.Astral
end

function PveEntranceData:IsSpaceTimeIllusion()
    return self.raidType == PveRaidType.SpaceTimeIllusion
end

function PveEntranceData:IsFairyTale()
    return self.raidType == PveRaidType.FairyTale
end

function PveEntranceData:IsLotteryRaid()
    return self.raidType == PveRaidType.LotteryRaid
end
