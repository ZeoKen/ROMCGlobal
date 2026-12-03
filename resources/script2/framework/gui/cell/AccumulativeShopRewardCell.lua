-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/AccumulativeShopRewardCell.txt

autoImport("BaseCell")
AccumulativeShopRewardCell = class("AccumulativeShopRewardCell", BaseCell)
local RewardState = { Lock = 0, Unlock = 1, Finish = 2 }
local SkinAtlasName = "UI_Accumulative"
local PageSkins = {
    {
        bg = "Accumulative2_page1_list_bg",
        title = "2b53b9",
        count = "2b53b9",
        mark = "5a8de9",
        markBG = "d8e6ff"
    },
    {
        bg = "Accumulative2_page2_list_bg",
        title = "56309c",
        count = "56309c",
        mark = "ac81f1",
        markBG = "f0e6fb"
    },
    {
        bg = "Accumulative2_page3_list_bg",
        title = "d3602d",
        count = "d3602d",
        mark = "f7ae39",
        markBG = "fff3cf"
    },
    {
        bg = "Accumulative2_page4_list_bg",
        title = "d9434e",
        count = "d9434e",
        mark = "ef777b",
        markBG = "ffe9ef"
    }
}
local skinColors = nil

local function GetSkinColors(index)
    if not skinColors then
        skinColors = {}
    end
    local colors = skinColors[index]
    if not colors then
        local skin = PageSkins[index]

        local function parse(hex)
            local ok, color = ColorUtil.TryParseHexString(hex)
            return ok and color or nil
        end

        colors = {
            title = parse(skin.title),
            count = parse(skin.count),
            mark = parse(skin.mark),
            markBG = parse(skin.markBG)
        }
        skinColors[index] = colors
    end
    return colors
end

local scale = 0.4

function AccumulativeShopRewardCell:Init()
    AccumulativeShopRewardCell.super.Init(self)
    self:AddCellClickEvent()
    self.mark = self:FindGO("mark")
    local markLabel = self.mark and self.mark:GetComponent(UILabel)
    self.markLabel = markLabel
    local markBGGO = self:FindGO("markBG")
    local markBG = markBGGO and markBGGO:GetComponent(UISprite)
    self.markBG = markBG
    local bgGO = self:FindGO("BG (2)")
    local bg = bgGO and bgGO:GetComponent(UISprite)
    self.bg = bg
    self.titleLabel = self:FindGO("Title"):GetComponent(UILabel)
    self.itemIcon = self:FindGO("Icon"):GetComponent(UISprite)
    self.countLabel = self:FindGO("Count"):GetComponent(UILabel)
    self.mask = self:FindGO("mask")
    self.recvBtn = self:FindGO("RecvBtn")
    self.gotoBtn = self:FindGO("GotoBtn")
    self.unLock = self:FindGO("unLock")
    self.unlockLabel = self:FindGO("unlockLabel"):GetComponent(UILabel)
    self.unlockText = self:FindGO("unlockText"):GetComponent(UILabel)
    self.unlockLabel.text = ZhString.ExtraBonusCell_Unlock
    self.cardobj = self:FindGO("cardCell")
    self.cardItem = ItemCardCell.new(self.cardobj)
    self:AddClickEvent(self.gotoBtn,
        function()
            FunctionNewRecharge.Instance():OpenUI(PanelConfig.NewRecharge_TDeposit,
                FunctionNewRecharge.InnerTab.Deposit_ROB)
        end)
    self:AddClickEvent(self.recvBtn,
        function()
            if not self:CheckValidTime() then
                return
            end
            if self.index and self.data then
                ServiceSceneUser3Proxy.Instance:CallAccumDepositReward(self.data.idx)
            end
        end)
    self:AddClickEvent(self.itemIcon.gameObject,
        function()
            if self.data then
                local sdata = {
                    itemdata = ItemData.new("noviceshopreward", self.data.itemid),
                    funcConfig = {},
                    callback = callback
                }
                TipManager.Instance:ShowItemFloatTip(sdata, stick, NGUIUtil.AnchorSide.Left,
                    { -220, 0 })
            end
        end)
end

function AccumulativeShopRewardCell:CheckValidTime()
    if AccumulativeShopProxy.Instance:CheckValidTime() then
        return true
    end
    MsgManager.ShowMsgByID(40973)
    return false
end

function AccumulativeShopRewardCell:SetData(data)
    if data then
        self.data = data
        self.index = data.idx
        if self.data then
            local state = self.data.state or RewardState.Lock
            self.gotoBtn:SetActive(state == RewardState.Lock)
            self.recvBtn:SetActive(state == RewardState.Unlock)
            self.mask:SetActive(state == RewardState.Finish)
            self.mark:SetActive(state == RewardState.Finish)
            if not self.data.extraTip or self.data.extraTip == "" then
                self.unLock:SetActive(false)
            else
                self.unlockText.text = self.data.extraTip
                self.unLock:SetActive(true)
            end
            local item = Table_Item
            item = item[self.data.itemid or ""]
            local cardinfo = Table_Card[self.data.itemid]
            if item then
                if cardinfo then
                    self.itemIcon.spriteName = ""
                    self.cardobj:SetActive(true)
                    local itemdata = ItemData.new("noviceshopreward", self.data.itemid)
                    self.cardItem:SetData(itemdata)
                else
                    self.cardobj:SetActive(false)
                    IconManager:SetItemIcon(item.Icon, self.itemIcon)
                end
            end
            if self.data.price < 0 then
                self.titleLabel.text = ZhString.AccumulativeShop_AnyDeposit
            elseif self.data.price == 0 then
                self.titleLabel.text = ZhString.AccumulativeShop_FreeDeposit
            else
                self.titleLabel.text = string.format(ZhString.NoviceShop_Accumulated,
                    AccumulativeShopProxy.Instance:GetCurrencyType(), self.data.price)
            end
            local count = self.data.count or 1
            self.countLabel.text = "x " .. tostring(count)
        else
            redlog("rewardData nil")
        end
    else
        redlog("data nil")
    end
end

function AccumulativeShopRewardCell:SetSkinPage(page, pageCount)
    if not self.bg then
        return
    end
    local index = page or 1
    if (pageCount or 1) <= 1 then
        index = 2
    end
    if index < 1 then
        index = 1
    elseif #PageSkins < index then
        index = #PageSkins
    end
    local skin = PageSkins[index]
    local colors = GetSkinColors(index)
    local atlas = RO.AtlasMap.GetAtlas(SkinAtlasName)
    if atlas and self.bg.atlas ~= atlas then
        self.bg.atlas = atlas
    end
    if self.bg.spriteName ~= skin.bg then
        self.bg.spriteName = skin.bg
    end
    if self.titleLabel and colors.title then
        self.titleLabel.color = colors.title
    end
    if self.countLabel and colors.count then
        self.countLabel.color = colors.count
    end
    if self.markLabel and colors.mark then
        self.markLabel.color = colors.mark
    end
    if self.markBG and colors.markBG then
        self.markBG.color = colors.markBG
    end
end
