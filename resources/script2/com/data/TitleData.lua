-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/TitleData.txt

TitleData = class("TitleData")

function TitleData:ctor(type, config)
    self.titleType = type
    self.id = config.id
    self.config = config
    self.groupData = nil
    self.unlocked = false
    self:GetRelatedID()
end

function TitleData:SetGroupData(groupData)
    self.groupData = groupData
end

function TitleData:SetLevelIndex(levelIndex)
    self.levelIndex = levelIndex
end

function TitleData:Unlock(value)
    if value and self.groupData then
        self.groupData:ActiveTitle(self)
    end
    if self.unlocked == value then
        return false
    end
    self.unlocked = value
    return true
end

function TitleData:GetActiveID()
    return self.id
end

function TitleData:GetSortID()
    return self.config.TitleSort
end

function TitleData:bVisibilyAchievement()
    local data = Game.Config_TitleAchievemnet[self.id]
    return not (not data or not data.Visibility or data.Visibility ~= 1)
end

function TitleData:bActivityHideLock()
    local config = Table_Appellation[self.id]
    return not (not config or not config.HideLock or config.HideLock ~= 1)
end

function TitleData:bShouldHide()
    if self:bActivityHideLock() and not self.unlocked then
        return true
    end
    return not (not self:bVisibilyAchievement() or self.unlocked)
end

function TitleData:GetAchievemnetIDByTitle()
    local data = Game.Config_TitleAchievemnet[self.id]
    if data then
        return data.id
    else
        return 0
    end
end

function TitleData:GetRelatedID()
    local previewTitles = {}
    local id = self.id
    local previewNotFount = false
    while not previewNotFount do
        local previewFound = false
        for k, v in pairs(Table_Appellation) do
            if v.PostID == id then
                previewFound = true
                id = v.id
                table.insert(previewTitles, v.id)
            end
        end
        if not previewFound then
            previewNotFount = true
        end
    end
    if previewTitles and 0 < #previewTitles then
        self.previewTitles = previewTitles
    end
end

TitleLevelGroupData = class("TitleLevelGroupData", TitleData)

function TitleLevelGroupData:ctor(id)
    self.id = id
    self.titleDatas = {}
    self.activeTitleData = nil
    self.unlocked = false
end

function TitleLevelGroupData:ActiveTitle(titleData)
    if self.activeTitleData == nil or self.activeTitleData.levelIndex > titleData.levelIndex then
        self.activeTitleData = titleData
    end
    self.unlocked = true
end

function TitleLevelGroupData:AddTitle(titleData)
    local index = #self.titleDatas + 1
    self.titleDatas[index] = titleData
    titleData:SetLevelIndex(index)
end

function TitleLevelGroupData:GetSortID()
    return self.activeTitleData.config.TitleSort
end

function TitleLevelGroupData:GetActiveID()
    return self.activeTitleData.id
end

function TitleLevelGroupData:GetAchievemnetIDByTitle()
    local data = Game.Config_TitleAchievemnet[self.activeTitleData.id]
    if data then
        return data.id
    else
        return 0
    end
end

function TitleLevelGroupData:bVisibilyAchievement()
    local data = Game.Config_TitleAchievemnet[self.activeTitleData.id]
    return not (not data or not data.Visibility or data.Visibility ~= 1)
end

function TitleLevelGroupData:bActivityHideLock()
    local config = Table_Appellation[self.activeTitleData.id]
    return not (not config or not config.HideLock or config.HideLock ~= 1)
end

function TitleLevelGroupData:bShouldHide()
    if self:bActivityHideLock() and not self.unlocked then
        return true
    end
    return not (not self:bVisibilyAchievement() or self.unlocked)
end
