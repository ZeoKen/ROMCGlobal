-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/CouponChooseCell.txt

CouponChooseCell = class("CouponChooseCell", BaseCell)
CouponChooseCell.UnusableAlpha = 0.6

function CouponChooseCell:Init()
    self.iconSprite = self:FindComponent("Icon", UISprite)
    self.reduceLab = self:FindComponent("ReduceLab", UILabel)
    self.descLab = self:FindComponent("DescLab", UILabel)
    self.leftTimeLab = self:FindComponent("LeftTimeLab", UILabel)
    self.numLab = self:FindComponent("Num", UILabel)
    self.choose = self:FindGO("Choose")
    self:AddCellClickEvent()
end

function CouponChooseCell:SetData(data)
    self.data = data
    self:SetChoose(false)
    self:RefreshNum()
    if data == nil or data.staticData == nil then
        return
    end
    if self.iconSprite ~= nil then
        IconManager:SetItemIconById(data.staticData.id, self.iconSprite)
    end
    if self.reduceLab ~= nil then
        self.reduceLab.text = tostring(CouponProxy.Instance:GetReduceMoney(data.staticData.id))
    end
    if self.descLab ~= nil then
        self.descLab.text = string.format(ZhString.CouponChoosePopUp_Desc,
            CouponProxy.Instance:GetUseMinMoney(data.staticData.id))
    end
    self:RefreshUsable()
end

function CouponChooseCell:RefreshNum()
    if self.numLab == nil then
        return
    end
    local num = self.data ~= nil and tonumber(self.data.num) or 0
    self.numLab.text = 1 < num and "x" .. tostring(num) or ""
end

function CouponChooseCell:SetCost(cost)
    self.cost = cost or 0
    self:RefreshUsable()
end

function CouponChooseCell:SetChoose(b)
    if self.choose == nil then
        return
    end
    self.choose:SetActive(b == true)
end

function CouponChooseCell:UpdateLeftTime()
    self:RefreshUsable()
end

function CouponChooseCell:RefreshUsable()
    local data = self.data
    if data == nil or data.staticData == nil then
        self.usable = false
        return
    end
    self.usable = CouponProxy.Instance:IsUsable(data, self.cost or 0)
    self:SetAlpha(self.usable and 1 or CouponChooseCell.UnusableAlpha)
    if self.leftTimeLab == nil then
        return
    end
    if CouponProxy.Instance:IsExpired(data) then
        self.leftTimeLab.text = ZhString.CouponChoosePopUp_Expired
    else
        local left = CouponProxy.Instance:GetLeftSec(data)
        self.leftTimeLab.text = left == nil and ""
            or string.format(ZhString.CouponChoosePopUp_LeftTime,
                CouponProxy.Instance:FormatLeftTime(left))
    end
end

function CouponChooseCell:SetAlpha(a)
    local widgets = self.gameObject:GetComponentsInChildren(UIWidget)
    if widgets == nil then
        return
    end
    for i = 1, #widgets do
        widgets[i].alpha = a
    end
end
