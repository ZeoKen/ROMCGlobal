-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PveGeffenMagicSeasonRewardCell.txt

PveGeffenMagicSeasonRewardCell = class("PveGeffenMagicSeasonRewardCell", BaseCell)

function PveGeffenMagicSeasonRewardCell:Init()
    self:FindObjs()
end

function PveGeffenMagicSeasonRewardCell:FindObjs()
    self.parentWidget = self.gameObject:GetComponent(UIWidget)
    self.titleLab = self:FindComponent("Title", UILabel)
    self.titleLab.text = ZhString.GeffenMagic_Season_Reward_Title
    self.rankLab = self:FindComponent("Rank", UILabel)
    self.rewardGrid = self:FindComponent("RewardGrid", UIGrid)
    self.myRankFlag = self:FindGO("MyRankFlag")
    self.rewardCtl = UIGridListCtrl.new(self.rewardGrid, PveDropItemCell, "PveDropItemCell")
    self.rewardCtl:AddEventListener(MouseEvent.MouseClick, self.OnClickRewardItem, self)
    self.redTip = self:FindGO("RedTip")
    self:AddCellClickEvent()
end

function PveGeffenMagicSeasonRewardCell:OnClickRewardItem(cellctl)
    local data = cellctl.data
    if data == PveDropItemCell.Empty then
        return
    end
    if not cellctl or cellctl == self.chooseReward then
        self:CancelChooseReward()
    else
        local stick = cellctl.icon
        if data then
            local function callback()
                self:CancelChooseReward()
            end

            local sdata = {
                itemdata = data,
                funcConfig = {},
                callback = callback,
                ignoreBounds = { cellctl.gameObject }
            }
            TipManager.Instance:ShowItemFloatTip(sdata, stick, NGUIUtil.AnchorSide.Left, { -200, 0 })
        end
        self.chooseReward = cellctl
    end
end

function PveGeffenMagicSeasonRewardCell:CancelChooseReward()
    self.chooseReward = nil
    self:ShowItemTip()
end

function PveGeffenMagicSeasonRewardCell:SetData(data)
    self.data = data
    self.hasReward = false
    if not data then
        return
    end
    local proxy = GeffenMagicWaveScoreProxy.Instance
    self.preRankPercent = proxy:GetPreRankPercent(data.index)
    self.rank = data.rank
    self.rankLab.text = string.format(ZhString.GeffenMagic_Season_Reward_Rank, self.preRankPercent,
        self.rank)
    self:SetReward(data.rewards)
    local myRankPercent = 0
    local hasRank = false
    if proxy:IsShowCurSeasonReward() then
        if proxy.rankPercent then
            local num = proxy.rankPercent / 10
            myRankPercent = num or 0
        else
            myRankPercent = 0
        end
        hasRank = proxy.hasRank
    elseif proxy.lastSeasonHasRank then
        if proxy.lastSeasonRankPercent then
            local num = proxy.lastSeasonRankPercent / 10
            myRankPercent = num or 0
        else
            myRankPercent = 0
        end
        hasRank = proxy.lastSeasonHasRank
    end
    local isMyRank = hasRank
        and 0 <= myRankPercent
        and self.preRankPercent <= myRankPercent
        and myRankPercent <= self.rank
    local myRankFlag = self.myRankFlag
    local SetActive = myRankFlag.SetActive
    local ok
    if isMyRank == true then
        ok = not proxy:IsShowCurSeasonReward()
    else
        ok = false
    end
    SetActive(myRankFlag, ok)
    self.parentWidget.alpha = (isMyRank or proxy:IsShowCurSeasonReward()) and 1 or 0.5
    local hasReward = proxy:LastSeasonHasReward()
    if not hasReward then
        self.hasReward = hasReward
        self.redTip:SetActive(self.hasReward)
        return
    end
    if proxy:IsShowCurSeasonReward() then
        hasReward = false
    else
        hasReward = isMyRank
    end
    self.hasReward = hasReward
    self.redTip:SetActive(self.hasReward)
end

function PveGeffenMagicSeasonRewardCell:SetReward(rewardId)
    local rewardList = {}
    local rewardTeamids = ItemUtil.GetRewardItemIdsByTeamId(rewardId)
    if not rewardTeamids then
        self.rewardCtl:ResetDatas(rewardList)
        return
    end
    for _, data in pairs(rewardTeamids) do
        local item = PveDropItemData.new("PveDropReward", data.id)
        item.num = data.num
        item:SetType(PveDropItemData.Type.E_Normal)
        table.insert(rewardList, item)
    end
    self.rewardCtl:ResetDatas(rewardList)
end
