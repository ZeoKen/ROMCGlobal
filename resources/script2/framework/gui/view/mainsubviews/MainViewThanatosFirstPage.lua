-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/MainSubviews/MainViewThanatosFirstPage.txt

MainViewThanatosFirstPage = class("MainViewThanatosFirstPage", SubMediatorView)
autoImport("RaidBuffCell")
autoImport("MemberSelectCell")
autoImport("CrystalShieldCell")
autoImport("MissionCommandMove")
autoImport("FloatNormalTip")
local crystalNum = 4
local originHeight = 219
local shortHeight = 100
local countHeight = 34
local originColor = LuaColor.New(1, 1, 1, 1)
local greyColor = LuaColor.New(0.00392156862745098, 0.00784313725490196, 0.011764705882352941)

function MainViewThanatosFirstPage:Show(tarObj)
    self:TryInit()
    MainViewThanatosFirstPage.super.Show(self, tarObj)
    self.isIn = true
    FunctionBuff.Me():AddInterest(self.ConfigThanatos.ValkyrieBuffID)
    FunctionBuff.Me():AddInterest(self.ConfigThanatos.ValkyrieStageBuffID)
    if self.buffmap then
        TableUtility.TableClear(self.buffmap)
    else
        self.buffmap = {}
    end
    for i = 1, #self.attentionBuffs do
        FunctionBuff.Me():AddInterest(self.attentionBuffs[i])
    end
    if self.buffListDatas then
        TableUtility.ArrayClear(self.buffListDatas)
    else
        self.buffListDatas = {}
    end
    if self.hidecrystal then
        self.bg.height = shortHeight
    else
        if self.crystalShieldMap then
            TableUtility.TableClear(self.crystalShieldMap)
        else
            self.crystalShieldMap = {}
        end
        self:InitCrystal()
        self.bg.height = originHeight
    end
    if self.hideCountCrystal then
        self.count:SetActive(false)
    else
        self.bg.height = self.bg.height + countHeight
        if self.countMap then
            TableUtility.TableClear(self.countMap)
        else
            self.countMap = {}
        end
        self.count:SetActive(true)
        self:InitCrystalCount()
    end
    self.myguid = Game.Myself.data.id
    self:ResetBuffData()
    self:ReParent()
    ServiceFuBenCmdProxy.Instance:CallQueryTeamGroupRaidUserInfo()
end

function MainViewThanatosFirstPage:Hide(target)
    MainViewThanatosFirstPage.super.Hide(self, target)
    self.isIn = false
    self.valkyrieGuid = nil
    self.hidecrystal = false
    self.inited = false
    self.hideCountCrystal = false
    if self.crystalListCtr then
        self.crystalListCtr:RemoveAll()
    end
    self.raidinfo.transform.parent = self.gameObject.transform
    FunctionBuff.Me():RemoveInterest(self.ConfigThanatos.ValkyrieBuffID)
    FunctionBuff.Me():RemoveInterest(self.ConfigThanatos.ValkyrieStageBuffID)
    for i = 1, #self.attentionBuffs do
        FunctionBuff.Me():RemoveInterest(self.attentionBuffs[i])
    end
    if self.crystalListCtr then
        self.crystalListCtr:RemoveAll()
    end
end

function MainViewThanatosFirstPage:Init()
    self:AddViewEvts()
end

function MainViewThanatosFirstPage:TryInit()
    if not self.loaded then
        local container = self:FindGO("MainViewThanatosPage")
        self:ReLoadPerferb("view/MainViewThanatosFirstPage")
        self:ResetParent(container)
        self.loaded = true
    end
    if self.inited then
        self.toggleteam = false
        self.toggletopfunc = false
        self.toggleraid = false
    else
        self:InitConfig()
        self:FindObjs()
        self:UpdateView()
        self.inited = true
    end
end

function MainViewThanatosFirstPage:InitConfig()
    self.curmapid = SceneProxy.Instance:GetCurRaidID()
    local tgConfig = Table_TeamGroupRaid[self.curmapid]
    if not tgConfig then
        return
    end
    self.ConfigThanatos = GameConfig.Thanatos[tgConfig.Difficulty]
    self.attentionBuffs = self.ConfigThanatos.AttentionBuffID
    for k, v in pairs(self.ConfigThanatos.HideUI) do
        if v == MainViewThanatosPage.HideUI.HideCystalInfo then
            self.hidecrystal = true
        elseif v == MainViewThanatosPage.HideUI.HideCountCrystal then
            self.hideCountCrystal = true
        end
    end
end

function MainViewThanatosFirstPage:FindObjs()
    self.hpProgress = self:FindGO("HPProgress"):GetComponent(UISlider)
    self.energyProgress = self:FindGO("EnergyProgress"):GetComponent(UISlider)
    self.hpPercent = self:FindGO("hpPercent"):GetComponent(UILabel)
    self.energyPercent = self:FindGO("energyPercent"):GetComponent(UILabel)
    self.crystalHPLabel = {}
    for i = 1, crystalNum do
        local obj = self:FindGO("crystalHP" .. i)
        if obj then
            self.crystalHPLabel[i] = obj:GetComponent(UILabel)
        end
    end
    self.crystalNameLabel = {}
    for i = 1, crystalNum do
        local obj = self:FindGO("name" .. i)
        if obj then
            self.crystalNameLabel[i] = obj:GetComponent(UILabel)
        end
    end
    self.crystalList = self:FindComponent("crystalList", UIGrid)
    self.crystalListCtr = UIGridListCtrl.new(self.crystalList, CrystalShieldCell,
        "CrystalShieldCell")
    self.bufflist = self:FindGO("BuffList"):GetComponent(UIGrid)
    self.bufflistCtrl = UIGridListCtrl.new(self.bufflist, RaidBuffCell, "RaidBuffCell")
    self.bufflistBg = self:FindGO("BuffListBg"):GetComponent(UISprite)
    self.bufflistCtrl:AddEventListener(RaidBuffCellEvent.BuffEnd, self.RemoveTimeEndBuff, self)
    self.bufflistCtrl:AddEventListener(MouseEvent.MouseClick, self.ClickBuffEvent, self)
    local raidname = self:FindGO("RaidTitle"):GetComponent(UILabel)
    self.curmapid = SceneProxy.Instance:GetCurRaidID()
    local tgConfig = Table_TeamGroupRaid[self.curmapid]
    raidname.text = tgConfig.NameZh
    self.bossID = tgConfig.BossID[1]
    local ValkyrieHeadicon = self:FindGO("SimpleHeadIcon"):GetComponent(UISprite)
    local valkyrieConfig = Table_Monster[self.bossID]
    IconManager:SetFaceIcon(valkyrieConfig.Icon, ValkyrieHeadicon)
    self:AddClickEvent(self:FindGO("ValkyrieHeadCell"),
        function()
            local vcreature = NSceneNpcProxy.Instance:Find(self.valkyrieGuid)
            if not vcreature then
                return
            end
            do
                local cmdArgs = {}
                cmdArgs.targetMapID = SceneProxy.Instance:GetCurMapID()
                cmdArgs.targetPos = LuaGeometry.GetTempVector3(vcreature:GetPosition()[1] or 0,
                    vcreature:GetPosition()[2] or 0, vcreature:GetPosition()[3] or 0)
                cmdArgs.npcID = self.bossID
                local cmd = MissionCommandFactory.CreateCommand(cmdArgs, MissionCommandSkill)
                Game.Myself:Client_SetMissionCommand(cmd)
            end
        end)
    self.bg = self:FindGO("InfoBG"):GetComponent(UISprite)
    self.count = self:FindGO("Count")
    self.countObj = {}
    for i = 1, 4 do
        local c = self:FindGO("crystal" .. i):GetComponent(UISprite)
        self.countObj[i] = c
        c.color = greyColor
    end
end

function MainViewThanatosFirstPage:ReParent()
    local thanatosParent = self.gameObject.transform.parent
    self.raidinfo = self:FindGO("RaidInfo")
    local raidinfoParent = Game.GameObjectUtil:DeepFindChild(thanatosParent.gameObject, "RaidInfo")
    self.raidinfo.transform.parent = raidinfoParent.gameObject.transform
    self.raidinfo.transform.localPosition = LuaGeometry.GetTempVector3(-160, 28, 0)
end

function MainViewThanatosFirstPage:AddViewEvts()
    self:AddListenEvt(SceneUserEvent.SceneAddNpcs, self.HandleAddNpc)
    self:AddListenEvt(SceneUserEvent.SceneRemoveNpcs, self.HandleRemoveNpc)
    self:AddListenEvt(ServiceEvent.NUserNpcDataSync, self.HandleSyncNpc)
    self:AddListenEvt(ServiceEvent.NUserUserBuffNineSyncCmd, self.HandleBuff)
end

function MainViewThanatosFirstPage:ResetParent(parent)
    if parent then
        self.trans:SetParent(parent.transform, false)
        return
    else
        return
    end
end

function MainViewThanatosFirstPage:UpdateView()
    self:UpdateHP()
    self:UpdateEnergy()
end

function MainViewThanatosFirstPage:UpdateHP()
    local valkyrie = NSceneNpcProxy.Instance:Find(self.valkyrieGuid)
    if valkyrie == nil then
        self.hpProgress.value = 1
        self.hpPercent.text = "100"
    else
        local props = valkyrie.data.props
        local value = ((props:GetPropByName("Hp"))):GetValue()
            / ((props:GetPropByName("MaxHp"))):GetValue()
        self.hpProgress.value = value
        self.hpPercent.text = string.format("%d%%", value * 100)
    end
end

local tempValue = 1

function MainViewThanatosFirstPage:UpdateEnergy(bufflayer)
    if bufflayer == nil then
        local valkyrie = NSceneNpcProxy.Instance:Find(self.valkyrieGuid)
        if valkyrie ~= nil then
            bufflayer = valkyrie:GetBuffLayer(self.ConfigThanatos.ValkyrieBuffID)
        end
    end
    if not bufflayer then
        bufflayer = 0
    end
    tempValue = bufflayer / self.ConfigThanatos.ValkyrieMaxBuffLayer
    local value = tempValue < 1 and tempValue or 1
    self.energyProgress.value = value
    self.energyPercent.text = string.format("%d%%", value * 100)
end

function MainViewThanatosFirstPage:HandleAddNpc(note)
    if not self.isIn then
        return
    end
    local data = note.body
    local flag = false
    if not data then
        return
    end
    do
        local npcData = nil
        local flag2 = false
        local cflag = false
        for i = 1, #data do
            npcData = data[i].data
            local staticid = npcData.staticData.id
            if staticid == self.bossID then
                self.valkyrieGuid = npcData.id
                self:UpdateView()
            elseif self.hidecrystal then
                if not self.hideCountCrystal then
                    if staticid == self.ConfigThanatos.RedCrystalID
                        or staticid == self.ConfigThanatos.BlueCrystalID then
                        if not cflag then
                            cflag = true
                        end
                        if not self.countMap[staticid] then
                            self.countMap[staticid] = {}
                        end
                        table.insert(self.countMap[staticid], npcData.id)
                    end
                end
            else
                for i2 = 1, #self.ConfigThanatos.CrystalshieldID do
                    local cfg = self.ConfigThanatos.CrystalshieldID[i2]
                    if npcData.uniqueid == cfg[1] then
                        if not flag2 then
                            flag2 = true
                        end
                        local single = {}
                        single.guid = npcData.id
                        single.staticid = staticid
                        self.crystalShieldMap[npcData.uniqueid] = npcData.id
                    end
                end
                if staticid == self.ConfigThanatos.RedCrystalID
                    or staticid == self.ConfigThanatos.BlueCrystalID then
                    if not flag2 then
                        flag2 = true
                    end
                    local single = {}
                    single.guid = npcData.id
                    single.staticid = staticid
                    self.crystalShieldMap[npcData.uniqueid] = npcData.id
                end
            end
        end
        if flag2 then
            self:UpdateCrystal()
        end
        if not self.hideCountCrystal and cflag then
            self:UpdateCount()
        end
    end
end

function MainViewThanatosFirstPage:HandleRemoveNpc(note)
    if not self.isIn then
        return
    end
    local data = note.body
    local flag = false
    if not data then
        return
    end
    for i = 1, #data do
        if data[i] == self.valkyrieGuid then
            self.valkyrieGuid = nil
        elseif self.hidecrystal then
            if not self.hideCountCrystal and self.countMap then
                local rid = self.ConfigThanatos.RedCrystalID
                local red = self.countMap[rid] or {}
                for k, v in pairs(red) do
                    if data[i] == v then
                        red[k] = nil
                        self:UpdateCount()
                        break
                    end
                end
                local rid2 = self.ConfigThanatos.BlueCrystalID
                local blue = self.countMap[rid2] or {}
                for k, v in pairs(blue) do
                    if data[i] == v then
                        blue[k] = nil
                        self:UpdateCount()
                        break
                    end
                end
            end
        else
            for k, v in pairs(self.crystalShieldMap) do
                if data[i] == v then
                    self:UpdateCrystal()
                end
            end
        end
    end
end

function MainViewThanatosFirstPage:HandleSyncNpc(note)
    if not self.isIn then
        return
    end
    local data = note.body
    if not data then
        return
    end
    if data.guid == self.valkyrieGuid then
        if 0 < #data.attrs then
            self:UpdateHP()
        end
        return
    end
    if self.hidecrystal then
        if self.hideCountCrystal or not self.countMap then
            return
        end
        do
            local rid = self.ConfigThanatos.RedCrystalID
            local red = self.countMap[rid] or {}
            for k, v in pairs(red) do
                if data.guid == v and 0 < #data.attrs then
                    self:UpdateCount()
                    return
                end
            end
            rid = self.ConfigThanatos.BlueCrystalID
            local blue = self.countMap[rid] or {}
            for k, v in pairs(blue) do
                if data.guid == v and 0 < #data.attrs then
                    self:UpdateCount()
                    return
                end
            end
        end
        return
    end
    for k, v in pairs(self.crystalShieldMap) do
        if data.guid == v and 0 < #data.attrs then
            self:UpdateCrystal(k)
        end
    end
end

function MainViewThanatosFirstPage:HandleBuff(note)
    if not self.isIn then
        return
    end
    local data = note.body
    if not data then
        return
    end
    do
        local buffs = data.updates or {}
        local deleteBuffs = data.dels or {}
        if data.guid == self.valkyrieGuid then
            for i = 1, #buffs do
                if buffs[i].id == self.ConfigThanatos.ValkyrieBuffID then
                    self:UpdateEnergy(buffs[i].layer)
                end
            end
        elseif data.guid == Game.Myself.data.id then
            for i = 1, #buffs do
                for k, v in pairs(self.attentionBuffs) do
                    if buffs[i].id == v then
                        if not flag then
                            flag = true
                        end
                        local single = {
                            id = v,
                            staticData = Table_Buffer[v],
                            starttime = ServerTime.CurServerTime(),
                            endtime = buffs[i].time
                        }
                        if single.endtime == 0 then
                            single.endtime = nil
                        end
                        self.buffmap[v] = single
                    end
                end
                if flag then
                    self:ResetBuffData()
                end
            end
            for i = 1, #deleteBuffs do
                for k, v in pairs(self.attentionBuffs) do
                    if deleteBuffs[i] == v then
                        self.buffmap[v] = nil
                    end
                    self:ResetBuffData()
                end
            end
        else
            for i = 1, #buffs do
                local flag2 = false
                if buffs[i].id == self.ConfigThanatos.AlterBuffID then
                    FunctionPlayerHead.Me():PlayDebuffEffect(data.guid)
                end
            end
            for i = 1, #deleteBuffs do
                if deleteBuffs[i] == self.ConfigThanatos.AlterBuffID then
                    FunctionPlayerHead.Me():CloseDebuffEffect(data.guid)
                end
            end
        end
    end
end

function MainViewThanatosFirstPage:ResetBuffData()
    TableUtility.ArrayClear(self.buffListDatas)
    for _, bData in pairs(self.buffmap) do
        table.insert(self.buffListDatas, bData)
    end
    table.sort(self.buffListDatas,
        function(a, b)
            self:_SortBuffData(a, b)
        end)
    self.bufflistCtrl:ResetDatas(self.buffListDatas)
    local gameObject = self.bufflistBg.gameObject
    gameObject:SetActive(#self.buffListDatas ~= 0)
    self.bufflistBg.height = 10 + 60 * #self.buffListDatas
    self.bufflist:Reposition()
end

local STORAGE_FAKE_ID = "storage_fake_id"

function MainViewThanatosFirstPage:_SortBuffData(a, b)
    if a.isalways ~= nil or b.isalways ~= nil then
        return a.isalways == true
    end
    if a.id == STORAGE_FAKE_ID or b.id == STORAGE_FAKE_ID then
        return a.id == STORAGE_FAKE_ID
    end
    local aBuffCfg = Table_Buffer[a.id]
    local bBuffCfg = Table_Buffer[b.id]
    if aBuffCfg and bBuffCfg then
        local aIsDeBuff = aBuffCfg.BuffType.isgain == 0
        local bIsDeBuff = bBuffCfg.BuffType.isgain == 0
        if aIsDeBuff ~= bIsDeBuff then
            return aIsDeBuff
        end
        if aBuffCfg.IconType and bBuffCfg.IconType then
            if aBuffCfg.IconType == bBuffCfg.IconType then
                if aBuffCfg.IconType == 1
                    and bBuffCfg.IconType == 1
                    and a.endtime
                    and b.endtime
                    and a.endtime
                    and b.endtime then
                    return a.starttime < b.starttime
                end
            else
                return aBuffCfg.IconType > bBuffCfg.IconType
            end
        end
    end
    return a.id < b.id
end

function MainViewThanatosFirstPage:UpdateCrystal(uniqueid)
    local cells = self.crystalListCtr:GetCells()
    for i = 1, #cells do
        cells[i]:UpdateStatus()
    end
end

function MainViewThanatosFirstPage:InitCrystal()
    if self.crystalDataList then
        TableUtility.ArrayClear(self.crystalDataList)
    else
        self.crystalDataList = {}
    end
    for i = 1, #self.ConfigThanatos.CrystalshieldID do
        local cfg = self.ConfigThanatos.CrystalshieldID[i]
        local single = {}
        single.shieldid = cfg[1]
        single.crystalid = cfg[2]
        single.name = cfg[3]
        table.insert(self.crystalDataList, single)
    end
    self.crystalListCtr:ResetDatas(self.crystalDataList)
end

function MainViewThanatosFirstPage:RemoveTimeEndBuff(buffdata)
    local id = buffdata.id
    for k, v in pairs(self.attentionBuffs) do
        if id == v then
            self.buffmap[v] = nil
        end
    end
    self:ResetBuffData()
end

function MainViewThanatosFirstPage:ClickBuffEvent(cellCtl)
    local data = cellCtl.data
    if not data then
        return
    end
    local staticData = data and data.staticData
    local oriDec = staticData and staticData.BuffDesc or ""
    TipsView.Me():ShowStickTip(FloatNormalTip, oriDec, NGUIUtil.AnchorSide.DownRight, cellCtl.icon,
        { 30, 0 })
    TipsView.Me().currentTip:SetUpdateSetText(1000, MainViewInfoPage.UpdateBuffTip, data)
end

function MainViewThanatosFirstPage:AddControlPanel(...)

end

function MainViewThanatosFirstPage:InitCrystalCount()
    if not self.countObj then
        return
    end
    for i = 1, 4 do
        if self.countObj[i] then
            self.countObj[i].color = greyColor
        end
    end
end

function MainViewThanatosFirstPage:UpdateCount()
    local rid = self.ConfigThanatos.RedCrystalID
    local red = self.countMap[rid] or {}
    for i = 1, #red do
        local creature = NSceneNpcProxy.Instance:Find(red[i])
        local crystalprops = creature and creature.data and creature.data.props or nil
        local crystalhp = crystalprops and ((crystalprops:GetPropByName("Hp"))):GetValue() or 0
        if crystalhp == 0 then
            self.countObj[i].color = greyColor
        else
            self.countObj[i].color = originColor
        end
    end
    rid = self.ConfigThanatos.BlueCrystalID
    local blue = self.countMap[rid] or {}
    for i = 1, #blue do
        local creature = NSceneNpcProxy.Instance:Find(blue[i])
        local crystalprops = creature and creature.data and creature.data.props or nil
        local crystalhp = crystalprops and ((crystalprops:GetPropByName("Hp"))):GetValue() or 0
        if crystalhp == 0 then
            if self.countObj[2 + i] then
                self.countObj[2 + i].color = greyColor
            end
        elseif self.countObj[2 + i] then
            self.countObj[2 + i].color = originColor
        end
    end
end
