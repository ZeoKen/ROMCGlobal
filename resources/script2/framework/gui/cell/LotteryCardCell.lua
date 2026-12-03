-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/LotteryCardCell.txt

local IconMap = { [2] = "mall_twistedegg_card_02" }
autoImport("LotteryCell")
LotteryCardCell = class("LotteryCardCell", LotteryCell)

function LotteryCardCell:FindObjs()
    LotteryCardCell.super.FindObjs(self)
    self.rate = self:FindGO("Rate"):GetComponent(UILabel)
    self.quality = self:FindGO("Quality"):GetComponent(UISprite)
end

function LotteryCardCell:SetData(data)
    LotteryCardCell.super.SetData(self, data)
    if not self.data then
        return
    end
    if self.rate then
        self.rate.text = string.format(ZhString.Lottery_DetailRate, data:GetRate())
    end
    if not self.quality then
        self.data = data
        return
    end
    self.quality.spriteName = IconMap[data.itemType] or ""
    self.data = data
end
