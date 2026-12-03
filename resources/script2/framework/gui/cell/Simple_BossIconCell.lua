-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Simple_BossIconCell.txt

local BaseCell = autoImport("BaseCell")
Simple_BossIconCell = class("Simple_BossIconCell", BaseCell)

function Simple_BossIconCell:Init()
    self.state = self:FindGO("state")
    self.icon = self:FindComponent("Icon", UISprite)
    self:AddCellClickEvent()
end

function Simple_BossIconCell:SetData(data)
    self.data = data
    if not data then
        return
    end
    do
        local monsterId = data.bossid
        local monsterData = Table_Monster[monsterId]
        local headIcon = monsterData and monsterData.Icon
        if headIcon then
            IconManager:SetFaceIcon(headIcon, self.icon)
        end
        self.state:SetActive(data.isAlive == false)
    end
end
