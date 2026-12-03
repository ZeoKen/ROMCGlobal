-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/SceneUI/SceneName/SceneBottomNameFactionCell.txt

local BaseCell = autoImport("BaseCell")
autoImport("UnionLogo")
SceneBottomNameFactionCell = reusableClass("SceneBottomNameFactionCell", BaseCell)
SceneBottomNameFactionCell.resId = ResourcePathHelper.UIPrefab_Cell("SceneBottomNameFactionCell")
SceneBottomNameFactionCell.npcColor = Color(1, 0.7725490196078432, 0.0784313725490196, 1)
SceneBottomNameFactionCell.playerOrMstColor = Color(0.984313725490196, 0.9450980392156862,
    0.9098039215686274, 1)
SceneBottomNameFactionCell.playerEnemyColor = Color(1, 0, 0, 1)
local _, c = ColorUtil.TryParseHexString("ff8686")
SceneBottomNameFactionCell.playerRedColor = c
local TryParseHexString, TryParseHexString2 = ColorUtil.TryParseHexString("dbd771")
c = TryParseHexString2
SceneBottomNameFactionCell.playerYellowColor = c
local TryParseHexString3, TryParseHexString4 = ColorUtil.TryParseHexString("8da5fc")
c = TryParseHexString4
SceneBottomNameFactionCell.playerBlueColor = c
local TryParseHexString5, TryParseHexString6 = ColorUtil.TryParseHexString("71d445")
c = TryParseHexString6
SceneBottomNameFactionCell.playerGreenColor = c
SceneBottomNameFactionCell.OpitimizedMode = false
local tempVector3 = LuaVector3.Zero()
local tempVector2 = LuaVector2.Zero()
SceneBottomNameFactionCell.PoolSize = 50

function SceneBottomNameFactionCell:Construct(asArray, args)
    self:DoConstruct(asArray, args)
end

function SceneBottomNameFactionCell:DoConstruct(asArray, args)
    self._alive = true
    local gameObject = args[1]
    local creature = args[2]
    self.gameObject = gameObject
    self.transform = self.gameObject.transform
    self.defaultLayoutY = self.transform.localPosition.y
    self.layoutPositionY = nil
    self.transform.localRotation = LuaGeometry.Const_Qua_identity
    LuaVector3.Better_Set(tempVector3, 1, 1, 1)
    self.transform.localScale = tempVector3
    self.canvasGroup = gameObject:GetComponent(CanvasGroup)
    self:initData(creature)
    self:initNameView()
    self:initFactionView()
    self:initCampView()
    self:initRecallPart()
    self:SetName(creature)
    self:SetFaction(creature)
    self:ChangeNameFactionForServant(creature)
end

function SceneBottomNameFactionCell:refreshData(_parent, _creature)
    SetParent(self.gameObject, _parent.transform)
    self:ClearLayoutPosition()
    self.layoutPositionY = nil
    self.transform.localRotation = LuaGeometry.Const_Qua_identity
    self.transform.localScale = LuaGeometry.Const_V3_one
    self:initData(_creature)
    self:SetName(_creature)
    self:SetFaction(_creature)
    self:ChangeNameFactionForServant(_creature)
end

function SceneBottomNameFactionCell:initData(creature)
    local ismyselfPet
    if self.creatureType == Creature_Type.Pet then
        ismyselfPet = creature:IsMyPet()
    else
        ismyselfPet = false
    end
    self.ismyselfPet = ismyselfPet
end

function SceneBottomNameFactionCell:Deconstruct(asArray)
    if not LuaGameObject.ObjectIsNull(self.gameObject) then
        local parent = self.transform.parent
        if not SceneBottomNameFactionCell.OpitimizedMode or self:ObjIsNil(parent) then
            Game.GOLuaPoolManager:AddToSceneUIPool(SceneBottomNameFactionCell.resId, self.gameObject)
        else
            SetParent(self.gameObject, parent.parent)
            Game.GOLuaPoolManager:AddToSceneUIMovePool(SceneBottomNameFactionCell.resId,
                self.gameObject)
        end
    end
    if self.customIconGuildID then
        GuildPictureManager.Instance():RemoveGuildPicRelative(self.customIconGuildID, self.masterID)
    end
    self.canvasGroup = nil
    self.masterID = nil
    self.customIconGuildID = nil
    self.factionIconAnchor = nil
    self.factionIcon = nil
    self.factionIconBg = nil
    self.factionIcon_ = nil
    self.factionName = nil
    self.factionJob = nil
    self.factionInfo = nil
    self.factionTable = nil
    self.factionAnchor = nil
    self.uiname = nil
    self.extraIconRoot = nil
    self.recallIcon = nil
    self.campIcon = nil
    self.gameObject = nil
    self.transform = nil
    self.defaultLayoutY = nil
    self.layoutPositionY = nil
    self.factionInfoRectTrans = nil
    self.isVisible = nil
    self._alive = false
end

function SceneBottomNameFactionCell:Exit()
    TableUtility.TableClear(self)
end

function SceneBottomNameFactionCell:initFactionView()
    self.factionIcon = self:FindGO("factionIcon"):GetComponent(Image)
    self.factionIconBg = self:FindGO("factionIconBg", self.factionIcon.gameObject):GetComponent(Image)
    self.factionIcon_ = self:FindGO("factionIcon_"):GetComponent(RawImage)
    self.factionName = self:FindGO("factionName"):GetComponent(Text)
    self.factionJob = self:FindGO("factionJob"):GetComponent(Text)
    self.factionInfo = self:FindGO("factionInfo")
    self.factionInfoRectTrans = self:FindComponent("factionInfo", RectTransform)
    self.guildDataBattleMvp = self:FindGO("guldDateMvp")
    if self.guildDataBattleMvp then
        self:Hide(self.guildDataBattleMvp)
    end
end

function SceneBottomNameFactionCell:initNameView()
    self.uiname = self:FindGO("playerName"):GetComponent(Text)
    LuaVector3.Better_Set(tempVector3, 0, 0, 0)
    self.uiname.transform.localPosition = tempVector3
end

function SceneBottomNameFactionCell:initCampView()
    self.extraIconRoot = self:FindGO("ExtraIcon")
    self.campIcon = self:FindComponent("campIcon", Image)
    self:Hide(self.campIcon)
end

function SceneBottomNameFactionCell:updateExtraIconRootPosition(hasFactionIcon)
    if self:ObjIsNil(self.extraIconRoot) then
        return
    end
    local extraIconRootRectTrans = self.extraIconRoot:GetComponent(RectTransform)
    if self:ObjIsNil(extraIconRootRectTrans) then
        return
    end
    local targetPos = nil
    if hasFactionIcon then
        targetPos = LuaGeometry.GetTempVector2(-56, 2)
    else
        targetPos = LuaGeometry.GetTempVector2(-25, 10)
    end
    extraIconRootRectTrans.anchoredPosition = targetPos
end

function SceneBottomNameFactionCell:initRecallPart()
    self.recallIcon = self:FindGO("returnIcon")
    self:Hide(self.recallIcon)
end

function SceneBottomNameFactionCell:SetName(creature)
    local creatureData = creature.data
    local staticData = creatureData.staticData
    local name = creatureData:GetName(true)
    local camp = creatureData:GetCamp()
    local creatureType = creature:GetCreatureType()
    local isWeaponPet = staticData and staticData.Type == "WeaponPet"
    local isNpc = creatureType == Creature_Type.Npc and camp ~= RoleDefines_Camp.ENEMY
    local isPlayerEnemy = creatureType == Creature_Type.Player and camp == RoleDefines_Camp.ENEMY
    local detailedType = creature.data.detailedType
    local isCopyNPCEnemy = detailedType == NpcData.NpcDetailedType.CopyNpc
        and camp == RoleDefines_Camp.ENEMY
    local isPetEnemy = creatureType == Creature_Type.Pet and camp == RoleDefines_Camp.ENEMY
    local color = self.uiname.color
    self:Hide(self.campIcon)
    self:Hide(self.recallIcon)
    if Game.MapManager:IsPVPMode_3Teams() then
        local creatureId = creatureType == Creature_Type.Pet and creature:GetOwner()
            or creature.data.id
        local tripleUser = PvpProxy.Instance:GetTripleUserInfo(creatureId)
        if tripleUser then
            local tripleCamp = tripleUser.camp
            if tripleCamp == ETRIPLECAMP.ETRIPLE_CAMP_RED then
                self.uiname.color = SceneBottomNameFactionCell.playerRedColor
            elseif tripleCamp == ETRIPLECAMP.ETRIPLE_CAMP_YELLOW then
                self.uiname.color = SceneBottomNameFactionCell.playerYellowColor
            elseif tripleCamp == ETRIPLECAMP.ETRIPLE_CAMP_BLUE then
                self.uiname.color = SceneBottomNameFactionCell.playerBlueColor
            elseif tripleCamp == ETRIPLECAMP.ETRIPLE_CAMP_GREEN then
                self.uiname.color = SceneBottomNameFactionCell.playerGreenColor
            end
            if creatureType ~= Creature_Type.Pet then
                local config = GameConfig.Triple.CampPosition
                local spriteName = config[tripleCamp] and config[tripleCamp].mapSymbols or ""
                local result = SpriteManager.SetUISprite("sceneui", spriteName, self.campIcon)
                if result then
                    self:Show(self.campIcon)
                end
            end
        end
    elseif isNpc or isWeaponPet then
        if color ~= SceneBottomNameFactionCell.npcColor then
            self.uiname.color = SceneBottomNameFactionCell.npcColor
        end
    elseif isPlayerEnemy or isCopyNPCEnemy or isPetEnemy then
        if color ~= SceneBottomNameFactionCell.playerEnemyColor then
            self.uiname.color = SceneBottomNameFactionCell.playerEnemyColor
        end
    elseif color ~= SceneBottomNameFactionCell.playerOrMstColor then
        self.uiname.color = SceneBottomNameFactionCell.playerOrMstColor
    end
    if isWeaponPet then
        local masterName = TeamProxy.Instance:GetCatMasterName(creatureData:GetGuid())
        if masterName then
            name = string.format(ZhString.SceneNameView_MasterName, name, masterName)
        end
    end
    if creatureData.GetAchievementtitle then
        local _GuildProxy = GuildProxy.Instance
        local isPlayerMercenary = _GuildProxy:IsPlayerMercenary(creatureData)
            and Game.MapManager:IsInGVG(true)
        if isPlayerMercenary then
            if not _GuildProxy:IsPlayerInMyGuildUnion(creatureData) then
                local mercenaryGuildName = creatureData:GetMercenaryGuildName()
                if mercenaryGuildName then
                    name = mercenaryGuildName
                end
            end
            name = ZhString.SceneBottomNameFactionCell_Mercenary .. name
        elseif not PvpObserveProxy.Instance:IsRunning()
            and not Game.MapManager:IsPvpMode_DesertWolf() then
            local titleId = creatureData:GetAchievementtitle()
            local titleData = Table_Appellation[titleId]
            if titleData then
                if titleData.OrderType == 1 then
                    name = name .. " [" .. titleData.Name .. "]"
                else
                    name = "[" .. titleData.Name .. "] " .. name
                end
            end
        end
    end
    if creatureData:IsAnonymous() then
        local pro = creatureData:GetProfesstion()
        self.uiname.text = FunctionAnonymous.Me():GetAnonymousName(pro)
    else
        self.uiname.text = name
    end
    if creatureData:IsReturnPlayer() then
        self:Show(self.recallIcon)
    end
end

function SceneBottomNameFactionCell:SetQuestPrefixName(creature, isShow)
    local name = creature.data:GetName(true)
    if isShow then
        name = string.format("{uiicon=%s}%s", "icon_39", name)
    end
    name = Game.simpleReplace(name)
    self.uiname.text = name
end

function SceneBottomNameFactionCell:SetFaction(creature)
    local objNull = self:ObjIsNil(self.factionName)
    if objNull then
        return
    end
    local creatureType = creature:GetCreatureType()
    local creatureData = creature.data
    local isPlayer = creatureType == Creature_Type.Player
    local inOb = PvpObserveProxy.Instance:IsRunning()
    local isInDesertWolf = Game.MapManager:IsPvpMode_DesertWolf()
    local isInTripleTeams = Game.MapManager:IsPVPMode_3Teams()
    local detailedType = creatureData.detailedType
    local isTripleTeamRobot = detailedType == NpcData.NpcDetailedType.TriplePvpRobot
    if not inOb or not isPlayer then
        local isAnonymous, notHuSongPet, ismyselfPet, npcOrMonstData, guildjob, guildname, guildicon, customicon, picType, guildData, factionJobActive, showFc, lplayerFc, guildEmblem, result, texture, result2
        if not isInDesertWolf or not isPlayer and creatureData.id ~= Game.Myself.data.id then
            if not isPlayer and not isTripleTeamRobot and creatureData.id ~= Game.Myself.data.id
                or not isInTripleTeams then
                self.factionIcon.transform.localPosition = LuaGeometry.Const_V3_zero
                isAnonymous = creatureData:IsAnonymous()
                if isAnonymous then
                    self.factionInfo:SetActive(false)
                else
                    self.factionInfo:SetActive(true)
                end
                self:Hide(self.factionIconBg)
                notHuSongPet = false
                if creatureType == Creature_Type.Pet then
                    ismyselfPet = creature:IsMyPet()
                else
                    ismyselfPet = false
                end
                if ismyselfPet and self.detailedType ~= NpcData.NpcDetailedType.Escort then
                    notHuSongPet = true
                end
                npcOrMonstData = creatureData.staticData
                guildjob = ""
                guildname = ""
                guildicon, customicon, picType = nil
                guildData = Game.MapManager:IsInGVG(true) and creatureData:GetMercenaryGuildData()
                    or creatureData:GetGuildData()
                if guildData then
                    guildjob = guildData.jobName
                    guildicon = guildData.icon
                    guildname = guildData.name
                    if guildData.customIconIndex and guildData.customIconIndex ~= 0 then
                        customicon = guildData.customIconIndex
                        picType = guildData.picType
                    end
                end
                factionJobActive = true
                if not npcOrMonstData or StringUtil.IsEmpty(npcOrMonstData.Guild) then
                    if not guildname or guildname == "" then
                        self:Hide(self.factionName)
                        self.factionName.text = " "
                    else
                        self.factionName.text = guildname
                        self:Show(self.factionName)
                    end
                else
                    self.factionName.text = npcOrMonstData.Guild
                    self:Show(self.factionName)
                end
                if not npcOrMonstData or StringUtil.IsEmpty(npcOrMonstData.Position) then
                    if not guildjob or guildjob == "" then
                        self.factionJob.text = ""
                        self:Hide(self.factionJob)
                    else
                        self.factionJob.text = "<color=#FFC514FF>[" .. guildjob .. "]</color>"
                        self:Show(self.factionJob)
                    end
                else
                    self.factionJob.text = npcOrMonstData.Position
                    self:Show(self.factionJob)
                end
                showFc = npcOrMonstData
                    and npcOrMonstData.GuildEmblem
                    and npcOrMonstData.GuildEmblem ~= ""
                lplayerFc = guildicon ~= nil
                if ismyselfPet and not notHuSongPet then
                    self.factionName.text = ZhString.PlayerBottomViewCell_Husong
                    self.factionJob.text = ""
                end
                self:Hide(self.factionIcon)
                self:Hide(self.factionIcon_)
                if self.customIconGuildID then
                    GuildPictureManager.Instance():RemoveGuildPicRelative(self.customIconGuildID,
                        self.masterID)
                    self.customIconGuildID = nil
                end
                self.masterID = creatureData.id
                if not isAnonymous then
                    if showFc or lplayerFc or customicon then
                        guildEmblem = npcOrMonstData and npcOrMonstData.GuildEmblem or nil
                        if lplayerFc then
                            self:Hide(self.factionIcon_)
                            result2 = SpriteManager.SetUISprite("sceneui", guildicon,
                                self.factionIcon)
                            if result2 then
                                self:Show(self.factionIcon)
                            else
                                self.factionIcon.sprite = nil
                                self:Hide(self.factionIcon)
                            end
                        elseif customicon == nil then
                            if guildEmblem then
                                self:Hide(self.factionIcon_)
                                result = SpriteManager.SetUISprite("sceneui", guildEmblem,
                                    self.factionIcon)
                                if result then
                                    self:Show(self.factionIcon)
                                else
                                    self.factionIcon.sprite = nil
                                    self:Hide(self.factionIcon)
                                end
                            end
                        else
                            self.factionIcon.sprite = nil
                            self:Hide(self.factionIcon)
                            if GuildPictureManager.Instance():CanSetGuildIcon(guildData.id,
                                self.masterID) then
                                texture = GuildPictureManager.Instance():GetThumbnailTexture(guildData.id,
                                    UnionLogo.CallerIndex.RoleFootDetail, customicon,
                                    guildData.customIconUpTime, true)
                                if texture then
                                    self:Show(self.factionIcon_)
                                    self.factionIcon_.texture = texture
                                    self.customIconGuildID = guildData.id
                                    if self.customIconGuildID then
                                        GuildPictureManager.Instance():AddGuildPicRelative(self.customIconGuildID,
                                            self.masterID)
                                    end
                                else
                                    self:Hide(self.factionIcon_)
                                    GuildPictureManager.Instance():AddMyThumbnailInfos({
                                        {
                                            callIndex = UnionLogo.CallerIndex.RoleFootDetail,
                                            guild = guildData.id,
                                            index = customicon,
                                            time = guildData.customIconUpTime,
                                            picType = picType
                                        }
                                    })
                                end
                            end
                        end
                        self:updateExtraIconRootPosition(true)
                        return
                    end
                end
                self:Hide(self.factionIcon)
                self:Hide(self.factionIcon_)
                self:updateExtraIconRootPosition(false)
                return
            end
        end
    end
    self:Hide(self.factionJob)
    self:Hide(self.factionIcon_)
    self.factionInfo:SetActive(false)
    local classID = creatureData:GetClassID()
    if isTripleTeamRobot then
        local npcId = creatureData.staticData.id
        classID = Game.TriplePvpRobotProfessionMap[npcId]
    end
    local classData = classID and Table_Class[classID]
    if not classData then
        return
    end
    local careerIcon = classData.icon
    if careerIcon then
        careerIcon = string.gsub(careerIcon, "icon", "career")
    end
    local careerIconSetSuccess = SpriteManager.SetUISprite("sceneui", careerIcon, self.factionIcon)
    if careerIconSetSuccess then
        local tempVector3 = LuaGeometry.GetTempVector3(0, 10, 0)
        self.factionIcon.transform.localPosition = tempVector3
        self:Show(self.factionIcon)
    else
        self.factionIcon.sprite = nil
        self:Hide(self.factionIcon)
    end
    local careerIconBgSetSuccess = SpriteManager.SetUISprite("sceneui", "com_bg_career_s",
        self.factionIconBg)
    if careerIconBgSetSuccess then
        local colorKey = "CareerIconBg" .. classData.Type
        self:Show(self.factionIconBg)
        self.factionIconBg.color = ProfessionProxy.Instance:SafeGetColorFromColorUtil(colorKey)
    end
end

function SceneBottomNameFactionCell:initSprite()
    if not self:ObjIsNil(self.factionIcon) then
        self.factionIcon.sprite = nil
    end
    if not self:ObjIsNil(self.factionIcon_) then
        self.factionIcon_.texture = nil
    end
end

function SceneBottomNameFactionCell:HideCustomFaction(directRemove)
    if not self.customIconGuildID then
        return false
    end
    self:Hide(self.factionIcon_.gameObject)
    if not directRemove then
        GuildPictureManager.Instance():RemoveGuildPicRelative(self.customIconGuildID, self.masterID)
    end
    self.customIconGuildID = nil
    return true
end

function SceneBottomNameFactionCell:ChangeNameFactionForServant(creature)
    local servantID = MyselfProxy.Instance:GetMyServantID() or 0
    if not (0 < servantID) or not creature or not creature.data or not creature.data.staticData then
        return
    end
    do
        local creatureType = creature:GetCreatureType()
        local staticType = creature.data.staticData.Type
        if creatureType ~= Creature_Type.Pet
            or staticType ~= "NPC"
            or creature.data.staticData.id ~= servantID then
            return
        end
        local factionJobText = self.factionJob.text
        self.factionJob.text = self.uiname.text
        if not Game.MapManager:IsPVPMode_3Teams() then
            self.uiname.color = SceneBottomNameFactionCell.npcColor
        end
        self.uiname.text = factionJobText
        tempVector3:Set(LuaGameObject.GetLocalPosition(self.factionInfo.transform))
        LuaVector3.Better_Set(tempVector3,
            LuaGameObject.GetLocalPosition(self.factionInfo.transform))
        tempVector3[1] = -(self.factionJob.preferredWidth + 2) / 2
        tempVector3[3] = 0
        self.factionInfo.transform.localPosition = tempVector3
        self:RefreshFactionLayout()
    end
end

function SceneBottomNameFactionCell:setNameFactionVisible(visible)
    local objNull = self:ObjIsNil(self.uiname)
    if objNull then
        return
    end
    self:SetActive(visible)
end

function SceneBottomNameFactionCell:SetActive(visible)
    if not self.canvasGroup then
        return
    end
    if self.isVisible == visible then
        return
    end
    self.isVisible = visible
    LeanTween.alphaCanvasGroup(self.canvasGroup, visible and 0 or 1, visible and 1 or 0, 0.2)
end

function SceneBottomNameFactionCell:updateNameVisible()
    local objNull = self:ObjIsNil(self.uiname)
    if objNull then
        return
    else
        return
    end
end

function SceneBottomNameFactionCell:RefreshFactionLayout()
    LayoutRebuilder.ForceRebuildLayoutImmediate(self.factionInfoRectTrans)
end

function SceneBottomNameFactionCell:Alive()
    return self._alive
end

function SceneBottomNameFactionCell:Reposition(rePos, delta)
    if self.layoutPositionY then
        self.transform.localPosition = LuaGeometry.GetTempVector3(0, self.layoutPositionY, 0)
        return
    end
    self:ClearLayoutPosition()
end

function SceneBottomNameFactionCell:GetLayoutHeight()
    return 13
end

function SceneBottomNameFactionCell:IsLayoutVisible()
    return self.isVisible ~= false
end

function SceneBottomNameFactionCell:GetCurrentLayoutY()
    if self.layoutPositionY then
        return self.layoutPositionY
    end
    if self.defaultLayoutY then
        return self.defaultLayoutY
    end
    if self.transform then
        return self.transform.localPosition.y
    else
        return -10
    end
end

function SceneBottomNameFactionCell:SetLayoutPosition(y)
    if self.transform then
        self.layoutPositionY = y
        self.transform.localPosition = LuaGeometry.GetTempVector3(0, y, 0)
        return
    else
        return
    end
end

function SceneBottomNameFactionCell:ClearLayoutPosition()
    self.layoutPositionY = nil
    if self.defaultLayoutY and self.transform then
        self.transform.localPosition = LuaGeometry.GetTempVector3(0, self.defaultLayoutY, 0)
    end
end

function SceneBottomNameFactionCell:ResetRidePos(rePos)
    if rePos then
        self.transform.localPosition = LuaGeometry.GetTempVector3(-80, 81, 0)
    else
        self.layoutPositionY = nil
        self:ClearLayoutPosition()
    end
end
