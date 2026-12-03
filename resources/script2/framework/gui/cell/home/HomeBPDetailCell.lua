-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Home/HomeBPDetailCell.txt

HomeBPDetailCell = class("HomeBPDetailCell", BaseCell)

function HomeBPDetailCell:Init()
    HomeBPDetailCell.super.Init(self)
    self:FindObjs()
    self:AddEvts()
end

function HomeBPDetailCell:FindObjs()
    self.labDetails = self:FindComponent("Label", UILabel)
end

function HomeBPDetailCell:AddEvts()

end

function HomeBPDetailCell:SetData(data)
    self.data = data
    local haveData = data ~= nil
    if self.isActive ~= haveData then
        self.gameObject:SetActive(haveData)
        self.isActive = haveData
    end
    if haveData then
        self.labDetails.text = data
        return
    else
        return
    end
end
