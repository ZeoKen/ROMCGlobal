-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ExchangeItemData.txt

autoImport("ItemData")
ExchangeItemData = class("ExchangeItemData", ItemData)

function ExchangeItemData:ctor(config)
    ExchangeItemData.super.ctor(self, "exchange", config.ItemID)
    self.config = config
end
