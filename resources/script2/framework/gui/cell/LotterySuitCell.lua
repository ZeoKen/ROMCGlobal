-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/LotterySuitCell.txt

autoImport("LotteryCell")
LotterySuitCell = class("LotterySuitCell", LotteryCell)

function LotterySuitCell:FindObjs()
    LotterySuitCell.super.FindObjs(self)
    self.forbidden = self:FindGO("Forbidden")
    self.choosen = self:FindGO("Choosen")
end

function LotterySuitCell:SetData(data)
    self.gameObject:SetActive(data ~= nil)
    self.data = data
    if data then
        self.realItemID = self.data.itemid
        self:UpdateGotFlag()
        self:UpdateCurBranch()
        LotterySuitCell.super.super.SetData(self, data:GetServerItemData())
        self:HideBgSp()
        self.data = data
        self:UpdateChoose()
        return
    else
        return
    end
end

function LotterySuitCell:SetForbidden(var)
    self.forbidden:SetActive(var)
end

function LotterySuitCell:SetChoose(id)
    self.chooseid = id
    self:UpdateChoose()
end

function LotterySuitCell:UpdateChoose()
    if not self.data or self.data.goodsID ~= self.chooseid then
        self:Hide(self.choosen)
    else
        self:Show(self.choosen)
    end
end

function LotterySuitCell:UpdateGotFlag()
    self.gotFlag:SetActive(self.data:CheckGoodsGot(true))
end
