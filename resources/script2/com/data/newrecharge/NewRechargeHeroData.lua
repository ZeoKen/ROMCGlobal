-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/NewRecharge/NewRechargeHeroData.txt

NewRechargeHeroData = class("NewRechargeHeroData")
local _Table_Class = Table_Class
local _Table_Item = nil
local _GameConfigHeroShop = GameConfig.HeroShop
if _GameConfigHeroShop then
    _GameConfigHeroShop = GameConfig.HeroShop.Items
end
local hero_ticket_id = GameConfig.Profession.hero_ticket_id
local hero_ticket_price = GameConfig.Profession.hero_ticket_price

function NewRechargeHeroData:ctor(branchId)
    self.branchId = branchId
    if _Table_Item == nil then
        _Table_Item = Table_Item
    end
    self:UpdateSData()
end

function NewRechargeHeroData:UpdateSData()
    local gameConfig = _GameConfigHeroShop[self.branchId]
    self.classid = gameConfig.profession
    local classData = _Table_Class[self.classid]
    if not classData then
        return
    end
    self.classname = classData.NameZh
    self.classicon = classData.icon
    self.classdesc = classData.Desc
    self.teamfunction = classData.TeamFunction and classData.TeamFunction.default or nil
    self.newdate = EnvChannel.IsTFBranch() and gameConfig.tfnewdate or gameConfig.newdate
    self.getdate = EnvChannel.IsTFBranch() and gameConfig.tfgetdate or gameConfig.getdate
    self.bgm = gameConfig.bgm
    self.addway = gameConfig.addway
    self.helpid = gameConfig.helpid
    self.costid = hero_ticket_id
    self.costicon = _Table_Item[hero_ticket_id].Icon
    self.costprice = hero_ticket_price
    self.heropic = gameConfig.heropic
    self.video = gameConfig.video
    self.reward = gameConfig.reward
    self.price = "x1"
    self.preview = gameConfig.preview == 1
    self.sort = gameConfig.sort or 0
end

function NewRechargeHeroData:UpdateServerInfo(heroProfessionInfo)
    self.canbuy = heroProfessionInfo.canbuy == true
    self.isbuy = heroProfessionInfo.isbuy == true
end

function NewRechargeHeroData:IsNew()
    if not self.newdate then
        return false
    end
    local t = ServerTime.CurServerTime() / 1000
    local t1 = StringUtil.FormatTime2TimeStamp2(self.newdate[1])
    local t2 = StringUtil.FormatTime2TimeStamp2(self.newdate[2])
    if not (t1 <= t) or not (t <= t2) then
        return false
    else
        return not ProfessionProxy.Instance:IsSeeRechargeHero(self.branchId)
    end
end

function NewRechargeHeroData:IsDateNew()
    if not self.newdate then
        return false
    end
    local t = ServerTime.CurServerTime() / 1000
    local t1 = StringUtil.FormatTime2TimeStamp2(self.newdate[1])
    local t2 = StringUtil.FormatTime2TimeStamp2(self.newdate[2])
    return not (not (t1 <= t) or not (t <= t2))
end

function NewRechargeHeroData:GetLeftTime()
    if not self.getdate then
        return -1
    end
    local t = ServerTime.CurServerTime() / 1000
    local t1 = StringUtil.FormatTime2TimeStamp2(self.getdate[1])
    if t < t1 then
        return
    end
    local t2 = StringUtil.FormatTime2TimeStamp2(self.getdate[2])
    local leftTime = t2 - t
    if leftTime < 0 then
        return
    else
        return leftTime, ClientTimeUtil.FormatTimeBySec(leftTime)
    end
end
