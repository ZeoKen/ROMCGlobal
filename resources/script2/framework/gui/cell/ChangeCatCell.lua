-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ChangeCatCell.txt

local BaseCell = autoImport("BaseCell")
ChangeCatCell = class("ChangeCatCell", BaseCell)
autoImport("PlayerFaceCell")

function ChangeCatCell:Init()
    self:InitCell()
end

function ChangeCatCell:InitCell()
    local portrait = self:FindGO("Portrait")
    self.faceCell = PlayerFaceCell.new(portrait)
    self.name = self:FindComponent("Name", UILabel)
    self.stateLab = self:FindComponent("StateLab", UILabel)
    self.stateLab.text = ZhString.TeamInviteMembCell_ExpireTime
    self.changeBtn = self:FindGO("ChangeBtn")
    self:AddClickEvent(self.changeBtn,
        function(go)
            self:PassEvent(MouseEvent.MouseClick, self)
        end)
    local changeLab = self:FindComponent("Label", UILabel, self.changeBtn)
    changeLab.text = ZhString.TeamInviteMembCell_ChangeCat
end

function ChangeCatCell:SetData(data)
    self.data = data
    if not data then
        self:Hide(self.gameObject)
        return
    end
    self:Show(self.gameObject)
    local sdata = Table_MercenaryCat[data.id]
    local npcData = Table_Npc[sdata.NPCID]
    if nil == npcData then
        redlog("NPC 表未配佣兵猫ID---> ", sdata.NPCID)
        return
    end
    self.name.text = npcData.NameZh
    do
        local headImageData = HeadImageData.new()
        headImageData:TransByNpcData(npcData)
        self.faceCell:SetData(headImageData)
        self:UpdateRestTip()
    end
end

function ChangeCatCell:UpdateRestTip()
    local sdata = self.data
    local expiretime = sdata.expiretime
    local curtime = ServerTime.CurServerTime() / 1000
    if expiretime == 0 or not (expiretime <= curtime) then
        self:Hide(self.stateLab)
    else
        self:Show(self.stateLab)
        self.faceCell:SetIconActive(false)
    end
end
