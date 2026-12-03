-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/EquipConvertAttributeCell.txt

EquipConvertAttributeCell = class("EquipConvertAttributeCell", CoreView)
local valueColorStr = "[c][ffc64a]%s[-][/c]"

function EquipConvertAttributeCell:ctor(obj)
    EquipConvertAttributeCell.super.ctor(self, obj)
    self:Init()
end

function EquipConvertAttributeCell:Init()
    self.label = self:FindComponent("Label", UILabel)
end

function EquipConvertAttributeCell:SetData(idValueData)
    local flag = idValueData ~= nil
    self.gameObject:SetActive(flag)
    if not flag then
        return
    end
    local id = idValueData.id
    local value = idValueData.value or 0
    local sData = Table_EquipEffect[id]
    local tAttrType, attrType = type(sData.AttrType)
    if tAttrType == "string" then
        attrType = sData.AttrType
    elseif tAttrType == "table" then
        attrType = tostring(sData.AttrType[1])
    end
    local attrConfig = Game.Config_PropName[attrType]
    value = math.abs(value)
    local label = self.label
    local format = string.format
    local langByKey = OverSea.LangManager.Instance():GetLangByKey(sData.Dsc)
    label.text = format(langByKey,
        string.format(valueColorStr, attrConfig.IsPercent == 1 and value * 100 .. "%" or value))
end
