-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Stage/StageBagData.txt

autoImport("ItemData")
StageBagData = class("StageBagData")

function StageBagData:ctor(tab)
    self.items = {}
    self.tab = tab
    self.itemsMap = {}
    self.colors = {}
end

function StageBagData:initTabDatas()

end

function StageBagData:AddItem(itemid, itemdata)
    if itemdata ~= nil then
        self.itemsMap[itemid] = itemdata
        self.items[#self.items + 1] = itemdata
    end
end

function StageBagData:AddColor(id)
    if id then
        self.colors[#self.colors + 1] = id
    end
end

function StageBagData:GetItems(tabType)
    if tabType == nil then
        return
    end
    local tab = self.tabs[tabType]
    if tab == nil then
        return
    else
        return tab:GetItems()
    end
end

function StageBagData.CheckValid(staticData)
    if not staticData then
        return true
    end
    if StringUtil.IsEmpty(staticData.ValidDate) and StringUtil.IsEmpty(staticData.TFValidDate) then
        return true
    end
    local validDate = ""
    if EnvChannel.IsReleaseBranch() then
        validDate = staticData.ValidDate
    elseif EnvChannel.IsTFBranch() then
        validDate = staticData.TFValidDate
    end
    if StringUtil.IsEmpty(validDate) or not ServerTime.CurServerTime() then
        return true
    end
    local p = "(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)"
    local year, month, day, hour, min, sec = validDate:match(p)
    local startDate = os.time({
        day = day,
        month = month,
        year = year,
        hour = hour,
        min = min,
        sec = sec
    })
    local server = ServerTime.CurServerTime() / 1000
    return not (server < startDate)
end
