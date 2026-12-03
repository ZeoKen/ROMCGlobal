-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/RoleEquipItemCell.txt

autoImport("BaseItemCell")
RoleEquipItemCell = class("RoleEquipItemCell", BaseItemCell)
RoleEquipItemCell.FakeID = "Fake"

function RoleEquipItemCell:ctor(obj, index, isfashion)
    if index then
        self.index = index
    end
    RoleEquipItemCell.super.ctor(self, obj)
    if isfashion == nil then
        self.isfashion = false
    else
        self.isfashion = isfashion
    end
    if not self.index then
        self.noEffect = self:FindGO("NoEffect")
        self.offForbid = self:FindGO("OffForbid")
        self.forbidColdDown = self:FindComponent("ForbidColdDown", UISprite)
        self.redMark = self:FindGO("RedMark")
        self.redMark.gameObject:SetActive(false)
        self:AddCellClickEvent()
        self:AddCellDoubleClickEvt()
        return
    end
    self.symbol = self:FindComponent("Symbol", UISprite)
    if index == 5 or index == 6 then
        self.symbol.spriteName = "bag_equip_6"
    else
        self.symbol.spriteName = "bag_equip_" .. self.index
    end
    self.symbol:MakePixelPerfect()
    self.noEffect = self:FindGO("NoEffect")
    self.offForbid = self:FindGO("OffForbid")
    self.forbidColdDown = self:FindComponent("ForbidColdDown", UISprite)
    self.redMark = self:FindGO("RedMark")
    self.redMark.gameObject:SetActive(false)
    self:AddCellClickEvent()
    self:AddCellDoubleClickEvt()
end

function RoleEquipItemCell:SetData(data)
    RoleEquipItemCell.super.SetData(self, data)
    if not data or not data.staticData then
        self:Show(self.symbol)
    else
        self.noEffect:SetActive(false)
        self:SetIconGrey(data.id == RoleEquipItemCell.FakeID)
        self:SetMark(data.id == RoleEquipItemCell.FakeID)
        self:Hide(self.symbol)
    end
end

function RoleEquipItemCell:IsEffective()
    if not self.data then
        return true
    end
    local roleEquipBag = BagProxy.Instance:GetRoleEquipBag()
    local equip = roleEquipBag:GetEquipBySite(self.index)
    if not equip then
        return true
    end
    return equip.equipInfo.equipData.Type == self.data.equipInfo.equipData.Type
end

function RoleEquipItemCell:SetMark(b)
    self.redMark.gameObject:SetActive(b)
end
