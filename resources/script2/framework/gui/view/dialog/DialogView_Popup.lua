-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Dialog/DialogView_Popup.txt

autoImport("DialogView")
DialogView_Popup = class("DialogView_Popup", DialogView)
DialogView_Popup.ViewType = UIViewType.Lv4PopUpLayer

function DialogView_Popup:GetShowHideMode()
    return PanelShowHideMode.CreateAndDestroy
end

function DialogView_Popup:ResetViewData()
    self:UpdateViewData()
end
