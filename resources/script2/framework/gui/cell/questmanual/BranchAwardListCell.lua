-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/QuestManual/BranchAwardListCell.txt

local baseCell = autoImport("BaseCell")
BranchAwardListCell = class("BranchAwardListCell", baseCell)

function BranchAwardListCell:Init()
    self:initView()
end

function BranchAwardListCell:initView()
    self.lock = self:FindGO("lock")
    self.item = self:FindGO("ItemCell")
    self.select = self:FindGO("Select")
    self.itemCell = ItemCell.new(self.item)
    self:AddButtonEvent("ActiveBtn",
        function()
            self:PassEvent(QuestManualEvent.AwardClick, self)
        end)
end

function BranchAwardListCell:setIsSelected(isSelected)
    if self.isSelected == isSelected then
        return
    end
    self.isSelected = isSelected
    if not self.select then
        return
    end
    if isSelected then
        self.select:SetActive(true)
    else
        self.select:SetActive(false)
    end
end

function BranchAwardListCell:SetData(data)
    self.data = data
    local itemData = ItemData.new("QuickBuy", data.itemid)
    self.itemCell:SetData(itemData)
    self.isSelected = false
    self.select:SetActive(false)
    local isUnlock = true
    if not data.questList or not (0 < #data.questList) then
        self.lock:SetActive(not isUnlock)
        return
    end
    for i = 1, #data.questList do
        if data.questList[i].type ~= SceneQuest_pb.EQUESTLIST_SUBMIT then
            isUnlock = false
            break
        end
    end
    self.lock:SetActive(not isUnlock)
end
