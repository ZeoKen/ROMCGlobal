-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Pvp/PvpHeadCell.txt

PvpHeadCell = class("PvpHeadCell", PlayerFaceCell)

function PvpHeadCell:Init()
    PvpHeadCell.super.Init(self)
    self:SetSize()
end

function PvpHeadCell:SetSize()
    self.headIconCell:SetScale(0.7)
    self.headIconCell:SetMinDepth(10)
end

function PvpHeadCell:RefreshSelf(data)
    local data2 = data or self.data
    if data2 == PvpHeadData_Empty then
        self.gameObject:SetActive(false)
    else
        self.gameObject:SetActive(true)
        PvpHeadCell.super.RefreshSelf(self)
        self.level.text = data2.level
    end
end
