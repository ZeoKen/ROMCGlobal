-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Skill/PvpTalentCell.txt

autoImport("TalentSkillCell")
PvpTalentCell = class("PvpTalentCell", BaseCell)

function PvpTalentCell:Init()
    PvpTalentCell.super.Init(self)
    local useless, config = next(GameConfig.PvpTeamRaid)
    self.layerNeedPoint = config.LayerNeedPoint
    self:FindObjs()
    self:InitTalentList()
end

function PvpTalentCell:FindObjs()
    self.labLayer = self:FindComponent("labLayer", UILabel)
    self.objBG = self:FindGO("Bg")
    self.gridScrollview = self:FindComponent("gridScrollview", UIScrollView)
end

function PvpTalentCell:InitTalentList()
    local gridTalents = self:FindComponent("gridTalents", UIGrid)
    self.listTalents = UIGridListCtrl.new(gridTalents, TalentSkillCell, "TalentSkillCell")
    self.listTalents:AddEventListener(MouseEvent.MouseClick, self.ShowTipHandler, self)
    self.listTalents:AddEventListener(SkillCell.Click_PreviewPeak, self.ShowPeakTipHandler, self)
    self.listTalents:AddEventListener(SkillCell.SimulationUpgrade, self.SimulationUpgradeHandler,
        self)
    self.listTalents:AddEventListener(SkillCell.SimulationDowngrade, self.SimulationDowngradeHandler,
        self)
end

function PvpTalentCell:SetData(data)
    local layerStr = nil
    self.layer = data.layer
    if 10 < data.layer then
        local first, second = math.modf(data.layer / 10)
        if 0 < second then
            layerStr = string.format("%s%s", ZhString.ChinaNumber[10],
                ZhString.ChinaNumber[second * 10])
        else
            layerStr = ZhString.ChinaNumber[10]
        end
        if 1 < first then
            layerStr = string.format("%s%s", ZhString.ChinaNumber[math.clamp(first, 1, 9)], layerStr)
        end
    else
        layerStr = ZhString.ChinaNumber[data.layer]
    end
    self.labLayer.text = string.format(ZhString.SkillView_Talent_Layer, layerStr)
    self.objBG:SetActive(data.layer % 2 ~= 0)
    self.listTalents:ResetDatas(data.skills)
    self.gridScrollview:ResetPosition()
end

function PvpTalentCell:GetLayerSimulateLevel()
    local cells = self.listTalents:GetCells()
    local level = 0
    if not cells then
        return level
    end
    for i = 1, #cells do
        level = level + cells[i]:GetSimulateLevel()
    end
    return level
end

function PvpTalentCell:SetLayerEnable(isEnabled)
    local cells = self.listTalents:GetCells()
    if not cells then
        return
    end
    for i = 1, #cells do
        cells[i]:SetCellEnable(isEnabled)
    end
end

function PvpTalentCell:SetLayerUpdateEnable(isEnabled)
    if isEnabled then
        isEnabled = self:GetLayerSimulateLevel() < self.layerNeedPoint
    end
    local cells = self.listTalents:GetCells()
    if not cells then
        return
    end
    for i = 1, #cells do
        cells[i]:SetUpgradeEnable(isEnabled, false)
    end
end

function PvpTalentCell:SetLayerDisableOperate()
    local cells = self.listTalents:GetCells()
    if not cells then
        return
    end
    for i = 1, #cells do
        cells[i]:SetDisableOperate()
    end
end

function PvpTalentCell:ResetLayer()
    local cells = self.listTalents:GetCells()
    if not cells then
        return
    end
    for i = 1, #cells do
        cells[i]:ResetLevel()
    end
end

function PvpTalentCell:ShowTipHandler(cell)
    self:PassEvent(MouseEvent.MouseClick, cell)
end

function PvpTalentCell:ShowPeakTipHandler(cell)
    self:PassEvent(SkillCell.Click_PreviewPeak, cell)
end

function PvpTalentCell:SimulationUpgradeHandler(cell)
    self:PassEvent(SkillCell.SimulationUpgrade, cell)
end

function PvpTalentCell:SimulationDowngradeHandler(cell)
    self:PassEvent(SkillCell.SimulationDowngrade, cell)
end

function PvpTalentCell:OnCellDestroy()
    self.listTalents:Destroy()
end
