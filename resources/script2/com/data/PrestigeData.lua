-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/PrestigeData.txt

PrestigeData = class("PrestigeData")

function PrestigeData:ctor(staticData)
    if staticData then
        self.campid = staticData.id
        self.staticData = staticData
        self.levelExpMap = {}
        self.level = 1
        self.exp = 0
        self.maxLevel = 0
        self.giftItems = {}
        self.display = {}
    end
end

function PrestigeData:UpdateData(serverdata)
    self.level = serverdata.level
    self.exp = serverdata.exp
    self:ParseDisplayData()
end

function PrestigeData:SetLevelExpStaticData(level, staticData)
    self.levelExpMap[level] = staticData
    if self.maxLevel < level then
        self.maxLevel = level
    end
end

function PrestigeData:IsGraduate()
    if self.maxLevel < 1 then
        LogUtility.Error(string.format("id:%s have no prestige level data!", tostring(self.campid)))
        return false
    end
    return self.level >= self.maxLevel
end

function PrestigeData:GetMaxExpToNextLevel()
    local expData = self.levelExpMap[self.level + 1]
    return expData and expData.NeedPre or 1
end

function PrestigeData:SetGiftItems(itemid, value)
    if not self.giftItems then
        return
    end
    if not self.giftItems[itemid] then
        self.giftItems[itemid] = {}
    end
    self.giftItems[itemid] = value
end

function PrestigeData:GetGiftItems()
    return self.giftItems
end

function PrestigeData:GetCurrentLevelExpData()
    if self.level then
        return self.levelExpMap[self.level]
    else
        return
    end
end

function PrestigeData:GetNextLevelExpData()
    if not self.level then
        return
    end
    if self.maxLevel <= self.level then
        return self.levelExpMap[self.maxLevel]
    else
        return self.levelExpMap[self.level + 1]
    end
end

local menuid = nil

function PrestigeData:CheckCampOpen()
    if not self.staticData then
        return false
    end
    menuid = self.staticData.MenuID
    return not (not menuid or not FunctionUnLockFunc.Me():CheckCanOpen(menuid))
end

function PrestigeData:ParseDisplayData()
    if not self.levelExpMap then
        return
    end
    for kLevel, vStaticData in pairs(self.levelExpMap) do
        if vStaticData.NPCDisplay then
            if not self.display[kLevel] then
                self.display[kLevel] = {}
            end
            local display = vStaticData.NPCDisplay
            local dLen = #display
            for i = 1, dLen do
                local npcid = display[i].npcid
                if npcid then
                    if not self.display[kLevel][npcid] then
                        self.display[kLevel][npcid] = {}
                    end
                    local entry = {}
                    entry.emoji = display[i].emoji
                    entry.actionname = Table_ActionAnime[display[i].actionname]
                        and Table_ActionAnime[display[i].actionname].Name
                    entry.dialog = display[i].PreDialog
                    self.display[kLevel][npcid] = entry
                end
            end
        end
    end
end

function PrestigeData:GetCurrentDisplayByNPC(npcid)
    local level = self.level
    if not level then
        return level
    end
    return self.display[self.level] and self.display[self.level][npcid]
end
