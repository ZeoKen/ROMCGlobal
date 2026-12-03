-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/EnchantSubView.txt

autoImport("EnchantNewView")
EnchantSubView = class("EnchantSubView", EnchantNewView)
EnchantSubView.ViewType = UIViewType.NormalLayer
autoImport("EnchantNewCombineView")
EnchantSubView.BrotherView = EnchantIntegerCombineView
EnchantSubView.EquipChooseControl = EquipChooseBord_CombineSize
