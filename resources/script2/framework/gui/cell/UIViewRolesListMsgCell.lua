-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/UIViewRolesListMsgCell.txt

local baseCell = autoImport("BaseCell")
UIViewRolesListMsgCell = class("UIViewRolesListMsgCell", baseCell)

function UIViewRolesListMsgCell:Init()
    self:FindObjs()
end

function UIViewRolesListMsgCell:FindObjs()
    self.textLabel = self:FindGO("Label"):GetComponent(UILabel)
end

function UIViewRolesListMsgCell:SetData(data)
    if not data then
        return
    end
    self.textLabel.text = OverseaHostHelper:FilterLangStr((BranchMgr.IsChina() or BranchMgr.IsTW())
        and data
        or string.gsub(data, "ï¼š", ":"))
end
