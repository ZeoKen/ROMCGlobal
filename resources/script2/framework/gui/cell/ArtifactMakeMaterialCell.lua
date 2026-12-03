-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ArtifactMakeMaterialCell.txt

ArtifactMakeMaterialCell = class("ArtifactMakeMaterialCell", ItemCell)

function ArtifactMakeMaterialCell:Init()
    local obj = self:LoadPreferb("cell/ItemCell", self.gameObject)
    obj.transform.localPosition = LuaGeometry.GetTempVector3()
    ArtifactMakeMaterialCell.super.Init(self)
    self:FindObjs()
    self:AddCellClickEvent()
end

function ArtifactMakeMaterialCell:FindObjs()
    self.count = self:FindGO("Count"):GetComponent(UILabel)
end

local redString = "[c][FF622CFF]%s[-][/c]"

function ArtifactMakeMaterialCell:SetData(data)
    if not data then
        self.data = data
        return
    end
    self.itemData = ItemData.new(nil, data.id)
    ArtifactMakeMaterialCell.super.SetData(self, self.itemData)
    do
        local count = GuildProxy.Instance:GetGuildPackItemNumByItemid(data.id)
        local str = string.format("%s/%s", tostring(count), tostring(data.num))
        self.isEnough = false
        if data.num <= count then
            self.isEnough = true
            self.count.text = str
        else
            self.count.text = string.format(redString, str)
        end
        self.data = data
    end
end

function ArtifactMakeMaterialCell:IsEnough()
    return self.isEnough
end

function ArtifactMakeMaterialCell:NeedCount()
    return self.isEnough and 0
        or self.data.num - GuildProxy.Instance:GetGuildPackItemNumByItemid(self.data.id)
end
