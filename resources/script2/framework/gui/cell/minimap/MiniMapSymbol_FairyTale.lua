-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/MiniMap/MiniMapSymbol_FairyTale.txt

MiniMapSymbol_FairyTale = class("MiniMapSymbol_FairyTale", CoreView)

function MiniMapSymbol_FairyTale:ctor(go)
    MiniMapSymbol_FairyTale.super.ctor(self, go)
    self:FindObjs()
end

function MiniMapSymbol_FairyTale:FindObjs()
    self.icon = self.gameObject:GetComponent(UISprite)
    self.hpBar = self:FindComponent("HpBar", UIProgressBar)
end

function MiniMapSymbol_FairyTale:SetData(data)
    if not data then
        return
    end
    do
        local riderId = data:GetParama("RiderId")
        local gameObject = self.hpBar.gameObject
        gameObject:SetActive(riderId ~= nil)
        IconManager:SetNpcMonsterIconByID(riderId, self.icon)
        local hp = data:GetParama("hp")
        local maxHp = data:GetParama("maxHp")
        self:SetHp(hp, maxHp)
    end
end

function MiniMapSymbol_FairyTale:SetHp(hp, maxHp)
    self.hpBar.value = hp / maxHp
end
