-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/SealTaskCell.txt

local BaseCell = autoImport("BaseCell")
SealTaskCell = class("SealTaskCell", BaseCell)
autoImport("ItemCell")

function SealTaskCell:Init()
    self:InitCell()
end

function SealTaskCell:InitCell()
    self.posLabel = self:FindComponent("PosName", UILabel)
    self.level = self:FindComponent("Level", UILabel)
    local dropGrid = self:FindComponent("DropGrid", UIGrid)
    self.dropCtl = UIGridListCtrl.new(dropGrid, ItemCell, "DropItemCell")
    local getBtn = self:FindGO("GetButton")
    self.getBtnLab = self:FindComponent("Label", UILabel, getBtn)
    self:AddClickEvent(getBtn,
        function(go)
            self:PassEvent(MouseEvent.MouseClick, self)
        end)
end

function SealTaskCell:SetData(data)
    self.data = data
    local data2 = data.staticData
    if data2.Map then
        self.posLabel.text = data2.Map
    end
    local list = {}
    local tbl = {}
    if data2.DisplayProps then
        for _, id in pairs(data2.DisplayProps) do
            local tempItem = ItemData.new("Reward", id)
            tempItem.num = 0
            table.insert(list, tempItem)
        end
    end
    self.level.text = data2.SealLevel .. ""
    self.getBtnLab.text = self.data.accept and ZhString.SealTaskCell_GiveUp
        or ZhString.SealTaskCell_Accept
    self.dropCtl:ResetDatas(list)
end
