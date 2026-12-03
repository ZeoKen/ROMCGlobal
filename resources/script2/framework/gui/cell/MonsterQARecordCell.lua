-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/MonsterQARecordCell.txt

local BaseCell = autoImport("BaseCell")
MonsterQARecordCell = class("MonsterQARecordCell", BaseCell)
local spriteMap = { [1] = "chatroom_icon_check", [-1] = "guild_script_bg02" }

function MonsterQARecordCell:Init()
    self:FindObjs()
end

function MonsterQARecordCell:FindObjs()
    self.record = self:FindGO("record"):GetComponent(UISprite)
    self.record.gameObject:SetActive(false)
end

function MonsterQARecordCell:SetData(data)
    local gameObject = self.record.gameObject
    gameObject:SetActive(data ~= 0)
    self.record.spriteName = spriteMap[data]
end
