-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/EnchantAttrUpSubView.txt

autoImport("EnchantAttrUpView")
EnchantAttrUpSubView = class("EnchantAttrUpSubView", EnchantAttrUpView)
EnchantAttrUpSubView.ViewType = UIViewType.NormalLayer
autoImport("EnchantNewCombineView")
EnchantAttrUpSubView.BrotherView = EnchantIntegerCombineView
EnchantAttrUpSubView.EquipChooseControl = EquipChooseBord_CombineSize
