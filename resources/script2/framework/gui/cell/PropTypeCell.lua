-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PropTypeCell.txt

local BaseCell = autoImport("BaseCell")
PropTypeCell = class("PropTypeCell", BaseCell)
local selectedSp = Color(0.8431372549019608, 0.9372549019607843, 0.996078431372549, 1)
local selectedLabel = Color(0.0 / 255.0, 0.4549019607843137, 0.7372549019607844, 1)

function PropTypeCell:Init()
    self:initView()
    self:AddCellClickEvent()
    self.isSelected = true
    self:SetIsSelect(false)
end

function PropTypeCell:initView()
    self.name = self:FindComponent("name", UILabel)
    self.bg = self:FindComponent("bg", UISprite)
end

function PropTypeCell:SetIsSelect(ret)
    if self.isSelected == ret then
        return
    end
    if ret then
        self.name.color = selectedLabel
        self.bg.color = selectedSp
    else
        self.name.color = LuaGeometry.GetTempColor(0, 0, 0, 1)
        self.bg.color = LuaGeometry.GetTempColor(1, 1, 1, 1)
    end
    self.isSelected = ret
end

function PropTypeCell:SetData(data)
    self.data = data
    if self.data.id then
        self.id = self.data.id
    end
    if self.data.name then
        self.name.text = self.data.name
    end
end
