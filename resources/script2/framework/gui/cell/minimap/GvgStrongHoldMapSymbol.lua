-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/MiniMap/GvgStrongHoldMapSymbol.txt

GvgStrongHoldMapSymbol = class("GvgStrongHoldMapSymbol", CoreView)
local ProgressColor = {
    Blue = LuaColor.New(0.11372549019607843, 0.8431372549019608, 1, 1),
    Red = LuaColor.New(0.9803921568627451, 0.11372549019607843, 0.2784313725490196, 1),
    Gray = LuaColor.New(0.6588235294117647, 0.6588235294117647, 0.6588235294117647, 1)
}

function GvgStrongHoldMapSymbol:ctor(obj, data, clickCallback, alwaysShowProgress, usePointScore)
    GvgStrongHoldMapSymbol.super.ctor(self, obj)
    self.clickCallback = clickCallback
    self.alwaysShowProgress = alwaysShowProgress
    self.guildHeadData = GuildHeadData.new()
    self:FindObjs()
    self:SetData(data)
end

function GvgStrongHoldMapSymbol:FindObjs()
    self.collider = self.gameObject:GetComponent(BoxCollider)
    if self.collider then
        self:AddClickEvent(self.gameObject,
            function()
                self:OnSymbolClicked()
            end)
    end
    self.activeIcon = self:FindComponent("ActiveIcon", UISprite)
    IconManager:SetMapIcon("GVG_icon_map", self.activeIcon)
    self.deactiveIcon = self:FindComponent("DeactiveIcon", UISprite)
    IconManager:SetMapIcon("map_tpvppt", self.deactiveIcon)
    self.guildIcon = self:FindComponent("GuildIcon", UISprite)
    self.guildTexture = self:FindComponent("GuildTexture", UITexture)
    self.indexLab = self:FindComponent("IndexLab", UILabel)
    self:Show(self.indexLab)
    self.battleIcon = self:FindComponent("BattleIcon", UISprite)
    self.progressBar = self:FindComponent("Progress", UIProgressBar)
    self.progressFg = self:FindComponent("fg", UISprite, self.progressBar.gameObject)
    self.progressBg = self:FindComponent("bg", UISprite, self.progressBar.gameObject)
    self.pointScoreProgressBar = self:FindComponent("PointScoreProgress", UIProgressBar)
    if self.pointScoreProgressBar then
        self.pointScoreProgressFg = self:FindComponent("fg", UISprite,
            self.pointScoreProgressBar.gameObject)
        self.pointScoreProgressBg = self:FindComponent("bg", UISprite,
            self.pointScoreProgressBar.gameObject)
        self.pointScoreSp = self:FindComponent("PointScore", UISprite)
    end
    self.forbid = self:FindGO("Forbid")
end

function GvgStrongHoldMapSymbol:SetColliderEnabled(b)
    if self.clickCallback == false then
        b = false
    end
    if not self.collider then
        return
    end
    if not b then
        b = false
    end
    self.collider.enabled = b
end

function GvgStrongHoldMapSymbol:SetData(data)
    if not data then
        return
    end
    self.data = data
    local depth = data:GetMapSymbolDepth()
    if depth then
        self.activeIcon.depth = depth
        self.deactiveIcon.depth = depth
        self.progressBg.depth = depth + 1
        self.progressFg.depth = depth + 2
        if self.usePointScore then
            self.pointScoreProgressBg.depth = depth + 1
            self.pointScoreProgressFg.depth = depth + 2
        end
        self.guildIcon.depth = depth + 1
        self.guildTexture.depth = depth + 1
        self.indexLab.depth = depth + 3
        self.battleIcon.depth = depth + 2
    end
    if not data.ForceHideIcon or not data:ForceHideIcon() then
        if data:IsActive() then
            self:Show(self.activeIcon)
            self:Hide(self.deactiveIcon)
        else
            self:Hide(self.activeIcon)
            self:Show(self.deactiveIcon)
        end
    else
        self:Hide(self.activeIcon)
        self:Hide(self.deactiveIcon)
    end
    self.indexLab.text = data:GetIndex()
    if data:IsOccupied() then
        self.battleIcon.gameObject:SetActive(false)
        self:UpdateGuildIcon()
    else
        self:SetColliderEnabled(false)
        self.guildIcon.gameObject:SetActive(false)
        self.guildTexture.gameObject:SetActive(false)
        self.battleIcon.gameObject:SetActive(data:IsScrambling())
    end
    self:UpdateProgress()
    if self.forbid then
        self.forbid.gameObject:SetActive(self.data:IsTransferForbidden())
    end
end

function GvgStrongHoldMapSymbol:OnSymbolClicked()
    if self.clickCallback then
        self.clickCallback()
        return
    end
    self:DoOccupiedTransfer()
end

function GvgStrongHoldMapSymbol:DoOccupiedTransfer()
    local guildId = self.data and self.data:GetHoldGuildId()
    if self.data and self.data:IsTransferForbidden() then
        MsgManager.ShowMsgByID(GameConfig.ArtifactConsumable.PointTransferForbidNoticeMsgID)
        return true
    end
    if not guildId or not self.data:IsOccupied() or not GuildProxy.Instance:IsMyGuildUnion(guildId) then
        return false
    end
    if Game.Myself.data:HasBuffID(GameConfig.GVGConfig.go_point_cd_buff) then
        return false
    end
    if not self.data then
        return false
    end
    ServiceNUserProxy.Instance:CallUseDeathTransferCmd(nil, nil, self.data and self.data.id)
    return true
end

function GvgStrongHoldMapSymbol:UpdateGuildIcon()
    if not self.data then
        return
    end
    local guildPortrait = self.data:GetHoldGuildPortrait()
    if not guildPortrait or guildPortrait == 0 or guildPortrait == "" then
        self.guildIcon.gameObject:SetActive(false)
        self.guildTexture.gameObject:SetActive(false)
        self:SetColliderEnabled(false)
    else
        local guildHeadData = self.guildHeadData
        local guildId = self.data:GetHoldGuildId()
        guildHeadData:SetGuildId(guildId)
        guildHeadData:SetBy_InfoId(guildPortrait)
        local guildIndex = guildHeadData.index
        local isConfig = guildHeadData.type == GuildHeadData_Type.Config
        if isConfig then
            self.guildIcon.gameObject:SetActive(true)
            self.guildTexture.gameObject:SetActive(false)
            local iconName = guildHeadData.staticData and guildHeadData.staticData.Icon or ""
            IconManager:SetGuildIcon(iconName, self.guildIcon)
        else
            self.guildIcon.gameObject:SetActive(false)
            self.guildTexture.gameObject:SetActive(true)
            local pic = FunctionGuild.Me():GetCustomPicCache(guildId, guildHeadData.index)
            if pic then
                if tonumber(pic.name) == guildHeadData.time then
                    self.guildTexture.mainTexture = pic
                else
                    self:SetGuildCustomIcon(guildHeadData, self.guildTexture, guildIndex)
                end
            else
                self:SetGuildCustomIcon(guildHeadData, self.guildTexture, guildIndex)
            end
        end
        self:SetColliderEnabled(GuildProxy.Instance:IsMyGuildUnion(guildId))
    end
end

function GvgStrongHoldMapSymbol:SetGuildCustomIcon(data, texture, index)
    if not data or data.type ~= GuildHeadData_Type.Custom then
        return
    end

    local function success_callback(bytes, localTimestamp)
        local pic = Texture2D(50, 50, TextureFormat.RGB24, false)
        pic.name = data.time
        local bRet = ImageConversion.LoadImage(pic, bytes)
        if not FunctionGuild.Me():GetCustomPicCache(data.guildid, data.index) then
            FunctionGuild.Me():SetCustomPicCache(data.guildid, data.index, pic)
        end
        if index == data.index and texture then
            texture.mainTexture = pic
        end
    end

    local pic_type = data.pic_type
    if StringUtil.IsEmpty(pic_type) then
        pic_type = PhotoFileInfo.PictureFormat.JPG
    end
    UnionLogo.Ins():SetUnionID(data.guildid)
    UnionLogo.Ins():GetOriginImage(UnionLogo.CallerIndex.LogoEditor, data.index, data.time, pic_type,
        nil, success_callback, nil, nil, nil)
end

function GvgStrongHoldMapSymbol:UpdateProgress()
    if not self.data then
        return
    end
    local guildId = self.data:GetHoldGuildId()
    local color, fg = nil
    if not guildId or not GuildProxy.Instance:IsMyGuildUnion(guildId) then
        color = ProgressColor.Red
    else
        color = ProgressColor.Blue
    end
    local useSpBar = self.usePointScore and GvgProxy.Instance:IsScorePoint(self.data.id)
    fg = useSpBar and self.pointScoreProgressFg or self.progressFg
    fg.color = color
    local progress = self.data:GetProgress() or 0
    if not self.alwaysShowProgress then
        if not (0 < progress) or not (progress < 1.0) then
            self:HideBar()
            return
        end
    end
    if useSpBar then
        self.progressBar.gameObject:SetActive(false)
        if self.pointScoreProgressBar then
            self.pointScoreProgressBar.gameObject:SetActive(true)
            self.pointScoreProgressBar.value = progress
            if self.pointScoreSp then
                self.pointScoreSp.color = GvgProxy.Instance:CanShowPointScore()
                    and self.data:HasScore()
                    and ProgressColor.Blue
                    or ProgressColor.Gray
            end
        end
    else
        self.progressBar.gameObject:SetActive(true)
        self.progressBar.value = progress
        if self.pointScoreProgressBar then
            self.pointScoreProgressBar.gameObject:SetActive(false)
        end
    end
end

function GvgStrongHoldMapSymbol:HideBar()
    self.progressBar.gameObject:SetActive(false)
    if self.pointScoreProgressBar then
        self.pointScoreProgressBar.gameObject:SetActive(false)
    end
end
