-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/UIRoleSelect.txt

autoImport("UIModelRolesList")
UIRoleSelect = class("UIRoleSelect")
UIRoleSelect.ins = nil

function UIRoleSelect.Ins()
    if UIRoleSelect.ins == nil then
        UIRoleSelect.ins = UIRoleSelect.new()
    end
    return UIRoleSelect.ins
end

local tempTable = {}

function UIRoleSelect:Open()
    tempTable.view = PanelConfig.RolesSelect
    tempTable.viewdata = {}
    local uiInfo = tempTable
    UIManagerProxy.Instance:ShowUIByConfig(tempTable)
    TableUtility.TableClear(tempTable)
end

function UIRoleSelect:Close()

end
