-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ReturnInviteReturnerTaskRewardCell.txt

local BaseCell = autoImport("BaseCell")
ReturnInviteReturnerTaskRewardCell = class("ReturnInviteReturnerTaskRewardCell", BaseCell)
autoImport("ItemCell")

function ReturnInviteReturnerTaskRewardCell:Init()
    ReturnInviteReturnerTaskRewardCell.super.Init(self)
    self.itemCell = ItemCell.new(self:FindGO("ItemCell", self.gameObject))
    self:AddClickEvent(self.gameObject,
        function()
            if self.itemCell and self.itemCell.data then
                self:PassEvent(ReturnActivityEvent.ClickTaskReward, self)
            end
        end)
end

function ReturnInviteReturnerTaskRewardCell:SetData(data)
    self.data = data
    self.itemCell:SetData(data)
end
