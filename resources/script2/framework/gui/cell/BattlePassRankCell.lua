-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/BattlePassRankCell.txt

autoImport("SocialBaseCell")
local baseCell = autoImport("BaseCell")
BattlePassRankCell = class("BattlePassRankCell", SocialBaseCell)

function BattlePassRankCell:Init()
    self.super.Init(self)
    self:FindObjs()
end

function BattlePassRankCell:FindObjs()
    self.super.FindObjs(self)
    self.cellgo = self:FindGO("cell")
    self.chooseFlag = self:FindGO("Choosed")
    self.guildIcon = self:FindGO("GuildIcon"):GetComponent(UISprite)
    self.guildName = self:FindGO("GuildName"):GetComponent(UILabel)
    self.emptyGuild = self:FindGO("EmptyGuild")
    self.rankSp = self:FindGO("Ranksp"):GetComponent(UISprite)
    self.rankTxt = self:FindGO("Ranktxt"):GetComponent(UILabel)
    self:AddClickEvent(self.gameObject,
        function()
            self:PassEvent(MouseEvent.MouseClick, self)
        end)
end

function BattlePassRankCell:SetData(data)
    if not data then
        self.cellgo:SetActive(false)
        return
    end
    self.cellgo:SetActive(true)
    self.super.SetData(self, data)
    if not data.guildname or data.guildname == "" then
        self.guildName.gameObject:SetActive(false)
        self.emptyGuild:SetActive(true)
    else
        self.guildName.gameObject:SetActive(true)
        self.guildName.text = data.guildname
        self.emptyGuild:SetActive(false)
    end
    local guildportrait = tonumber(data.guildportrait) or 1
    if Table_Guild_Icon[guildportrait] then
        local Icon = Table_Guild_Icon[guildportrait].Icon
        guildportrait = Icon or ""
    else
        guildportrait = ""
    end
    IconManager:SetGuildIcon(guildportrait, self.guildIcon)
    self.level.text = "Lv." .. data.bplevel
    if data.rank then
        local spname = "Guild_icon_NO" .. data.rank
        if self.rankSp.atlas:GetSprite(spname) then
            self.rankTxt.text = ""
            self.rankSp.spriteName = spname
            self.rankSp.gameObject:SetActive(true)
        else
            self.rankTxt.text = data.rank
            self.rankSp.gameObject:SetActive(false)
        end
    else
        self.rankTxt.text = ZhString.BattlePassRankView_norank
        self.rankSp.gameObject:SetActive(false)
    end
    self:AddClickEvent(self.headIcon.gameObject,
        function()
            self:PassEvent(BattlePassEvent.RankViewSelectHead, self)
        end)
end
