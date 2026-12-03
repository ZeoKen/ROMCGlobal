-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/DisneyHappyPointRewardCell.txt

local BaseCell = autoImport("BaseCell")
DisneyHappyPointRewardCell = class("DisneyHappyPointRewardCell", BaseCell)

function DisneyHappyPointRewardCell:Init()
    self:FindObjs()
    self:AddCellClickEvent()
end

function DisneyHappyPointRewardCell:FindObjs()
    self.itemCell = self:FindGO("ItemCell")
    self.itemCell_Widget = self.itemCell:GetComponent(UIWidget)
    self.itemIcon = self:FindGO("Icon", self.itemCell):GetComponent(UISprite)
    self.itemCount = self:FindGO("Count", self.itemCell):GetComponent(UILabel)
    self.itemHighLight = self:FindGO("HighLight", self.itemCell)
    self.processLabel = self:FindGO("ProcessLabel"):GetComponent(UILabel)
    self.finishSymbol = self:FindGO("Finish")
    self.processSlider = self:FindGO("Slider"):GetComponent(UISlider)
end

function DisneyHappyPointRewardCell:SetData(data)
    xdlog("奖励cell", data.lastProcess, data.process)
    self.data = data
    local curProcess = DisneyProxy.Instance.allServerHappyValue or 0
    local value = nil
    value = curProcess <= data.lastProcess and 0
        or data.process <= curProcess and 1
        or (curProcess - data.lastProcess) / (data.process - data.lastProcess)
    self.processSlider.value = value
    self.processLabel.text = data.process
    if not data.canGet or value ~= 1 then
        self.itemHighLight:SetActive(false)
        self.enableGetReward = false
    else
        self.itemHighLight:SetActive(true)
        self.enableGetReward = true
    end
    self.finishSymbol:SetActive(not data.canGet)
    local alpha = data.canGet and 1 or 0.4
    self.itemCell_Widget.alpha = alpha
    local itemId = data.itemId
    local itemData = Table_Item[itemId]
    if itemData then
        IconManager:SetItemIcon(itemData.Icon, self.itemIcon)
        return
    end
    redlog("Item表缺少配置", itemId)
end
