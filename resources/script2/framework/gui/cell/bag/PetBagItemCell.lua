-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/PetBagItemCell.txt

autoImport("BagItemCell")
PetBagItemCell = class("PetBagItemCell", BagItemCell)
local CDTextTickId = 1001

function PetBagItemCell:Init()
    PetBagItemCell.super.Init(self)
    if self.favoriteTip then
        self.favoriteTip.transform.localPosition = LuaGeometry.GetTempVector3(38, -36, 0)
    end
end

function PetBagItemCell:SetData(data)
    self:StopCDTextTick()
    PetBagItemCell.super.SetData(self, data)
    if not self.showMonsterIcon or type(data) ~= "table" or not data.staticData then
        self:UpdatePetCD()
        return
    end
    do
        local cfg = Game.Config_EggPet[data.staticData.id]
        if cfg then
            IconManager:SetNpcMonsterIconByID(cfg.id, self.icon)
        end
        self:UpdatePetCD()
    end
end

function PetBagItemCell:SetShowMonsterIcon(value)
    self.showMonsterIcon = value
end

function PetBagItemCell:UpdatePetCD()
    local cd = self:GetPetCD()
    local hasCD = 0 < cd
    self.hasPetCD = hasCD
    self:ClearCellCD()
    if hasCD then
        self:SetCDText(cd)
        self:StartCDTextTick()
    else
        self:StopCDTextTick()
        self:ClearCDText()
        self:RefreshCurrentPetTipFunc()
    end
end

function PetBagItemCell:GetPetCD()
    local data = self.data
    if type(data) ~= "table" or not data.staticData then
        return 0
    else
        return FunctionItemFunc.GetPetEggCD(data)
    end
end

function PetBagItemCell:SetCDText(cd)
    local label = self:GetPetCDLabel()
    if label then
        label.gameObject:SetActive(true)
        label.text = string.format("%ds", math.ceil(cd))
        return
    else
        return
    end
end

function PetBagItemCell:ClearCDText()
    local label = self.petCDLabel
    if label then
        label.text = ""
        label.gameObject:SetActive(false)
        return
    else
        return
    end
end

function PetBagItemCell:GetPetCDLabel()
    if not self then
        return nil
    end
    if self.petCDLabelInited then
        return self.petCDLabel
    end
    self.petCDLabelInited = true
    self.petCDLabel = self:FindComponent("PetCDLabel", UILabel)
    if self.petCDLabel then
        self.petCDLabel.gameObject:SetActive(false)
    end
    return self.petCDLabel
end

function PetBagItemCell:ClearCellCD()
    if not self.cdCtrl or not self.cdCtrl.IsRefreshing or not self.cdCtrl:IsRefreshing(self) then
        if self.ClearCD then
            self:ClearCD()
        end
    else
        self.cdCtrl:Remove(self)
        self.cdTextTick = nil
    end
end

function PetBagItemCell:StartCDTextTick()
    if not self.cdTextTick or not self.cdTextTick.isTicking then
        TimeTickManager.Me():ClearTick(self, CDTextTickId)
        self.cdTextTick = TimeTickManager.Me():CreateTick(0, 1000, self.UpdateCDTextTick, self,
            CDTextTickId)
        return
    else
        return
    end
end

function PetBagItemCell:StopCDTextTick()
    if self.cdTextTick then
        TimeTickManager.Me():ClearTick(self, CDTextTickId)
        self.cdTextTick = nil
        return
    else
        return
    end
end

function PetBagItemCell:UpdateCDTextTick()
    if not self.gameObject or Slua.IsNull(self.gameObject) or not self.gameObject.activeInHierarchy then
        self:StopCDTextTick()
        return
    end
    local cd = self:GetPetCD()
    if 0 < cd then
        self:SetCDText(cd)
    else
        self.hasPetCD = false
        self:StopCDTextTick()
        self:ClearCDText()
        self:RefreshCurrentPetTipFunc()
    end
end

function PetBagItemCell:RefreshCurrentPetTipFunc()
    local data = self.data
    if type(data) ~= "table" or not data.id then
        return
    end
    local tipsView = TipsView.me
    if not tipsView then
        return
    end
    local tip = tipsView.currentTip
    if not tip then
        return
    end
    local tipCell = tip.cells and tip.cells[1]
    if tipCell and type(tipCell.data) == "table" and tipCell.data.id == data.id then
        tipCell.data = data
        tipCell:UpdateTipFunc(tipCell.funcConfig)
    end
end

function PetBagItemCell:OnCellDestroy()
    self:StopCDTextTick()
    if PetBagItemCell.super.OnCellDestroy then
        PetBagItemCell.super.OnCellDestroy(self)
    end
end
