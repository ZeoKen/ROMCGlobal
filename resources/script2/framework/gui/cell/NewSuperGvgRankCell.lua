-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/NewSuperGvgRankCell.txt

autoImport("NewGvgRankCell")
NewSuperGvgRankCell = class("NewSuperGvgRankCell", NewGvgRankCell)

function NewSuperGvgRankCell:FindObj()
    NewSuperGvgRankCell.super.FindObj(self)
    self.guildNameGvgGroupLab = self:FindGO("GuildNameGvgGroup")
    self.guildNameGvgGroupLabSp = SpriteLabel.new(self.guildNameGvgGroupLab, nil, 18, 18, true, 0.6)
end

function NewSuperGvgRankCell:SetData(data)
    NewSuperGvgRankCell.super.SetData(self, data)
    self:SetSpriteLab()
end

function NewSuperGvgRankCell:SetSpriteLab()
    if not self.guildNameGvgGroupLabSp then
        return
    end
    if not self.data then
        return
    end
    local guildName = self.data:GetGuildName()
    local battlelineStr = self.data:GetBattlelineStr()
    if not self.data.serverId
        or not (0 < self.data.serverId)
        or not GvgProxy.Instance:CheckDiffServerValid() then
        self.guildNameGvgGroupLabSp:SetText(string.format(ZhString.NewGVG_GroupIDSP, guildName,
            battlelineStr))
    else
        self.guildNameGvgGroupLabSp:SetText(string.format(ZhString.NewGVG_GroupServerIDSP, guildName,
            self.data.serverId, battlelineStr))
    end
end
