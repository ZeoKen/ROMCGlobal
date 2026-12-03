-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/GvgDefenseData.txt

autoImport("GvGPerfectTimeInfo")
GvgDefenseData = class("GvgDefenseData")

function GvgDefenseData:ctor(data)
    self.cityid = data.cityid
    local staticData = GvgProxy.GetStrongHoldStaticData(self.cityid)
    if not staticData or StringUtil.IsEmpty(staticData.Name) then
        self.cityName = ""
    else
        self.cityName = OverSea.LangManager.Instance():GetLangByKey(staticData.Name)
    end
    self:Reset(data)
end

function GvgDefenseData:Reset(data)
    if nil ~= data.perfect then
        self.perfect = data.perfect
    end
    local timeInfo = GvGPerfectTimeInfo.new(data.perfect_time)
    self.pause = timeInfo.pause
    self.time = timeInfo.time
    GvgProxy.Instance:Debug("[NewGVG 本场公会战积分信息完美防守信息] 是否暂停 是否达成完美防守 时间 ",
        self.pause, self.perfect, os.date("%Y-%m-%d-%H-%M-%S", self.time))
end
