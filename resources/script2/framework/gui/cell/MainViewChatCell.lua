-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/MainViewChatCell.txt

local baseCell = autoImport("BaseCell")
MainViewChatCell = class("MainViewChatCell", baseCell)

function MainViewChatCell:Init()
    self:FindObjs()
end

function MainViewChatCell:FindObjs()
    self.label = self.gameObject:GetComponent(UILabel)
end

function MainViewChatCell:SetData(data)
    self.label.text = OverseaHostHelper:FilterLangStr((BranchMgr.IsChina() or BranchMgr.IsTW())
        and data
        or string.gsub(data, "：", ":"))
end
