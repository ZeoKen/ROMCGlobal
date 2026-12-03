-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/MsgParserProxy.txt

MsgParserProxy = class("MsgParserProxy", pm.Proxy)
MsgParserProxy.Instance = nil
MsgParserProxy.NAME = "MsgParserProxy"

function MsgParserProxy:ctor(proxyName, data)
    self.proxyName = proxyName or MsgParserProxy.NAME
    if MsgParserProxy.Instance == nil then
        MsgParserProxy.Instance = self
    end
    self:InitPatterns()
end

function MsgParserProxy:InitPatterns()
    self.myName = "%[PlayerName%]"
    self.upAdvLvCost = "%[UpAdvLvCost%]"
    self.itemPattern = "({item=(%d+)(,-)(%d-)})"
    self.npcPattern = "({npc=(%d+)(,-)(%d-)})"
    self.mapPattern = "({map=(%d+)})"
    self.questPattern = "({quest=(%d+)})"
    self.countDownPattern = "({countDown=(%d+)(,-)(%d-)})"
    self.iconPattern = "({(%w+)icon=(%w+)(_-)(%w-)})"
    self.singleIconPattern = "(%w+)=(%w+_*%w*)"
    self.ilItemPattern = "({ilitem=(%d+)(,-)(%x-)})"
    self.equipPosPattern = "({equippos=(%d+)(,-)(%d-)})"
    self.cardPattern = "({card=(%d+)(,-)(%d+)(,-)(%d+)})"
    self.msgHandler = { [24000] = self.OpenUserCenter }
end

function MsgParserProxy:ParseIlItemInfo(text, urlColor)
    return string.gsub(text, "{%g-}",
        function(s)
            local found, itemId, _, color = string.match(s, self.ilItemPattern)
            if not found or not itemId then
                return s
            end
            local itemConfig = Table_Item[tonumber(itemId)]
            if not itemConfig then
                return s
            end
            if urlColor then
                return string.format(ChatRoomProxy.ItemColorLabel, urlColor, "configitem;" .. itemId,
                    itemConfig.NameZh)
            end
            urlColor = (color == nil or color == "") and "1F74BF" or color
            return string.format(ChatRoomProxy.ItemColorLabel, urlColor, "configitem;" .. itemId,
                itemConfig.NameZh)
        end)
end

function MsgParserProxy:GetIconInfo(text)
    return string.match(text, self.singleIconPattern)
end

function MsgParserProxy:ReplaceIconInfo(text, replace)
    if not replace then
        replace = ""
    end
    return string.gsub(text, self.iconPattern, replace)
end

function MsgParserProxy:TryParse(text, ...)
    text = OverSea.LangManager.Instance():GetLangByKey(text)
    local isCollector = self:_HasCollectorFlag(...)
    local params = nil
    text, params = self:ParseMultiItemPattern(text, ...)
    local isError = nil
    text, isError = self:ReplaceDynamicParams(text, unpack(params))
    return self:DoParse(text, isCollector), isError
end

local CollectorFlag = "@collector"

function MsgParserProxy:_HasCollectorFlag(...)
    local args = { ... }
    if type(args[1]) == "table" then
        args = args[1]
    end
    for i = 1, #args do
        if args[i] == CollectorFlag then
            return true
        end
    end
    return false
end

local function GetMatchPatternTimes(text, pattern, index)
    local s, e = string.find(text, pattern, index)
    if e then
        return GetMatchPatternTimes(text, pattern, e) + 1
    else
        return 0
    end
end

function MsgParserProxy:ReplaceDynamicParams(text, ...)
    local textNum = GetMatchPatternTimes(text, "%%s+", 1)
    if ... == nil or textNum == 0 then
        return text
    end
    local argLength = select("#", ...)
    if argLength == textNum then
        return string.format(text, ...)
    end
    printRed(string.format("MsgParserProxy ReplaceDynamicParams : text = %s , textNum = %s , #arg = %s",
        tostring(text), tostring(textNum), tostring(argLength)))
    local argStr = {}
    local isError = nil
    for k, v in ipairs({ ... }) do
        table.insert(argStr, v)
    end
    if textNum < argLength then
        for i = argLength, textNum + 1, -1 do
            table.remove(argStr, i)
        end
    elseif argLength < textNum then
        for i = 1, textNum - argLength do
            table.insert(argStr, argLength + i, "(缺少参数)")
        end
        isError = true
    end
    return string.format(text, unpack(argStr)), isError
end

function MsgParserProxy:ParseMultiItemPattern(text, ...)
    local params = { ... }
    local i1, i2 = string.find(text, "{multiitemnum=%d}", 1, true)
    if not i1 or not i2 then
        return text, params
    end
    do
        local subStr = string.sub(text, 1, i1 - 1)
        if not StringUtil.IsEmpty(subStr) then
            local patternNum = GetMatchPatternTimes(subStr, "%%%l+", 1)
            local multiItemNumParam = tonumber(table.remove(params, patternNum + 1))
            text = string.gsub(text, "{ilitem=%%s}%*%%s",
                function(s)
                    local str = ""
                    for i = 1, multiItemNumParam do
                        str = str .. s
                        if i < multiItemNumParam then
                            str = str .. ","
                        end
                    end
                    return str
                end)
            text = string.gsub(text, "{multiitemnum=%%d}", "")
        end
    end
    return text, params
end

local str, id, split, num, replaceStr = nil

function MsgParserProxy:_ReplaceItemPattern(text, isCollector)
    str, id, split, num = string.match(text, self.itemPattern)
    if not str then
        return text
    end
    replaceStr = self:GetItemNameWithQuality(id, num, isCollector)
    if replaceStr == nil then
        return text
    end
    text = string.gsub(text, str, replaceStr)
    return self:_ReplaceItemPattern(text, isCollector)
end

function MsgParserProxy:_ReplaceNpcPattern(text)
    str, id, split, num = string.match(text, self.npcPattern)
    if not str then
        return text
    end
    replaceStr = self:GetNpcNameWithQuality(id, num)
    if replaceStr == nil then
        return text
    end
    text = string.gsub(text, str, replaceStr)
    return self:_ReplaceNpcPattern(text)
end

function MsgParserProxy:_ReplaceMapPattern(text)
    str, id = string.match(text, self.mapPattern)
    if not str then
        return text
    end
    replaceStr = self:GetMapName(id)
    if replaceStr == nil then
        return text
    end
    text = string.gsub(text, str, replaceStr)
    return self:_ReplaceMapPattern(text)
end

function MsgParserProxy:_ReplaceQuestPattern(text)
    str, id, split, num = string.match(text, self.questPattern)
    if not str then
        return text
    end
    replaceStr = self:GetQuestName(id)
    if replaceStr == nil then
        return text
    end
    text = string.gsub(text, str, replaceStr)
    return self:_ReplaceQuestPattern(text)
end

function MsgParserProxy:_ReplaceEquipPosPattern(text)
    str, id = string.match(text, self.equipPosPattern)
    if not str then
        return text
    end
    replaceStr = self:GetEquipPosStr(id, num)
    if replaceStr == nil then
        return text
    end
    text = string.gsub(text, str, replaceStr)
    return self:_ReplaceEquipPosPattern(text)
end

function MsgParserProxy:_ReplaceCardPattern(text, isCollector)
    local str, itemId, _, count, _, level = string.match(text, self.cardPattern)
    if not str then
        return text
    end
    replaceStr = self:GetCardNameWithQuality(itemId, count, level, isCollector)
    if replaceStr == nil then
        return text
    end
    text = string.gsub(text, str, replaceStr)
    return self:_ReplaceCardPattern(text, isCollector)
end

local _ReplaceItemPattern = MsgParserProxy._ReplaceItemPattern
local _ReplaceNpcPattern = MsgParserProxy._ReplaceNpcPattern
local _ReplaceMapPattern = MsgParserProxy._ReplaceMapPattern
local _ReplaceQuestPattern = MsgParserProxy._ReplaceQuestPattern
local _ReplaceEquipPosPattern = MsgParserProxy._ReplaceEquipPosPattern
local _ReplaceCardPattern = MsgParserProxy._ReplaceCardPattern

function MsgParserProxy:DoParse(text, isCollector)
    text = _ReplaceItemPattern(self, text, isCollector)
    text = _ReplaceNpcPattern(self, text)
    text = _ReplaceMapPattern(self, text)
    text = _ReplaceQuestPattern(self, text)
    text = _ReplaceEquipPosPattern(self, text)
    text = _ReplaceCardPattern(self, text, isCollector)
    text = StringUtil.Replace(text, self.myName, self:GetMyName())
    text = StringUtil.Replace(text, self.upAdvLvCost, self:GetUpAdvLvCostStr())
    return text
end

function MsgParserProxy:TryParseCountDown(text, isHideTime)
    local data = nil
    for str, time, split, num in string.gmatch(text, self.countDownPattern) do
        if isHideTime then
            text = string.gsub(text, str, "")
        else
            text = string.gsub(text, str, "%%s")
        end
        local tbl = { time = tonumber(time) }
        tbl.decimal = num ~= nil and tonumber(num) or 0
        tbl.isHideTime = isHideTime
        data = tbl
    end
    return text, data
end

function MsgParserProxy:GetQuestName(id)
    local data = QuestProxy.Instance:getStaticDataById(id)
    if data == nil then
        return nil
    else
        return data.Name
    end
end

function MsgParserProxy:GetMapName(id)
    local data = Table_Map[tonumber(id)]
    if data == nil then
        return nil
    else
        return data.NameZh
    end
end

function MsgParserProxy:GetCachedItemNameWithQuality(id)
    local data = Table_Item[tonumber(id)]
    if data == nil then
        return nil
    end
    if data.customColorName == nil then
        data.customColorName = ItemQualityColor[data.Quality] .. data.NameZh .. "[-]"
    end
    return data.customColorName
end

function MsgParserProxy:GetItemNameWithQuality(id, num, isCollector)
    local data = Table_Item[tonumber(id)]
    if data == nil then
        return nil
    end
    local nameStr = data.NameZh
    if isCollector then
        nameStr = nameStr .. ZhString.ItemData_CollectorCardSuffix
    end
    local numStr = ""
    if num ~= nil and num ~= "" then
        numStr = "×" .. num
    end
    if data.Quality == 1 then
        return ItemQualityColor[data.Quality] .. nameStr .. numStr .. "[-]"
    else
        return "[c]" .. ItemQualityColor[data.Quality] .. nameStr .. numStr .. "[-][/c]"
    end
end

function MsgParserProxy:GetNpcNameWithQuality(id, num)
    local data = Table_Npc[tonumber(id)]
    if data == nil then
        return nil
    end
    local numStr = ""
    if num ~= nil and num ~= "" then
        numStr = "×" .. num
    end
    return data.NameZh .. numStr
end

function MsgParserProxy:GetMyName()
    if self.myself == nil then
        self.myself = Game.Myself
    end
    if not self.myself or not self.myself.data then
        return "我"
    else
        return self.myself.data:GetName()
    end
end

function MsgParserProxy:GetUpAdvLvCostStr()
    local result = ""
    if self.myself == nil then
        self.myself = Game.Myself
    end
    if not self.myself then
        return result
    end
    do
        local nowAdvlv = AdventureDataProxy.Instance:getManualLevel()
        local cost = nowAdvlv
            and Table_AdventureLevel[nowAdvlv]
            and Table_AdventureLevel[nowAdvlv].Item
        if not cost then
            return result
        end
        local id = cost.id
        local num = cost.num
        if Table_Item[id] and num then
            result = num .. Table_Item[id].NameZh
        end
    end
    return result
end

function MsgParserProxy:GetEquipPosStr(id, num)
    local nameConfig = GameConfig.EquipPosName
    local str = nameConfig and nameConfig[tonumber(id)] or "?"
    return str
end

function MsgParserProxy:GetCardNameWithQuality(itemId, count, level, isCollector)
    local data = Table_Item[tonumber(itemId)]
    if data == nil then
        return nil
    end
    local countStr = ""
    if count ~= nil and count ~= "" then
        countStr = "×" .. count
    end
    local levelStr = ""
    if level ~= nil and level ~= "" and 0 < tonumber(level) then
        levelStr = "+" .. level
    end
    local nameStr = data.NameZh
    if isCollector then
        nameStr = nameStr .. ZhString.ItemData_CollectorCardSuffix
    end
    local quality = not StringUtil.IsEmpty(level) and 5 <= tonumber(level) and 5 or data.Quality
    if quality == 1 then
        return ItemQualityColor[quality] .. levelStr .. nameStr .. countStr .. "[-]"
    else
        return "[c]" .. ItemQualityColor[quality] .. levelStr .. nameStr .. countStr .. "[-][/c]"
    end
end

function MsgParserProxy:GetMsgHandler(id)
    return self.msgHandler[id]
end

function MsgParserProxy:OpenUserCenter()
    ((FunctionSecurity.Me())):TryDoRealNameCentify()
end
