-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/DoujinshiButtonCell.txt

local baseCell = autoImport("BaseCell")
DoujinshiButtonCell = class("DoujinshiButtonCell", baseCell)
local ArrayFindIndex = TableUtility.ArrayFindIndex
local NormalColor = LuaColor.New(0.7372549019607844, 1.0, 0.9882352941176471, 1.0)
local ImportentColor = LuaColor.New(1.0, 0.9333333333333333, 0.41568627450980394, 1.0)
local ImportentIcon = { tab_icon_60 = 1, tab_icon_150 = 1 }

function DoujinshiButtonCell:Init()
    self:initView()
end

function DoujinshiButtonCell:initView()
    self.activity_texture = self:FindComponent("activity_texture", UITexture)
    self.activity_label = self:FindComponent("activity_label", UILabel)
    self.holderSp = self:FindComponent("holderSp", GradientUISprite)
    self:ResetDepth()
end

function DoujinshiButtonCell:ResetDepth()
    local sp = self.gameObject:GetComponent(UISprite)
    sp.depth = sp.depth + 30
    self.activity_texture.depth = self.activity_texture.depth + 30
    self.activity_label.depth = self.activity_label.depth + 30
    self.holderSp.depth = self.holderSp.depth + 30
end

function DoujinshiButtonCell:SetData(data)
    self.data = data
    self:Show(self.holderSp)
    self.activity_texture.gameObject:SetActive(false)
    self.activity_label.text = data.name
    IconManager:SetUIIcon(data.icon, self.holderSp)
    if ImportentIcon[data.icon] then
        self.holderSp.gradientTop = ImportentColor
    else
        self.holderSp.gradientTop = NormalColor
    end
end

function DoujinshiButtonCell:UpdateLabel(text)
    if self.activity_label then
        self.activity_label.text = text
    end
end

function DoujinshiButtonCell:UpdateAuction(totalSec, hour, min, sec)
    if not self.data or totalSec == nil or hour == nil then
        return
    end
    if 24 <= hour then
        self.activity_label.text = orginStringFormat(ZhString.Auction_CountdownDayName, hour / 24)
    else
        self.activity_label.text = orginStringFormat(ZhString.Auction_CountdownName, hour, min, sec)
    end
end

local LogMap = {}
local _defaultOrder = 1000

local function DefaultOrder()
    _defaultOrder = _defaultOrder + 1
    return _defaultOrder
end

local HotEntranceOrder = GameConfig.HotEntrance
if HotEntranceOrder then
    HotEntranceOrder = GameConfig.HotEntrance.Order
end

function DoujinshiButtonCell:GetOrder()
    if self.customOrder then
        return self.customOrder
    end
    local icon, name, order = nil
    if self.data then
        icon, name = self.data.icon, self.data.name
        if HotEntranceOrder then
            local index = ArrayFindIndex(HotEntranceOrder, icon)
            if 0 < index then
                order = index
            end
        end
    end
    if not order then
        order = DefaultOrder()
    end
    if icon and not LogMap[icon] then
        LogMap[icon] = 1
        redlog("热点按钮顺序", name, icon, order)
    end
    return order
end

function DoujinshiButtonCell:SetCustomOrder(val)
    self.customOrder = val
end

function DoujinshiButtonCell:UpdateOrder()
    self.trans:SetSiblingIndex(self:GetOrder())
end
