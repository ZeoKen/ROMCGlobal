-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/BaseItemResultNewView.txt

autoImport("BaseItemResultView")
autoImport("BaseItemResultNewCell")
BaseItemResultNewView = class("BaseItemResultNewView", BaseItemResultView)
BaseItemResultNewView.CellControl = BaseItemResultNewCell
BaseItemResultNewView.CellPrefabName = "BaseItemResultNewCell"
BaseItemResultNewView.ViewType = UIViewType.PopUpLayer
