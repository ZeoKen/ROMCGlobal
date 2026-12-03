-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/BusinessmanMakeItemCell.txt

autoImport("BaseItemCell")
BusinessmanMakeItemCell = class("BusinessmanMakeItemCell", BaseItemCell)

function BusinessmanMakeItemCell:Init()
    BusinessmanMakeItemCell.super.Init(self)
    self:FindObjs()
    self:AddCellClickEvent()
end

function BusinessmanMakeItemCell:FindObjs()
    self.desc = self:FindGO("Desc"):GetComponent(UILabel)
    self.produceRate = self:FindGO("ProduceRate")
    if self.produceRate then
        self.produceRate = self.produceRate:GetComponent(UILabel)
    end
end

function BusinessmanMakeItemCell:SetData(data)
    if not data then
        return
    end
    BusinessmanMakeItemCell.super.SetData(self, data)
    do
        local staticData = data.staticData
        if not staticData then
            return
        end
        self.desc.text = staticData.Desc
        if self.desc.gameObject.activeInHierarchy then
            UIUtil.WrapLabel(self.desc)
        end
    end
end

function BusinessmanMakeItemCell:SetProduceRate(data)
    if not self.produceRate then
        return
    end
    do
        local rate = 100
        if data then
            if data.DynamicRate == 1 then
                rate = CommonFun.calcProduceRate(Game.Myself.data, data.Type, data.Category, data.id)
                    / 100
            end
            self.produceRate.text = string.format(ZhString.Businessman_ProduceRate, rate)
        end
        local gameObject = self.produceRate.gameObject
        gameObject:SetActive(data ~= nil)
    end
end

function BusinessmanMakeItemCell:SetProductNum(data, times)
    if not times then
        times = 0
    end
    self:UpdateNumLabel(data:GetProductNum() * times)
end
