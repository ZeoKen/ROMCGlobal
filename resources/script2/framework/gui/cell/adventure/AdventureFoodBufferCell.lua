-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Adventure/AdventureFoodBufferCell.txt

local baseCell = autoImport("BaseCell")
AdventureFoodBufferCell = class("AdventureFoodBufferCell", baseCell)

function AdventureFoodBufferCell:Init()
    self:initView()
end

function AdventureFoodBufferCell:initView()
    self.text = self:FindComponent("text", UILabel)
end

function AdventureFoodBufferCell:SetData(data)
    if 0 < data.value then
        self.text.text = "[c][1F74BF]" .. data.propVO.displayName .. "+" .. data:ValueToString()
            .. "[-][/c]"
    else
        self.text.text = "[c][1F74BF]" .. data.propVO.displayName .. data:ValueToString()
            .. "[-][/c]"
    end
end
