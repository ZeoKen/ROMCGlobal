-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/SweepTicketUtil.txt

SweepTicketUtil = class("SweepTicketUtil")
local _PackageCheck = { 1, 8 }

function SweepTicketUtil.HasSweepTicket()
    local ticket_config = GameConfig.Pve.SweepTicket
    if not ticket_config then
        return false
    end
    local ticket_id = ticket_config.id
    if not ticket_id then
        return false
    end
    local own_count = BagProxy.Instance:GetItemNumByStaticID(ticket_id, _PackageCheck)
    return 0 < own_count
end

function SweepTicketUtil.GetSweepTicketDiscountTime()
    local ticket_config = GameConfig.Pve.SweepTicket
    if not ticket_config then
        return 0
    end
    local ticket_id = ticket_config.id
    local discount_time = ticket_config.time
    if not ticket_id or not discount_time then
        return 0
    end
    local own_count = BagProxy.Instance:GetItemNumByStaticID(ticket_id, _PackageCheck)
    return own_count * discount_time
end

function SweepTicketUtil.GetSweepTicketConfig()
    return GameConfig.Pve.SweepTicket
end

function SweepTicketUtil.GetSweepTicketCount()
    local ticket_config = SweepTicketUtil.GetSweepTicketConfig()
    if not ticket_config then
        return 0
    end
    local ticket_id = ticket_config.id
    if ticket_id then
        return BagProxy.Instance:GetItemNumByStaticID(ticket_id, _PackageCheck)
    else
        return 0
    end
end

function SweepTicketUtil.CalculateRequiredTicketCount(requiredTime)
    local ticket_config = SweepTicketUtil.GetSweepTicketConfig()
    if not ticket_config then
        return 0
    end
    local ticket_time = ticket_config.time
    if not ticket_time or ticket_time <= 0 then
        return 0
    else
        return math.floor(requiredTime / ticket_time)
    end
end

function SweepTicketUtil.CheckSweepTimeSufficient(requiredTime)
    local ticket_discount_time = SweepTicketUtil.GetSweepTicketDiscountTime()
    local play_time = BattleTimeDataProxy.Instance:GetLeftTime(BattleTimeDataProxy.ETime.PLAY, true)
        or 0
    local battle_time = 0
    if not ISNoviceServerType then
        local leftTime = BattleTimeDataProxy.Instance:GetLeftTime(BattleTimeDataProxy.ETime.BATTLE,
            true)
        battle_time = leftTime or 0
    end
    return requiredTime <= ticket_discount_time + play_time + battle_time
end

function SweepTicketUtil.CheckSweepTicketValid(costTime, isFree, checkSweepValidFunc)
    if isFree then
        return false
    end
    if not costTime or costTime <= 0 then
        return false
    end
    if not SweepTicketUtil.HasSweepTicket() then
        return false
    end
    if not checkSweepValidFunc or checkSweepValidFunc(true, true) then
        return SweepTicketUtil.CheckSweepTimeSufficient(costTime)
    else
        return false
    end
end

function SweepTicketUtil.HandleSweepTicketSweep(costTime, showConfirmFunc, showOverflowFunc)
    local requiredTime = costTime
    local required_ticket_count = SweepTicketUtil.CalculateRequiredTicketCount(requiredTime)
    local own_ticket_count = SweepTicketUtil.GetSweepTicketCount()
    local use_ticket_count = math.min(required_ticket_count, own_ticket_count)
    local remaining_time = requiredTime - use_ticket_count
        * SweepTicketUtil.GetSweepTicketConfig().time
    local play_time = BattleTimeDataProxy.Instance:GetLeftTime(BattleTimeDataProxy.ETime.PLAY, true)
        or 0
    local battle_time = 0
    if not ISNoviceServerType then
        local leftTime = BattleTimeDataProxy.Instance:GetLeftTime(BattleTimeDataProxy.ETime.BATTLE,
            true)
        battle_time = leftTime or 0
    end
    if remaining_time <= 0 then
        showConfirmFunc(use_ticket_count, requiredTime, true)
    elseif remaining_time <= play_time + battle_time then
        showConfirmFunc(use_ticket_count, requiredTime, false)
    elseif use_ticket_count < own_ticket_count then
        use_ticket_count = use_ticket_count + 1
        showOverflowFunc(use_ticket_count, requiredTime)
    else
        MsgManager.ShowMsgByID(43115)
    end
end

function SweepTicketUtil.ShowSweepTicketConfirm(ticketCount, requiredTime, noTimeCost, doSweepFunc)
    local actualRequiredTime = ticketCount * SweepTicketUtil.GetSweepTicketConfig().time
    MsgManager.ConfirmMsgByID(43640,
        function()
            doSweepFunc(true)
        end,
        function()
            doSweepFunc(false)
        end,
        nil, ticketCount, actualRequiredTime // 60)
end

function SweepTicketUtil.ShowSweepTicketOverflowConfirm(ticketCount, requiredTime, doSweepFunc)
    local overflowTime = ticketCount * SweepTicketUtil.GetSweepTicketConfig().time - requiredTime
    MsgManager.ConfirmMsgByID(43643,
        function()
            doSweepFunc(true)
        end,
        nil, nil, ticketCount, requiredTime // 60, overflowTime // 60)
end
