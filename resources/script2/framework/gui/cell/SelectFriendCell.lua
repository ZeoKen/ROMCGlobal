-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/SelectFriendCell.txt

autoImport("FriendBaseCell")
local baseCell = autoImport("BaseCell")
SelectFriendCell = class("SelectFriendCell", FriendBaseCell)

function SelectFriendCell:Init()
    self:FindObjs()
    self:InitShow()
end

function SelectFriendCell:FindObjs()
    SelectFriendCell.super.FindObjs(self)
    self.mask = self:FindGO("Mask")
    self.guildIcon = self:FindGO("GuildIcon"):GetComponent(UISprite)
    self.guildName = self:FindGO("GuildName"):GetComponent(UILabel)
    self.emptyGuild = self:FindGO("EmptyGuild")
end

function SelectFriendCell:InitShow()
    SelectFriendCell.super.InitShow(self)
    local selectBtn = self:FindGO("SelectBtn")
    self:SetEvent(selectBtn,
        function()
            self:PassEvent(SelectFriendEvent.Select, self)
        end)
end

function SelectFriendCell:SetData(data)
    SelectFriendCell.super.SetData(self, data)
    if not data then
        return
    end
    self.mask:SetActive(data.offlinetime ~= 0)
    if data.guildname == "" then
        self:SetGuild(false)
    else
        self:SetGuild(true)
        self.guildName.text = data.guildname
        local guildportrait = tonumber(data.guildportrait) or 1
        if Table_Guild_Icon[guildportrait] then
            local Icon = Table_Guild_Icon[guildportrait].Icon
            guildportrait = Icon or ""
        else
            guildportrait = ""
        end
        IconManager:SetGuildIcon(guildportrait, self.guildIcon)
    end
end

function SelectFriendCell:SetGuild(isActive)
    self.emptyGuild:SetActive(not isActive)
    self.guildName.gameObject:SetActive(isActive)
    self.guildIcon.gameObject:SetActive(isActive)
end
