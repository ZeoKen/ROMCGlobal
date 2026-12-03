-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/RefineTransferSubView.txt

autoImport("RefineTransferView")
RefineTransferSubView = class("RefineTransferSubView", RefineTransferView)
RefineTransferSubView.ViewType = UIViewType.NormalLayer
autoImport("RefineIntegerCombineView")
RefineTransferSubView.BrotherView = RefineIntegerCombineView
