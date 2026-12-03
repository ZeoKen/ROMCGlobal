-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PetSkillsCell.txt

local BaseCell = autoImport("BaseCell")
PetSkillsCell = class("PetSkillsCell", BaseCell)
autoImport("PetSkillCell")

function PetSkillsCell:Init()
    self.skillGrid = self:FindComponent("SkillGrid", UIGrid)
    self.skillsCtl = UIGridListCtrl.new(self.skillGrid, PetSkillCell, "PetSkillCell")
    self.skillsCtl:AddEventListener(MouseEvent.MouseClick, self.ClickSkill, self)
    self.endLine = self:FindGO("Line2")
end

function PetSkillsCell:ClickSkill(cell)
    local cells = self:GetCells()
    for i = 1, #cells do
        cells[i]:SetSelect(cells[i] == cell)
    end
    self:PassEvent(MouseEvent.MouseClick, cell)
end

local tempV3 = LuaVector3()

function PetSkillsCell:SetData(datas)
    if datas and 0 < #datas then
        self.skillsCtl:ResetDatas(datas)
        local count = #datas
        local cellHeight = self.skillGrid.cellHeight
        local maxPerLine = self.skillGrid.maxPerLine
        local line2_posY = -135 - (math.ceil(count / maxPerLine) - 1) * cellHeight
        tempV3[2] = line2_posY
        self.endLine.transform.localPosition = tempV3
    end
end

function PetSkillsCell:HideLine(flag)
    if flag then
        self:Hide(self.endLine)
    else
        self:Show(self.endLine)
    end
end

function PetSkillsCell:SetScale(size)
    local cells = self:GetCells()
    if not cells then
        return
    end
    for i = 1, #cells do
        cells[i]:SetScale(size)
    end
end

function PetSkillsCell:GetCells()
    if self.skillsCtl then
        return self.skillsCtl:GetCells()
    else
        return
    end
end

local function IsSkillSlotMatch(skillSlots, skillSlot)
    if skillSlots == nil then
        return true
    end
    if skillSlot == nil then
        return false
    end
    for i = 1, #skillSlots do
        if skillSlots[i] == skillSlot then
            return true
        end
    end
    return false
end

function PetSkillsCell:PlayResetEffect(skillSlots)
    local cells = self:GetCells()
    if not cells then
        return
    end
    for i = 1, #cells do
        local data = cells[i].data
        if skillSlots == nil
            or type(data) == "table" and IsSkillSlotMatch(skillSlots, data.skillSlot) then
            cells[i]:PlayResetEffect()
        end
    end
end
