-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/MapInfoCell.txt

local BaseCell = autoImport("BaseCell")
MapInfoCell = class("MapInfoCell", BaseCell)
MapInfoType = { Event = 1, Npc = 2, ExitPoint = 3 }

function MapInfoCell:Init()
    self:InitCell()
end

function MapInfoCell:InitCell()
    self.icon = self:FindComponent("MapIcon", UISprite)
    self.name = self:FindComponent("InfoName", UILabel)
    self:AddCellClickEvent()
end

function MapInfoCell:SetData(data)
    self.data = data
    local type = data.type
    local icon = data.icon
    local text = data.label
    local iconScale = data.iconScale
    if not type or not icon or not text then
        return
    end
    if type == MapInfoType.Npc or type == MapInfoType.ExitPoint then
        if not IconManager:SetMapIcon(icon, self.icon) then
            self.gameObject:SetActive(false)
            return
        end
        self.gameObject:SetActive(true)
    elseif type == MapInfoType.Event then
        if not IconManager:SetUIIcon(icon, self.icon) then
            self.gameObject:SetActive(false)
            return
        end
        self.gameObject:SetActive(true)
    end
    self.icon:MakePixelPerfect()
    if iconScale then
        self.icon.width = self.icon.width * iconScale
        self.icon.height = self.icon.height * iconScale
    end
    self.name.text = text
end
