-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ActivityMapSymbolCell.txt

local BaseCell = autoImport("BaseCell")
ActivityMapSymbolCell = class("ActivityMapSymbolCell", BaseCell)

function ActivityMapSymbolCell:Init()
    self.icon = self:FindComponent("Icon", UISprite)
end

function ActivityMapSymbolCell:SetData(data)
    if not data then
        return
    end
    do
        local mapSymbol = data:GetMapSymbol()
        if not mapSymbol then
            return
        end
        IconManager:SetUIIcon(mapSymbol.SpriteName, self.icon)
        if mapSymbol.Size then
            self.icon.width = mapSymbol.Size[1]
            self.icon.height = mapSymbol.Size[2]
        end
    end
end
