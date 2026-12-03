-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/TwelvePVPItemCell.txt

autoImport("BagItemCell")
TwelvePVPItemCell = class("TwelvePVPItemCell", BagItemCell)
local LevelItem = GameConfig.TwelvePvp.ShopItemConfig.LevelItem

function TwelvePVPItemCell:Init()
    TwelvePVPItemCell.super.Init(self)
end

function TwelvePVPItemCell:SetData(data)
    TwelvePVPItemCell.super.SetData(self, data)
    if not data or not self.numLab then
        return
    end
    if not data.staticData or not data.staticData.id or LevelItem[data.staticData.id] then
        self.numLab.text = StringUtil.IntToRoman(data.num or 0)
        return
    end
    self.numLab.text = data.num or 0
end
