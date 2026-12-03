-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Guild/SimpleGuildData.txt

SimpleGuildData = reusableClass("SimpleGuildData")
SimpleGuildData.PoolSize = 50

function SimpleGuildData:SetData(data)
    self.id = data[1]
    self.name = data[2]
    self.job = data[4]
    if data[5] ~= nil then
        self.mercenaryName = OverSea.LangManager.Instance():GetLangByKey(data[5])
    end
    self.jobName = not StringUtil.IsEmpty(self.job)
        and OverSea.LangManager.Instance():GetLangByKey(self.job)
        or ""
    local iconId = data[3]
    if iconId == "" then
        iconId = "1"
    end
    if iconId then
        local sps = string.split(iconId, "_")
        iconId = sps[1]
        local cfgIconId = tonumber(iconId)
        if sps[2] then
            self.customIconUpTime = tonumber(sps[2])
            self.picType = sps[3]
            if self.customIconUpTime then
                self.customIconIndex = cfgIconId
            end
            self.icon = nil
        else
            local iconCfg = cfgIconId and Table_Guild_Icon[cfgIconId]
            self.icon = iconCfg and iconCfg.Icon or iconId
            self.customIconIndex = nil
            self.customIconUpTime = nil
            self.picType = nil
        end
    else
        self.icon = nil
        self.customIconIndex = nil
        self.customIconUpTime = nil
        self.picType = nil
    end
end

function SimpleGuildData:DoConstruct(asArray)
    self.id = nil
    self.name = nil
    self.icon = nil
    self.job = nil
    self.jobName = nil
    self.mercenaryName = nil
    self.customIconIndex = nil
    self.customIconUpTime = nil
    self.picType = nil
end

function SimpleGuildData:DoDeconstruct(asArray)

end
