-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/EnchantTransferSubView.txt

autoImport("EnchantTransferView")
EnchantTransferSubView = class("EnchantTransferSubView", EnchantTransferView)
autoImport("EnchantNewCombineView")
EnchantTransferSubView.BrotherView = EnchantIntegerCombineView
EnchantTransferSubView.EquipChooseControl = EquipChooseBord_CombineSize
