-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/BusinessmanMakeMaterialCell.txt

BusinessmanMakeMaterialCell = class("BusinessmanMakeMaterialCell", ItemCell)
local redString = "[c][FF622CFF]%s[-][/c]"
local PACKAGECHECK = GameConfig.PackageMaterialCheck.produce

function BusinessmanMakeMaterialCell:Init()
    local obj = self:LoadPreferb("cell/ItemCell", self.gameObject)
    obj.transform.localPosition = LuaGeometry.GetTempVector3()
    BusinessmanMakeMaterialCell.super.Init(self)
    self:FindObjs()
    self:AddCellClickEvent()
end

function BusinessmanMakeMaterialCell:FindObjs()
    self.count = self:FindGO("Count"):GetComponent(UILabel)
end

function BusinessmanMakeMaterialCell:SetData(data)
    if data then
        self.itemData = ItemData.new(nil, data.id)
        BusinessmanMakeMaterialCell.super.SetData(self, self.itemData)
        self:SetNum(data, 1)
    end
    self.data = data
end

function BusinessmanMakeMaterialCell:IsEnough()
    return self.isEnough
end

function BusinessmanMakeMaterialCell:SetNum(data, times)
    if not data then
        data = self.data
    end
    if not times then
        times = 0
    end
    local count = BagProxy.Instance:GetItemNumByStaticID(data.id, PACKAGECHECK)
    local needCount = data.num * times
    local str = string.format("%s/%s", count, needCount)
    self.isEnough = false
    if needCount <= count then
        self.isEnough = true
        self.count.text = str
    else
        self.count.text = string.format(redString, str)
    end
end
