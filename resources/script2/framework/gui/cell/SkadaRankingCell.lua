-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/SkadaRankingCell.txt

autoImport("HeadIconCell")
local baseCell = autoImport("BaseCell")
SkadaRankingCell = class("SkadaRankingCell", baseCell)

function SkadaRankingCell:Init()
    self.ranklb = self:FindComponent("rank", UILabel)
    self.noranklb = self:FindComponent("norank", UILabel)
    self.ranksp = self:FindComponent("ranksp", UIMultiSprite)
    self.gender = self:FindComponent("gender", UIMultiSprite)
    self.namelb = self:FindComponent("Name", UILabel)
    self.lvlb = self:FindComponent("Lv", UILabel)
    self.joblb = self:FindComponent("Job", UILabel)
    self.labFightTime = self:FindComponent("Time", UILabel)
    self.labFightDamage = self:FindComponent("Damage", UILabel)
    self.labDPS = self:FindComponent("DPS", UILabel)
    self.sinfolb = self:FindComponent("SkadaInfo", UILabel)
    self.btn = self:FindGO("DetailButton")
    self.btnColl = self.btn:GetComponent(BoxCollider)
    self:AddClickEvent(self.btn,
        function()
            self:PassEvent(SkadaRankingEvent.ShowDetail, self)
        end)
    self:AddClickEvent(self.gameObject,
        function()
            self:PassEvent(MouseEvent.MouseClick, self)
        end)
end

function SkadaRankingCell:SetData(data, isSelf)
    self.data = data
    self:SetDetailEnable(true)
    self.gameObject:SetActive(true)
    if not data then
        self:SetDetailEnable(false)
        if not isSelf then
            self.gameObject:SetActive(false)
            return
        end
        data = {
            name = Game.Myself.data.name,
            gender = Game.Myself.data.userdata:Get(UDEnum.SEX),
            baselevel = Game.Myself.data.userdata:Get(UDEnum.ROLELEVEL),
            profession = Game.Myself.data.userdata:Get(UDEnum.PROFESSION),
            hairID = Game.Myself.data.userdata:Get(UDEnum.HAIR),
            headID = Game.Myself.data.userdata:Get(UDEnum.HEAD),
            faceID = Game.Myself.data.userdata:Get(UDEnum.FACE),
            mouthID = Game.Myself.data.userdata:Get(UDEnum.MOUTH),
            bodyID = Game.Myself.data.userdata:Get(UDEnum.BODY),
            eyeID = Game.Myself.data.userdata:Get(UDEnum.EYE),
            haircolor = Game.Myself.data.userdata:Get(UDEnum.HAIRCOLOR)
        }
    end
    self.ranklb.text = data.rank or 0
    self.noranklb.text = ZhString.BattlePassRankView_norank
    local gameObject = self.ranklb.gameObject
    gameObject:SetActive(data.rank ~= nil)
    local gameObject2 = self.noranklb.gameObject
    gameObject2:SetActive(data.rank == nil)
    local gameObject3 = self.ranksp.gameObject
    gameObject3:SetActive(data.rank ~= nil)
    self.ranksp.CurrentState = data.rank == 1 and 0
        or data.rank == 2 and 1
        or data.rank == 3 and 2
        or 3
    self.gender.CurrentState = data.gender == ProtoCommon_pb.EGENDER_MALE and 0 or 1
    self.namelb.text = data.name
    local proData = Table_Class[data.profession] or Table_Class[1]
    self.lvlb.text = "Lv." .. (data.baselevel or 0)
    self.joblb.text = proData and ProfessionProxy.GetProfessionNameFromSocialData(data) or "-"
    if data.totalTime then
        local hour, min, sec = ClientTimeUtil.GetHourMinSec(data.totalTime)
        local sb = LuaStringBuilder.CreateAsTable()
        local haveContent = false
        if 0 < hour then
            sb:Append(hour)
            sb:Append("h")
            haveContent = true
        end
        if 0 < min then
            if haveContent then
                sb:Append(" ")
            end
            sb:Append(min)
            sb:Append("min")
            haveContent = true
        end
        if 0 < sec or not haveContent then
            if haveContent then
                sb:Append(" ")
            end
            sb:Append(sec)
            sb:Append("s")
        end
        self.labFightTime.text = sb:ToString()
        sb:Destroy()
    else
        self.labFightTime.text = "-"
    end
    if data.totalDamage then
        if data.totalDamage < 10000 then
            self.labFightDamage.text = string.format("%.1f", data.totalDamage)
        else
            local millionNum = math.modf(data.totalDamage / 1000000)
            local thousandStr = string.format("%.1f", math.fmod(data.totalDamage, 1000000) / 1000)
                .. "K"
            self.labFightDamage.text = 0 < millionNum and millionNum .. "M" .. thousandStr
                or thousandStr
        end
    else
        self.labFightDamage.text = "-"
    end
    if data.averageDamage then
        if data.averageDamage < 10000 then
            self.labDPS.text = string.format("%.1f", data.averageDamage)
        else
            local millionNum = math.modf(data.averageDamage / 1000000)
            local thousandStr = string.format("%.1f", math.fmod(data.averageDamage, 1000000) / 1000)
                .. "K"
            self.labDPS.text = 0 < millionNum and millionNum .. "M" .. thousandStr or thousandStr
        end
    else
        self.labDPS.text = "-"
    end
    local powerConfig = GameConfig.Home and GameConfig.Home.npc_set_reduce
    local woodDamageReduce = data.woodDamageReduce
    if woodDamageReduce then
        local item = powerConfig[data.woodDamageReduce]
        powerConfig = item and powerConfig[data.woodDamageReduce].value
    else
        powerConfig = woodDamageReduce
    end
    if powerConfig then
        self.sinfolb.text = powerConfig .. "%"
    else
        self.sinfolb.text = "-"
    end
    self:TryInitHeadIcon()
    local headData = Table_HeadImage[data.portrait]
    if not data.portrait or data.portrait == 0 or not headData or not headData.Picture then
        data.hairID = data.hairID or data.hair or 1
        data.headID = data.headID or data.head or 1
        data.faceID = data.faceID or data.face or 1
        data.mouthID = data.mouthID or data.mouth or 1
        data.bodyID = data.bodyID or data.body or 1
        data.eyeID = data.eyeID or data.eye or 1
        self.headIcon:SetData(data)
    else
        self.headIcon:SetSimpleIcon(headData.Picture, headData.Frame)
        self.headIcon:SetPortraitFrame(data.portraitframe)
    end
end

function SkadaRankingCell:SetDetailEnable(istrue)
    if istrue then
        self.btnColl.enabled = true
        self:SetTextureWhite(self.btn, ColorUtil.ButtonLabelOrange)
    else
        self.btnColl.enabled = false
        self:SetTextureGrey(self.btn)
    end
end

function SkadaRankingCell:TryInitHeadIcon()
    if self.headIcon == nil then
        local headContainer = self:FindGO("HeadContainer")
        self.headIcon = HeadIconCell.new()
        self.headIcon:CreateSelf(headContainer)
        self.headIcon.gameObject:AddComponent(UIDragScrollView)
        self.headIcon:SetScale(0.6)
        self.headIcon:SetMinDepth(1)
        self:SetEvent(self.headIcon.clickObj.gameObject,
            function()
                self:PassEvent(FriendEvent.SelectHead, self)
            end)
        return
    else
        return
    end
end
