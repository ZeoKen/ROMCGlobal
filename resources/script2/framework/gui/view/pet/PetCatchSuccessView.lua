-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Pet/PetCatchSuccessView.txt

PetCatchSuccessView = class("PetCatchSuccessView", BaseView)
PetCatchSuccessView.ViewType = UIViewType.Show3D2DLayer
autoImport("ItemCell")

function PetCatchSuccessView:Init()
    self.effect = self:FindGO("EffectContainer")
    self.bgClick = self:FindGO("BgClick")
    self:AddClickEvent(self.bgClick,
        function(go)
            self:CloseSelf()
        end)
    local itemCellGO = self:FindGO("ItemCell")
    self.itemCell = ItemCell.new(itemCellGO)
    self.itemName = self:FindComponent("ItemName", UILabel)
    self:LoadPreferb_ByFullPath(ResourcePathHelper.Effect("UI/13itemShine"), self.effect)
end

function PetCatchSuccessView:UpdateInfo()
    self.itemCell:SetData(self.item)
    if self.itemName then
        self.itemName.text = self.item:GetName()
    end
end

function PetCatchSuccessView:OnEnter()
    PetCatchSuccessView.super.OnEnter(self)
    self.item = self.viewdata.viewdata
    self:UpdateInfo()
    self.effect:SetActive(true)
end

function PetCatchSuccessView:OnExit()
    PetCatchSuccessView.super.OnExit(self)
    self.effect:SetActive(false)
end
