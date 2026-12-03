-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Pvp/TripleTeamRankCell.txt

autoImport("TeamPwsRankCell")
autoImport("TripleTeamSeasonLevelCell")
TripleTeamRankCell = class("TripleTeamRankCell", TeamPwsRankCell)

function TripleTeamRankCell:FindObjs()
    TripleTeamRankCell.super.FindObjs(self)
    self.gradeCellContainer = self:FindGO("labGrade")
    self.seasonLevelCell = TripleTeamSeasonLevelCell.new(self.gradeCellContainer)
end

function TripleTeamRankCell:UpdateLevel()
    if self.data then
        self.seasonLevelCell:SetData(self.data)
    end
end
