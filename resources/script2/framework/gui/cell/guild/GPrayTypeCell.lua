-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Guild/GPrayTypeCell.txt

local BaseCell = autoImport("BaseCell")
GPrayTypeCell = class("GPrayTypeCell", BaseCell)
autoImport("GFaithTypeCell")

function GPrayTypeCell:Init()
    self.bg = self:FindComponent("Bg", UISprite)
    self.sliverIcon = self:FindComponent("NeedSliver", UISprite)
    IconManager:SetItemIcon(Table_Item[100].Icon, self.sliverIcon)
    self.contributeIcon = self:FindComponent("NeedContribute", UISprite)
    IconManager:SetItemIcon("item_140", self.contributeIcon)
    self.attriBg = self:FindComponent("AttriBg", UISprite)
    self.level = self:FindComponent("Level", UILabel)
    self.tipLabel = self:FindComponent("Label", UILabel)
    self.robLabel = self:FindComponent("ROBLabel", UILabel)
    self.contriLabel = self:FindComponent("ContriLabel", UILabel)
    self.chooseSymbol = self:FindGO("ChooseSymbol")
    self:AddCellClickEvent()
    self.effectBg = self:FindComponent("EffectContainer", ChangeRqByTex)
end

function GPrayTypeCell:SetData(data)
    self.data = data
    if not data then
        return
    end
    local staticData = data.staticData
    do
        local level = data.level
        self.level.text = level
        local colorCfg = Table_GFaithUIColorConfig[staticData.id]
        if colorCfg then
            local hasc, rc = ColorUtil.TryParseHexString(colorCfg.levelEffect_Color)
            self.level.effectColor = rc
            local hasc2, rc2 = ColorUtil.TryParseHexString(colorCfg.iconBg_Color)
            self.attriBg.color = rc2
        end
        self.robLabel.text = data.cost_money
        self.contriLabel.text = data.cost_contribution
        self.tipLabel.text = staticData.Name .. ZhString.GPrayTypeCell_Pray
    end
end

function GPrayTypeCell:SetChoose(b)
    self.chooseSymbol:SetActive(b)
end

function GPrayTypeCell:PlayPrayEffect()
    self:PlayUIEffect(EffectMap.UI.GodlessBlessing, self.effectBg.gameObject, true,
        GPrayTypeCell.PrayEffectHandle, self)
end

function GPrayTypeCell.PrayEffectHandle(effectHandle, owner)
    if effectHandle and not LuaGameObject.ObjectIsNull(effectHandle.gameObject) then
        owner.effectBg:AddChild(effectHandle.gameObject)
    end
end
