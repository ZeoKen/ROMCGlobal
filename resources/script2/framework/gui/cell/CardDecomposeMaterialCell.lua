-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/CardDecomposeMaterialCell.txt

autoImport("CardMakeMaterialCell")
CardDecomposeMaterialCell = class("CardDecomposeMaterialCell", CardMakeMaterialCell)

function CardDecomposeMaterialCell:SetData(data)
    if not data then
        self.cellData = data
        return
    end
    CardMakeMaterialCell.super.SetData(self, data.itemData)
    do
        local num = data.itemData.num
        if not (1 < num) then
            self.cellData = data
            return
        end
        self.numLab.text = data.isExtra and num
            or string.format(ZhString.CardDecompose_Material, num)
        self.cellData = data
    end
end
