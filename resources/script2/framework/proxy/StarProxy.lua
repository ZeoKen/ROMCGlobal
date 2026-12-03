-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/StarProxy.txt

autoImport("LoveLetterData")
StarProxy = class("StarProxy", pm.Proxy)
StarProxy.Instance = nil
StarProxy.NAME = "StarProxy"
local TYPE = LoveLetterData.Type
local FROMTYPE = LoveLetterData.FromType
local panelConfig = {
    [TYPE.Valentine] = PanelConfig.ValentineView,
    [TYPE.Star] = PanelConfig.StarView,
    [TYPE.Christmas] = PanelConfig.ChristmasView,
    [TYPE.SpringActivity] = PanelConfig.SpringActivityView,
    [TYPE.Lottery] = PanelConfig.LotteryGiftView,
    [TYPE.WeddingDress] = PanelConfig.WeddingDressView,
    [TYPE.IOS] = PanelConfig.ValentineView
}

function StarProxy:ctor(proxyName, data)
    self.proxyName = proxyName or StarProxy.NAME
    if StarProxy.Instance == nil then
        StarProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function StarProxy:Init()
    self.info = {}
end

function StarProxy:RecvLoveLetterNtf(servicedata)
    local data = LoveLetterData.new(servicedata)
    TableUtility.ArrayPushBack(self.info, data)
    local frontType
    if not (1 < #self.info) or frontType ~= FROMTYPE.Server then
        self:JumpPanel(data.type)
        return
    else
        return
    end
end

function StarProxy:GetFrontData()
    if 0 < #self.info then
        return self.info[1]
    else
        return nil
    end
end

function StarProxy:ShowNext()
    local lastType = nil
    if 0 < #self.info then
        lastType = self.info[1].type
        table.remove(self.info, 1)
    end
    local front = self:GetFrontData()
    if not front then
        return true
    end
    if front.type == lastType then
        return false
    end
    self:JumpPanel(front.type)
    return true
end

function StarProxy:JumpPanel(datatype)
    local panel = panelConfig[datatype]
    if panel ~= nil then
        self:sendNotification(UIEvent.JumpPanel, { view = panel })
    end
end

function StarProxy:CheckShareOpen()
    local socialShareConfig = AppBundleConfig.GetSocialShareInfo()
    return socialShareConfig ~= nil
end

function StarProxy:GetPanelConfig(type)
    return panelConfig[type]
end

function StarProxy:CacheData(data, target)
    self.itemData = data
    self.pTarget = target
end

function StarProxy:GetCachedTarget()
    return self.pTarget
end

function StarProxy:RecvCheckRelationUserCmd(data)
    if not data.ret then
        return
    end
    do
        local sdata = self.itemData and self.itemData.staticData
        if sdata.UseMode == nil then
            FunctionItemFunc.DoUseItem(self.itemData, self.pTarget)
        else
            FuncShortCutFunc.Me():CallByID(sdata.UseMode, data.id)
        end
    end
end
