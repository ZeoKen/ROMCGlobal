-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Guild/GuildRecruitCell.txt

local BaseCell = autoImport("BaseCell")
GuildRecruitCell = class("GuildRecruitCell", BaseCell)

function GuildRecruitCell:Init()
    self:FindObjs()
end

function GuildRecruitCell:FindObjs()
    self.dottedUnderline = self:FindGO("dot")
end

function GuildRecruitCell:SetData(data)

end
