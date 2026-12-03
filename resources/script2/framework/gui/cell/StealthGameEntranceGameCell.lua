-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/StealthGameEntranceGameCell.txt

local baseCell = autoImport("BaseCell")
StealthGameEntranceGameCell = class("StealthGameEntranceGameCell", baseCell)
local picIns = nil

function StealthGameEntranceGameCell:Init()
    if not picIns then
        picIns = PictureManager.Instance
    end
    self.tex = self:FindComponent("Tex", UITexture)
    self.label = self:FindComponent("Label", UILabel)
    self.finished = self:FindGO("Finished")
    self.choose = self:FindGO("Choose")
    self:AddCellClickEvent()
end

function StealthGameEntranceGameCell:SetData(data)
    self.data = data
    local flag = data ~= nil
    self.gameObject:SetActive(flag)
    if flag then
        self.texName = data.Pic
        picIns:SetSevenRoyalFamiliesTexture(self.texName, self.tex)
        self.label.text = Table_Map[data.id].NameZh
        self:UpdateFinished()
        self:UpdateChoose()
        return
    else
        return
    end
end

function StealthGameEntranceGameCell:OnExit()
    if self.texName then
        picIns:UnloadSevenRoyalFamiliesTexture(self.texName, self.tex)
    end
end

function StealthGameEntranceGameCell:SetChoose(chooseId)
    self.chooseId = chooseId
    self:UpdateChoose()
end

function StealthGameEntranceGameCell:UpdateFinished()
    local PointToReward = self.data.PointToReward
    local count = 0
    local dungeonIns = DungeonProxy.Instance
    for i = 1, #PointToReward do
        if dungeonIns:CheckClientRaidAchRewarded(PointToReward[i].Point) then
            count = count + 1
        end
    end
    local finished = count == #PointToReward
    self.finished:SetActive(finished)
    self.tex.color = finished and ColorUtil.NGUIDeepGray or ColorUtil.NGUIWhite
end

function StealthGameEntranceGameCell:UpdateChoose()
    self.choose:SetActive(self.data ~= nil and self.chooseId == self.data.id)
end
