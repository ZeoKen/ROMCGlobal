-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/BaseItemResultNewCell.txt

autoImport("ItemNewCell")
autoImport("BaseItemResultCell")
BaseItemResultNewCell = class("BaseItemResultNewCell", ItemNewCell)
BaseItemResultNewCell.ItemCellName = "ItemNewCell"

function BaseItemResultNewCell:Init()
    BaseItemResultCell.Init(self)
end

function BaseItemResultNewCell:SetData(data)
    BaseItemResultCell.SetData(self, data)
end
