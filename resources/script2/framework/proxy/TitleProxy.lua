-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/TitleProxy.txt

TitleProxy = class("TitleProxy", pm.Proxy)
TitleProxy.Instance = nil
TitleProxy.NAME = "TitleProxy"
autoImport("TitleData")
local TITLETYPE = {
    NONE = UserEvent_pb.ETITLE_TYPE_MIN,
    ADVENTURE = UserEvent_pb.ETITLE_TYPE_MANNUAL,
    NORMAL = UserEvent_pb.ETITLE_TYPE_ACHIEVEMENT,
    GROUP = UserEvent_pb.ETITLE_TYPE_ACHIEVEMENT_ORDER
}

local function CheckInvalid(appellationId)
    return false
end

function TitleProxy:ctor(proxyName, data)
    self.proxyName = proxyName or TitleProxy.NAME
    if TitleProxy.Instance == nil then
        TitleProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
end

local function ContainsValue(tab, value)
    if value == nil then
        return false
    end
    if not tab then
        return false
    end
    for k, v in pairs(tab) do
        if v == value then
            return k
        end
    end
    return false
end

function TitleProxy:_Test()
    local sb = LuaStringBuilder.new()
    for k, v in pairs(self.groupLevelTitleMap) do
        sb:Clear()
        for i = 1, #v.titleDatas do
            sb:Append(v.titleDatas[i].id)
            sb:Append("-")
            sb:Append(v.titleDatas[i].levelIndex)
            sb:Append(",")
        end
    end
end

function TitleProxy:_InitStaticData()
    self.titles = {}
    self.titleUnlockProps = {}
    self.allTitleConfig = {}
    self.groupLevelTitleMap = {}
    local data = nil
    for k, v in pairs(Table_Appellation) do
        if not CheckInvalid(v.id) then
            if v.GroupID == TITLETYPE.NORMAL then
                data = self:_CreateTitleData(TITLETYPE.NORMAL, v)
                if not data:bShouldHide() then
                    self.titles[#self.titles + 1] = data
                end
            elseif v.GroupID == TITLETYPE.GROUP and self.allTitleConfig[v.id] == nil then
                data = self:_CreateTitleData(TITLETYPE.GROUP, v)
                self:_RecursiveGetGroup(data, v)
            end
        end
    end
    self._inited = true
end

function TitleProxy:_CreateTitleData(type, v)
    local data = TitleData.new(type, v)
    self.allTitleConfig[v.id] = data
    return data
end

local groupID = 0

function TitleProxy:_RecursiveGetGroup(titleData)
    local group = titleData.groupData
    if group ~= nil then
        return group
    end
    do
        local postID = titleData.config.PostID
        if postID then
            local nextData = self.allTitleConfig[postID]
            if nextData == nil then
                nextData = self:_CreateTitleData(TITLETYPE.GROUP, Table_Appellation[postID])
            end
            titleData.groupData = self:_RecursiveGetGroup(nextData)
            group = titleData.groupData
        else
            group = TitleLevelGroupData.new(groupID)
            groupID = groupID + 1
            titleData.groupData = group
            self.groupLevelTitleMap[groupID] = group
        end
        group:AddTitle(titleData)
    end
    return group
end

function TitleProxy:SetServiceData(data)
    if not self._inited then
        self:_InitStaticData()
    end
    self.titlesChanged = true
    local titles = data
    for i = 1, #titles do
        local title = titles[i]
        if not CheckInvalid(title.id) then
            local titledata = self.allTitleConfig[title.id]
            local lastGroupLock = true
            if titledata and titledata.groupData then
                lastGroupLock = titledata.groupData.unlocked
            end
            if titledata and titledata:Unlock(true) then
                if titledata.titleType == TITLETYPE.NORMAL then
                    if titledata:bVisibilyAchievement() or titledata:bActivityHideLock() then
                        self.titles[#self.titles + 1] = titledata
                    end
                end
                local config = titledata.config
                for k, v in pairs(config.BaseProp) do
                    if self.titleUnlockProps[k] then
                        self.titleUnlockProps[k] = self.titleUnlockProps[k] + v
                    else
                        self.titleUnlockProps[k] = v
                    end
                end
            end
            if titledata and title.title_type == TITLETYPE.GROUP and not lastGroupLock then
                self.titles[#self.titles + 1] = titledata.groupData
            end
        end
    end
    for k, v in pairs(self.groupLevelTitleMap) do
        local unlockData = v.titleDatas[#v.titleDatas]
        if v.unlocked then
            local key = ContainsValue(self.titles, unlockData)
            if key then
                table.remove(self.titles, key)
            end
        elseif unlockData
            and not unlockData:bVisibilyAchievement()
            and not ContainsValue(self.titles, unlockData) then
            self.titles[#self.titles + 1] = unlockData
        end
    end
end

function TitleProxy:GetTitle()
    if self.titlesChanged then
        self.titlesChanged = false
        table.sort(self.titles,
            function(l, r)
                return self:SortTitle(l, r)
            end)
    end
    local data = {}
    for i = 1, #self.titles do
        if ItemUtil.CheckDateValidByItemId(self.titles[i]:GetActiveID()) then
            data[#data + 1] = self.titles[i]
        end
    end
    return data
end

function TitleProxy:bLowerTitleGroup(id)
    for k, v in pairs(self.groupLevelTitleMap) do
        for key, value in pairs(v.titleDatas) do
            if value.id == id and v.activeTitleData and id < v.activeTitleData.id then
                return v.activeTitleData
            end
        end
    end
    return nil
end

function TitleProxy:GetAllTitleProp()
    return self.titleUnlockProps
end

function TitleProxy:GetCurAchievementTitle()
    local id = Game.Myself.data:GetAchievementtitle()
    local title = self.allTitleConfig[id]
    return title and title.config.Name or ZhString.Charactor_NoTitleTip
end

function TitleProxy:SortTitle(left, right)
    if left == nil or right == nil then
        return false
    end
    local lSortID = left:GetSortID()
    local rSortID = right:GetSortID()
    local lActiveID = left:GetActiveID()
    local rActiveID = right:GetActiveID()
    local curTitle = Game.Myself.data:GetAchievementtitle()
    if lActiveID == curTitle or rActiveID == curTitle then
        return lActiveID == curTitle
    elseif not left.unlocked or not right.unlocked then
        if left.unlocked or right.unlocked then
            return left.unlocked
        end
        if left.unlocked ~= false or right.unlocked ~= false then
            return lSortID < rSortID
        else
            return lSortID < rSortID
        end
    else
        return lSortID < rSortID
    end
end

local titleData = {}

function TitleProxy:ChangeTitle(type, id)
    titleData.title_type = type
    titleData.id = id
    local charId = Game.Myself.data.id
    ServiceUserEventProxy.Instance:CallChangeTitle(titleData, charId)
end

function TitleProxy:GetPropStrByTitleId(id)
    local appellation = Table_Appellation[id]
    if not appellation then
        return
    end
    local BaseProp = appellation.BaseProp
    local str = ""
    for k, v in pairs(BaseProp) do
        local prop = Game.Config_PropName[k]
        if str == "" then
            str = str .. prop.RuneName .. " +" .. v
        else
            str = str .. "\n" .. prop.RuneName .. " +" .. v
        end
    end
    str = "[c][1F74BF]" .. str .. "[-][/c]"
    return str
end

function TitleProxy:GetPropsListByTitleId(id)
    local appellation = Table_Appellation[id]
    if not appellation then
        return
    end
    local baseProp = appellation.BaseProp
    local result = {}
    for k, v in pairs(baseProp) do
        if result[k] then
            result[k] = result[k] + v
        else
            result[k] = v
        end
    end
    return result
end
