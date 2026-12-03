-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/ItemCardShareSmallCell.txt

local BaseCell = autoImport("BaseCell")
ItemCardShareSmallCell = class("ItemCardShareSmallCell", BaseCell)
CardUIConfig_Quality = {
    [1] = { bgColor = "dbdbdb", cardQualityColor = "bac6cf" },
    [2] = { bgColor = "e0edc3", cardQualityColor = "cef874" },
    [3] = { bgColor = "e5ecf3", cardQualityColor = "9be9ff" },
    [4] = { bgColor = "e8e3f7", cardQualityColor = "d0a7ff" },
    [5] = { bgColor = "F9E9B6", cardQualityColor = "FFDB35" },
    [6] = { bgColor = "F9C0BC", cardQualityColor = "FF3D31" }
}

function ItemCardShareSmallCell:ctor(go)
    ItemCardShareSmallCell.super.ctor(self, go)
end

function ItemCardShareSmallCell:Init()
    self:FindObj()
end

function ItemCardShareSmallCell:FindObj()
    self.cardQuality1 = self:FindComponent("CardQuality1", UISprite)
    self.cardQuality = self:FindComponent("CardQuality", UISprite)
    self.cardpos = self:FindComponent("CardPosition", UISprite)
    self.cardicon = self:FindComponent("CardIcon", UISpriteEx)
end

function ItemCardShareSmallCell:SetData(data)
    if not self.gameObject then
        return
    end
    self.data = data
    if not data or not data.cardInfo then
        self.gameObject:SetActive(false)
    else
        self.gameObject:SetActive(true)
        local mids = data.cardInfo.monsterID
        if mids and self.cardicon then
            if self.cardicon then
                local _, monsterID = next(mids)
                if not monsterID or not Table_Monster[monsterID] then
                    self.cardicon.gameObject:SetActive(false)
                else
                    local anchor = data.cardInfo.Anchor
                    if not anchor or not anchor[1] or not anchor[2] then
                        anchor = Vector2(0.5, 0.5)
                    else
                        anchor = Vector2(anchor[1], anchor[2])
                    end
                    self.cardicon.anchor = anchor
                    local setSuc = IconManager:SetFaceIcon(Table_Monster[monsterID].Icon,
                        self.cardicon)
                    if not setSuc then
                        IconManager:SetFaceIcon(Table_Monster[10001].Icon, self.cardicon)
                    end
                end
            else
                errorLog("Not Find CardIcon")
            end
        end
        if GameConfig.CardPosIconConfig then
            local sname = GameConfig.CardPosIconConfig[data.staticData.Type] or ""
            IconManager:SetUIIcon(sname, self.cardpos)
        end
        if self.numLab then
            self.numLab.text = data.num
        end
        local quality = data:GetCardQuality()
        if self.cardQuality then
            local colorCfg = CardUIConfig_Quality[quality]
            if colorCfg then
                local succ, color = ColorUtil.TryParseHexString(colorCfg.cardQualityColor)
                self.cardQuality.color = color
            end
        end
        if self.cardQuality1 then
            local colorCfg = CardUIConfig_Quality[quality]
            if colorCfg then
                local succ, color = ColorUtil.TryParseHexString(colorCfg.bgColor)
                self.cardQuality1.color = color
            end
        end
        self.cardpos.color = Color(1, 1, 1)
        self.cardicon.color = Color(1, 1, 1)
    end
end

function ItemCardShareSmallCell:SetIcon(spriteName)

end

function ItemCardShareSmallCell:SetCardGrey(grey)
    if grey == nil then
        grey = false
    end
    if grey then
        self.cardQuality.color = Color(0.615686274509804, 0.615686274509804, 0.615686274509804,
            0.6274509803921569)
        self.cardQuality1.color = Color(0.00392156862745098, 0.00784313725490196,
            0.011764705882352941, 0.6274509803921569)
        self.cardpos.color = Color(0.00392156862745098, 0.00784313725490196, 0.011764705882352941,
            0.6274509803921569)
        self.cardicon.color = Color(0.00392156862745098, 0.00784313725490196, 0.011764705882352941,
            0.6274509803921569)
        return
    end
    do
        local data = self.data
        if not data then
            return
        end
        local quality = data:GetCardQuality()
        if self.cardQuality then
            local colorCfg = CardUIConfig_Quality[quality]
            if colorCfg then
                local succ, color = ColorUtil.TryParseHexString(colorCfg.cardQualityColor)
                self.cardQuality.color = color
            end
        end
        if not self.cardQuality1 then
            self.cardpos.color = Color(1, 1, 1)
            self.cardicon.color = Color(1, 1, 1)
            return
        end
        local colorCfg = CardUIConfig_Quality[quality]
        if colorCfg then
            local succ, color = ColorUtil.TryParseHexString(colorCfg.bgColor)
            self.cardQuality1.color = color
        end
        self.cardpos.color = Color(1, 1, 1)
        self.cardicon.color = Color(1, 1, 1)
    end
end
