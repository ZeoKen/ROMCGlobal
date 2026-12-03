-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/LotteryMixItemCell.txt

LotteryMixItemCell = class("LotteryMixItemCell", LotteryCell)

function LotteryMixItemCell:Init()
    self:LoadPreferb("cell/LotteryMixItemCell", self.gameObject)
    LotteryMixItemCell.super.Init(self)
end

function LotteryMixItemCell:FindObjs()
    self.gotFlag = self:FindGO("Get")
    self.rateLab = self:FindComponent("RateLab", UILabel)
end

function LotteryMixItemCell:SetData(data)
    self.gameObject:SetActive(nil ~= data)
    if not data then
        self.data = data
        return
    end
    LotteryMixItemCell.super.SetData(self, data)
    do
        local unget = AdventureDataProxy.Instance:IsFashionNeverDisplay(data.itemid, true)
        self.gotFlag:SetActive(not unget)
        if not BranchMgr.IsJapan() or not unget then
            self.rateLab.gameObject:SetActive(false)
        else
            self.rateLab.gameObject:SetActive(true)
            self.rateLab.text = data:GetRate() .. "%"
        end
        self:UpdateMyselfInfo(data:GetItemData())
        self.data = data
    end
end
