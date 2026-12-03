-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/LotteryRecoverReadyCell.txt

LotteryRecoverReadyCell = class("LotteryRecoverReadyCell", ItemCell)

function LotteryRecoverReadyCell:Init()
    self.itemContainer = self:FindGO("ItemContainer")
    local obj = self:LoadPreferb("cell/ItemCell", self.itemContainer)
    obj.transform.localPosition = LuaGeometry.GetTempVector3()
    LotteryRecoverReadyCell.super.Init(self)
    self:FindObjs()
    self:AddEvts()
    self:HideNum()
end

function LotteryRecoverReadyCell:FindObjs()
    self.sub = self:FindGO("Sub")
    self.count = self:FindGO("Count"):GetComponent(UILabel)
end

function LotteryRecoverReadyCell:AddEvts()
    self:AddClickEvent(self.sub,
        function()
            self:PassEvent(LotteryEvent.Select, self)
        end)
end

function LotteryRecoverReadyCell:UpdateSub(data)
    if not data then
        data = self.data
    end
    self.sub:SetActive(0 < data.selectCount)
end

function LotteryRecoverReadyCell:UpdateCount()
    self.count.text = tostring(self.data.selectCount)
end

function LotteryRecoverReadyCell:SelectCount(offset)
    if self.data:SelectCount(offset) then
        self:UpdateSub()
        self:UpdateCount()
    end
end

function LotteryRecoverReadyCell:SetData(data)
    if data then
        self.gameObject:SetActive(true)
        local lotteryRecoverData = LotteryProxy.Instance:GetRecoverData(data.lotteryType, data.guid)
        LotteryRecoverReadyCell.super.SetData(self, lotteryRecoverData.itemData)
        self.data = lotteryRecoverData
        self:ActiveNewTag(false)
        self:HideBgSp()
        self:UpdateCount()
        self:UpdateSub()
        return
    end
    self.gameObject:SetActive(false)
end
