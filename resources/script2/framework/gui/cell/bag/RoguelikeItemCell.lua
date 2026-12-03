-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/RoguelikeItemCell.txt

autoImport("BagItemCell")
RoguelikeItemCell = class("RoguelikeItemCell", BagItemCell)
local magicBottleItemId, magicBottleMaxNum = nil

function RoguelikeItemCell:Init()
    if not magicBottleItemId then
        magicBottleItemId = GameConfig.Roguelike.MagicBottleItemID
        magicBottleMaxNum = GameConfig.Roguelike.MagicBottleItemNum
    end
    RoguelikeItemCell.super.Init(self)
    local longPress = self.gameObject:GetComponent(UILongPress)

    function longPress.pressEvent(obj, state)
        self:PassEvent(MouseEvent.LongPress, { state, self })
    end

    self:InitEquipPart()
end

function RoguelikeItemCell:_UpdateData(data)
    RoguelikeItemCell.super._UpdateData(self, data)
    local itemId = data and data.staticData.id
    self:SetInvalid(Game.Myself:IsDead()
        or itemId
            and not ItemsWithRoleStatusChange.Instance():ItemIsCouldUseWithCurrentStatus(data.staticData.Type,
                itemId))
    self.equipGO:SetActive(true)
    local maxLevel, level = DungeonProxy.GetRoguelikeItemMaxLevel(itemId)
    if 1 < maxLevel then
        level = data.num or 0
        local gameObject = self.equiplv.gameObject
        gameObject:SetActive(0 < level)
        self:UpdateNumLabel(0)
    else
        self.equiplv.gameObject:SetActive(false)
    end
    self.equiplv.text = StringUtil.IntToRoman(level)
    self.attrGrid:Reposition()
    if not itemId or itemId ~= magicBottleItemId then
        return
    end
    self:UpdateNumLabel(string.format("%s/%s", data.num or 0, magicBottleMaxNum))
end

function RoguelikeItemCell:GetCD()
    local data = self.data
    if not data then
        return 0
    end
    local cd = CDProxy.Instance:GetItemInCD(data.staticData.id)
    return cd and cd:GetCd() or 0
end

function RoguelikeItemCell:GetMaxCD()
    local data = self.data
    if data then
        return DungeonProxy.GetRoguelikeItemCdTime(data.staticData.id)
    else
        return 0
    end
end
