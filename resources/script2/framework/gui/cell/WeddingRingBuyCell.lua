-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/WeddingRingBuyCell.txt

autoImport("HappyShopBuyItemCell")
WeddingRingBuyCell = class("WeddingRingBuyCell", HappyShopBuyItemCell)

function WeddingRingBuyCell:SetData(data)
    WeddingRingBuyCell.super.SetData(self, data)
    self.maxcount = 1
end

function WeddingRingBuyCell:UpdateOwnInfo()
    if not self.shopdata then
        return
    end
    do
        local own = 0
        if self.shopdata.goodsID == WeddingProxy.Instance:GetWeddingRingid() then
            own = 1
        end
        self.ownInfo.text = string.format(ZhString.HappyShop_OwnInfo, own)
    end
end

function WeddingRingBuyCell:Confirm()
    if not self.shopdata then
        return
    end
    do
        local goodsID = self.shopdata.goodsID
        if goodsID == WeddingProxy.Instance:GetWeddingRingid() then
            MsgManager.ShowMsgByID(9642)
            return
        end
        local moneyid = self.shopdata.ItemID
        if moneyid ~= nil then
            local moneyCount = self.shopdata.ItemCount
            local itemName = ""
            local item = Table_Item[moneyid]
            if item ~= nil then
                itemName = item.NameZh
            end
            local isEnough = moneyCount <= WeddingProxy.Instance:GetItemCount(moneyid)
            if isEnough then
                local sb = LuaStringBuilder.CreateAsTable()
                sb:Append(StringUtil.NumThousandFormat(moneyCount))
                sb:Append(itemName)
                itemName = sb:ToString()
                sb:Destroy()
                local ringName = ""
                local staticData = Table_Item[goodsID]
                if staticData ~= nil then
                    ringName = staticData.NameZh
                end
                if BranchMgr.IsJapan() then
                    OverseaHostHelper:GachaUseComfirm(moneyCount,
                        function()
                            ServiceWeddingCCmdProxy.Instance:CallBuyWeddingRingCCmd(self.shopdata.id,
                                moneyid)
                            self.gameObject:SetActive(false)
                        end)
                else
                    MsgManager.ConfirmMsgByID(9618,
                        function()
                            ServiceWeddingCCmdProxy.Instance:CallBuyWeddingRingCCmd(self.shopdata.id,
                                moneyid)
                            self.gameObject:SetActive(false)
                        end,
                        nil, nil, itemName, ringName)
                end
            else
                MsgManager.ShowMsgByID(9620, itemName)
            end
        end
    end
end
