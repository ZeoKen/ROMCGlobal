-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/NewServerListCell.txt

local baseCell = autoImport("BaseCell")
autoImport("QuestData")
NewServerListCell = class("NewServerListCell", baseCell)

function NewServerListCell:Init()
    self:initView()
    self:AddCellClickEvent()
end

function NewServerListCell:initView()
    self.serverName = self:FindComponent("ServerName", UILabel)
    self.serverid = self:FindComponent("ServerID", UILabel)
    self.serverStateText = self:FindComponent("ServerStateText", UILabel)
    self.serverStateIcon = self:FindComponent("ServerStateIcon", UISprite)
end

function NewServerListCell:SetData(data)
    self.data = data
    self.serverName.text = data.name
    if not data.servertype or data.servertype ~= "novice" then
        self.serverid.text = data.linegroup
    else
        self.serverid.text = ""
    end
    local spriteName = FunctionLogin.GetStateIcon(data.state)
    if spriteName == "" then
        self.serverStateIcon.gameObject:SetActive(false)
    else
        self.serverStateIcon.gameObject:SetActive(true)
        self.serverStateIcon.spriteName = spriteName
        self.serverStateIcon:MakePixelPerfect()
    end
    self.serverName.color = FunctionLogin.GetServerNameColor(data.state)
end
