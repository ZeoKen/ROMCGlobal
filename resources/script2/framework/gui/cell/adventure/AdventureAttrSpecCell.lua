-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Adventure/AdventureAttrSpecCell.txt

autoImport("AdventureAttrCell")
AdventureAttrSpecCell = class("AdventureAttrSpecCell", AdventureAttrCell)
local singleRowLabelMaxWidth = 120
local labelMaxWidth = 366
local valueRightPosX = 456
local valueRightPosY = -27
local valueLeftPosX = 213
local valueLeftPosY = 12

function AdventureAttrSpecCell:SetData(data)
    AdventureAttrSpecCell.super.SetData(self, data)
    self:LayoutCell()
end

function AdventureAttrSpecCell:LayoutCell(forceRight)
    local valuePos = self.value.transform.localPosition
    self.name:UpdateNGUIText()
    local size = NGUIText.CalculatePrintedSize(self.name.text)
    local width = size.x
    if not (singleRowLabelMaxWidth < width) or not (width < labelMaxWidth) then
        if labelMaxWidth <= width then
            valuePos.x = valueRightPosX
            valuePos.y = valueRightPosY
        else
            valuePos.x = forceRight and valueRightPosX or valueLeftPosX
            valuePos.y = valueLeftPosY
        end
    else
        valuePos.x = valueRightPosX
        valuePos.y = valueLeftPosY
    end
    self.value.transform.localPosition = valuePos
end
