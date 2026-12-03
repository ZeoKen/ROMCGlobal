-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/RedPacketCombineCell.txt

autoImport("ChatItemCombineCell")
autoImport("RedPacketItemCell")
RedPacketCombineCell = class("RedPacketCombineCell", ChatItemCombineCell)

function RedPacketCombineCell:FindObjs()
    self.childrenObjs = {}
    local go = nil
    for i = 1, self.childNum do
        go = self:FindChild("child" .. i)
        self.childrenObjs[i] = RedPacketItemCell.new(go)
    end
end
