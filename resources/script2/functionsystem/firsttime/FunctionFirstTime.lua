-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/FirstTime/FunctionFirstTime.txt

FunctionFirstTime = class("FunctionFirstTime")
FunctionFirstTime.SkillOverFlow = 0
FunctionFirstTime.ExchangeCard = 1
FunctionFirstTime.ComposeCard = 2
FunctionFirstTime.Lottery = 4
FunctionFirstTime.LotteryEquip = 6
FunctionFirstTime.LotteryCard = 7
FunctionFirstTime.LotteryMagic = 8
FunctionFirstTime.SocialRecall = 9
FunctionFirstTime.DecomposeCard = 10
FunctionFirstTime.MountLottery = 12
FunctionFirstTime.LotteryMix = 13
FunctionFirstTime.LotteryCard_NEW = 14

function FunctionFirstTime.Me()
    if nil == FunctionFirstTime.me then
        FunctionFirstTime.me = FunctionFirstTime.new()
    end
    return FunctionFirstTime.me
end

function FunctionFirstTime:ctor()

end

function FunctionFirstTime:SyncServerRecord(firstTime)
    self.firstTime = firstTime
end

function FunctionFirstTime:IsFirstTime(flag)
    if not self.firstTime then
        errorLog("服务器没有同步来 首次机制的值")
        return false
    end
    return BitUtil.band(self.firstTime, flag) <= 0
end

function FunctionFirstTime:DoneFirstTime(flag)
    local newfirstTime = BitUtil.setbit(self.firstTime, flag)
    if newfirstTime ~= self.firstTime then
        self.firstTime = newfirstTime
        ServiceUserEventProxy.Instance:CallFirstActionUserEvent(newfirstTime)
    end
end
