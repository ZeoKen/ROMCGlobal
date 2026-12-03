-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/EnchantThirdAttrResetSubView.txt

autoImport("EnchantThirdAttrResetView")
EnchantThirdAttrResetSubView = class("EnchantThirdAttrResetSubView", EnchantThirdAttrResetView)
EnchantThirdAttrResetSubView.ViewType = UIViewType.NormalLayer
autoImport("EnchantNewCombineView")
EnchantThirdAttrResetSubView.BrotherView = EnchantIntegerCombineView
EnchantThirdAttrResetSubView.EquipChooseControl = EquipChooseBord_CombineSize
