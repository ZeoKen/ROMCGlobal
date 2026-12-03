-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Util/StringUtil.txt

StringUtil = {}
autoImport("support_unicode")

function StringUtil.utf8_tail(n, k)
    local u = ""
    local r = nil
    for i = 1, k do
        n, r = math.floor(n / 64), n % 64
        u = string.char(r + 128) .. u
    end
    return u, n
end

function StringUtil.to_utf8(a)
    local n, r, u = tonumber(a)
    if n < 128 then
        return string.char(n)
    end
    if n < 2048 then
        u, n = StringUtil.utf8_tail(n, 1)
        return string.char(n + 192) .. u
    end
    if n < 65536 then
        u, n = StringUtil.utf8_tail(n, 2)
        return string.char(n + 224) .. u
    end
    if n < 2097152 then
        u, n = StringUtil.utf8_tail(n, 3)
        return string.char(n + 240) .. u
    end
    if n < 67108864 then
        u, n = StringUtil.utf8_tail(n, 4)
        return string.char(n + 248) .. u
    end
    u, n = StringUtil.utf8_tail(n, 5)
    return string.char(n + 252) .. u
end

function StringUtil.sto_utf8(s)
    return string.gsub(s, "&#(%d+);", StringUtil.to_utf8)
end

local tab = {}

function StringUtil.getTextByIndex(str, startIndex, endIndex)
    if endIndex and endIndex < startIndex then
        printRed("error!startIndex can't bigger endIndex")
        return ""
    end
    TableUtility.ArrayClear(tab)
    for uchar in string.gmatch(str, "[%z\001-\127\194-\244][\128-\191]*") do
        tab[#tab + 1] = uchar
    end
    if endIndex and #tab < endIndex or not endIndex then
        endIndex = #tab
    end
    return table.concat(tab, "", startIndex, endIndex)
end

function StringUtil.getTextLen(str)
    if str == nil then
        redlog("str is nil")
        return 0
    end
    local lenInByte = #str
    local len = 0
    local i = 1
    local curByte = nil
    local byteCount = 1
    while i <= lenInByte do
        curByte = string.byte(str, i)
        if not (0 < curByte) or not (curByte <= 127) then
            if not (128 <= curByte) or not (curByte <= 223) then
                if not (224 <= curByte) or not (curByte <= 239) then
                    if 240 <= curByte and curByte <= 247 then
                        byteCount = 4
                    end
                else
                    byteCount = 3
                end
            else
                byteCount = 2
            end
        else
            byteCount = 1
        end
        i = i + byteCount
        len = len + 1
    end
    return len
end

function StringUtil.StringToCharArray(str, tempArray)
    if not tempArray then
        tempArray = {}
    end
    for uchar in string.gmatch(str, "[%z\001-\127\194-\244][\128-\191]*") do
        tempArray[#tempArray + 1] = uchar
    end
    return tempArray
end

function StringUtil.SubString(str, startIndex, length)
    local maxIndex = math.max(StringUtil.ChLength(str), startIndex + length - 1)
    return StringUtil.Sub(str, startIndex, maxIndex)
end

function StringUtil.Sub(str, startIndex, endIndex)
    local dropping = string.byte(str, endIndex + 1)
    if not dropping then
        return str
    end
    if not (128 <= dropping) or not (dropping < 192) then
        return string.sub(str, startIndex, endIndex)
    else
        return StringUtil.Sub(str, startIndex, endIndex - 1)
    end
end

function StringUtil.ChLength(str)
    return #string.gsub(str, "[\128-\255][\128-\255]", " ")
end

function StringUtil.AnalyzeDialogOptionConfig(str)
    local optionformat = "(%{([^%{%}]+)%,(%d+)%})"
    local result = {}
    for _, text, id in string.gmatch(str, optionformat) do
        local optionConfig = {}
        optionConfig.id = tonumber(id)
        optionConfig.text = text
        table.insert(result, optionConfig)
    end
    if #result == 0 then
        local optionConfig = {}
        optionConfig.text = str
        optionConfig.id = 0
        table.insert(result, optionConfig)
    end
    return result
end

function StringUtil.Split(str, delimiter)
    if str == nil or str == "" or delimiter == nil then
        return nil
    end
    local result = {}
    for match in (str .. delimiter):gmatch("(.-)" .. delimiter) do
        table.insert(result, match)
    end
    return result
end

function StringUtil.Json2Lua(str)
    local luaString = LuaUtils.JsonToLua(str)
    if nil == luaString then
        return
    end
    luaString = "return " .. luaString
    local luaFunc = loadstring(luaString)
    if nil == luaFunc or type(luaFunc) ~= "function" then
        return
    end
    local luaObject = luaFunc()
    return luaObject
end

function StringUtil.Lua2Json(tTable, nTabCnt)
    if not nTabCnt then
        nTabCnt = 0
    end
    local szJsonStr = "\n"
    assert(type(tTable) == "table", "tTable is not a table.")
    local szTab = ""
    for i = 1, nTabCnt do
        szTab = szTab .. "\t"
    end
    local szKeyType = nil
    for key, value in pairs(tTable) do
        if szKeyType == nil then
            szKeyType = type(key)
            if szKeyType ~= "string" and szKeyType ~= "number" then
                return nil
            end
        end
        if type(key) ~= szKeyType then
            return nil
        end
        szJsonStr = szJsonStr .. "\t" .. szTab
        if szKeyType == "string" then
            szJsonStr = szJsonStr .. string.format('"%s" = ', EscDecode(key))
        end
        if type(value) == "table" then
            szJsonStr = szJsonStr .. StringUtil.Lua2Json(value, nTabCnt + 1)
                .. [[,
]]
        else
            if type(value) == "string" then
                value = '"' .. EscDecode(value) .. '"'
            end
            szJsonStr = szJsonStr
                .. string.format([[%s,
]],
                    value)
        end
    end
    if szJsonStr == "\n" then
        szTab = ""
        szJsonStr = ""
    end
    if szKeyType == "string" then
        return "{" .. szJsonStr .. szTab .. "}"
    else
        return "[" .. szJsonStr .. szTab .. "]"
    end
end

tJson2Lua = { ["true"] = { value = true }, null = { value = nil }, ["false"] = { value = false } }
tStr2Esc = {
    ['\\"'] = '"',
    ["\\f"] = "\012",
    ["\\b"] = "\008",
    ["\\/"] = "/",
    ["\\\\"] = "\\",
    ["\\n"] = "\n",
    ["\\r"] = "\r",
    ["\\t"] = "\t"
}
tEsc2Str = {
    ['"'] = '\\"',
    ["\012"] = "\\f",
    ["\008"] = "\\b",
    ["/"] = "\\/",
    ["\n"] = "\\n",
    ["\r"] = "\\r",
    ["\t"] = "\\t"
}

function EscEncode(szString)
    for str, esc in pairs(tStr2Esc) do
        szString = string.gsub(szString, str, esc)
    end
    return szString
end

function EscDecode(szString)
    szString = string.gsub(szString, "\\", "\\\\")
    for esc, str in pairs(tEsc2Str) do
        szString = string.gsub(szString, esc, str)
    end
    return szString
end

function StringUtil.Chsize(char)
    if not char then
        return 0
    end
    if 240 < char then
        return 4
    end
    if 225 < char then
        return 3
    end
    return 192 < char and 2 or 1
end

function StringUtil.Utf8len(str)
    local len = 0
    local currentIndex = 1
    while currentIndex <= #str do
        local char = string.byte(str, currentIndex)
        currentIndex = currentIndex + StringUtil.Chsize(char)
        len = len + 1
    end
    return len
end

function StringUtil.Utf8sub(str, startChar, numChars)
    local startIndex = 1
    while 1 < startChar do
        local char = string.byte(str, startIndex)
        startIndex = startIndex + StringUtil.Chsize(char)
        startChar = startChar - 1
    end
    local currentIndex = startIndex
    while not (not (0 < numChars) or not (currentIndex <= #str)) do
        local char = string.byte(str, currentIndex)
        currentIndex = currentIndex + StringUtil.Chsize(char)
        numChars = numChars - 1
    end
    return str:sub(startIndex, currentIndex - 1)
end

function StringUtil.Replace(str, searchStr, replaceStr)
    local replaceStr2 = string.gsub(replaceStr, "%%", "%%%%")
    return string.gsub(str, searchStr, replaceStr2)
end

local ntf_tempArray = {}

function StringUtil.NumThousandFormat(num, deperator, showPoint)
    if not deperator then
        deperator = ","
    end
    local dir, dirSymbol = nil
    if num < 0 then
        dir = -1
        dirSymbol = "-"
    else
        dir = 1
        dirSymbol = ""
    end
    num = num * dir
    local point = nil
    num, point = math.modf(num)
    point = (not showPoint or not (0 < point)) and "" or string.format("%.2f", point):sub(2, 4)
    local result = ""
    if num == 0 then
        result = 0 .. point
        return result
    end
    while 1000 <= num do
        table.insert(ntf_tempArray, num % 1000)
        num = num // 1000
    end
    if 0 < num then
        table.insert(ntf_tempArray, num)
    end
    local len = #ntf_tempArray
    for i = #ntf_tempArray, 1, -1 do
        if i == len then
            result = ntf_tempArray[len]
        else
            result = string.format("%s%s%03d", result, deperator, ntf_tempArray[i])
        end
        ntf_tempArray[i] = nil
    end
    return dirSymbol .. result .. point
end

local RomansMap = {
    { 1000, "M" }, { 900, "CM" }, { 500, "D" }, { 400, "CD" }, { 100, "C" }, { 90, "XC" },
    { 50, "L" }, { 40, "XL" }, { 10, "X" }, { 9, "IX" }, { 5, "V" }, { 4, "IV" }, { 1, "I" }
}

function StringUtil.IntToRoman(num)
    if not num then
        return ""
    end
    local roman = ""
    local val, let = nil
    for _, v in ipairs(RomansMap) do
        val, let = v[1], v[2]
        while val <= num do
            num = num - val
            roman = roman .. let
        end
    end
    return roman
end

function StringUtil.FormatTime2TimeStamp(formatTime)
    local t = {}
    local ifs = string.split(formatTime, " ")
    local d1 = string.split(ifs[1], "-")
    t.year, t.month, t.day = tonumber(d1[1]), tonumber(d1[2]), tonumber(d1[3])
    local d2 = string.split(ifs[2], ":")
    t.hour, t.min, t.sec = tonumber(d2[1]), tonumber(d2[2]), tonumber(d2[3])
    return os.time(t)
end

local FormatTime2TimeStamp2_s = "(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)"
local FormatTime2TimeStamp2_t = {}

function StringUtil.FormatTime2TimeStamp2(formatTime)
    local year, month, day, hour, min, sec = formatTime:match(FormatTime2TimeStamp2_s)
    FormatTime2TimeStamp2_t.year = year
    FormatTime2TimeStamp2_t.month = month
    FormatTime2TimeStamp2_t.day = day
    FormatTime2TimeStamp2_t.hour = hour
    FormatTime2TimeStamp2_t.min = min
    FormatTime2TimeStamp2_t.sec = sec
    return os.time(FormatTime2TimeStamp2_t)
end

local _TimeFormat = "%d-%d-%d %d:%d:%d"

function StringUtil.FormatTimeStamp2NormalTimeStr(timeStamp)
    local t = os.date("*t", timeStamp)
    return string.format(_TimeFormat, t.year, t.month, t.day, t.hour, t.min, t.sec)
end

function StringUtil.IsEmpty(content)
    if not content or content == "" then
        return true
    else
        return
    end
end

function StringUtil.LastIndexOf(content, findStr)
    local found = content:reverse():find(findStr:reverse(), nil, true)
    return found and content:len() - findStr:len() - found + 2
end

function StringUtil.GetDateData(date)
    local p = "(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)"
    return date:match(p)
end

function StringUtil.GetDateDataEx(date)
    local p = "(%d+):(%d+):(%d+)"
    return date:match(p)
end

function StringUtil.ConvertFileSize(fileSize)
    if fileSize == nil then
        return 0
    end
    local size = fileSize / 1024
    local mb_size = 1024
    local gb_size = 1048576
    local tb_size = 1073741824
    if size < mb_size then
        return string.format("%.2f", size), "KB"
    end
    if mb_size <= size and size < gb_size then
        return string.format("%.2f", size / mb_size), "MB"
    end
    if not (gb_size <= size) or not (size < tb_size) then
        return string.format("%.2f", size / tb_size), "TB"
    else
        return string.format("%.2f", size / gb_size), "GB"
    end
end

function StringUtil.ConvertFileSizeString(fileSize)
    local result, suffix = StringUtil.ConvertFileSize(fileSize)
    return result .. suffix
end

function StringUtil.GetNumberInString(text)
    local start, over = string.find(text, "[0-9]+")
    if not start or not over then
        return
    else
        return tonumber(string.sub(text, start, over))
    end
end

function StringUtil.HasItemIdToClick(str)
    return not StringUtil.IsEmpty(str) and string.match(str, "%[/itemid%]") ~= nil
end

function StringUtil.AdaptItemIdClickUrl(str, colorStr)
    if StringUtil.IsEmpty(str) then
        return
    end
    if not colorStr then
        colorStr = "[0000FF]"
    end
    return string.gsub(str, "%[itemid%](.-)%[/itemid%]",
        function(str)
            local split = string.split(str, "+")
            local id = tonumber(split[1])
            if not id or not Table_Item[id] then
                return
            end
            local sb = LuaStringBuilder.CreateAsTable()
            sb:Append("[url=itemid=")
            sb:Append(id)
            if split[2] then
                sb:Append("+" .. split[2])
            end
            sb:Append("][u][c]")
            sb:Append(colorStr)
            if split[2] then
                sb:Append("+" .. split[2])
            end
            sb:Append(Table_Item[id].NameZh)
            sb:Append("[-][/c][/u][/url]")
            local s = sb:ToString()
            sb:Destroy()
            return s
        end)
end

function StringUtil.ParseItemsToClickUrl(rewards, colorStr)
    if not rewards then
        return
    end
    if not colorStr then
        colorStr = "[0000FF]"
    end
    local sb = LuaStringBuilder.CreateAsTable()
    sb:Append(ZhString.OptionalGiftRewardView_ChooseTip)
    for i = 1, #rewards do
        local itemid = rewards[i][1]
        if Table_Item[itemid] then
            sb:Append("[url=itemid=")
            sb:Append(itemid)
            sb:Append("][u][c]")
            sb:Append(colorStr)
            sb:Append(Table_Item[itemid].NameZh)
            sb:Append("[-][/c][/u][/url]")
            sb:Append("x" .. rewards[i][2])
            if i < #rewards then
                sb:Append(ZhString.ItemTip_ChAnd)
            end
        end
    end
    local s = sb:ToString()
    sb:Destroy()
    return s
end

function StringUtil.HasBufferIdToClick(str)
    return not StringUtil.IsEmpty(str) and string.match(str, "%[/enchantbuff%]") ~= nil
end

function StringUtil.GetEnchantBuffInlineDesc(bufferData, quenchper)
    if not bufferData then
        return ""
    end
    local buffName = bufferData.BuffName
    if not StringUtil.IsEmpty(buffName) then
        buffName = OverSea.LangManager.Instance():GetLangByKey(buffName)
    end
    local buffDesc = bufferData.BuffDesc
    if buffDesc ~= nil and ItemUtil and ItemUtil.GetBuffDesc then
        buffDesc = ItemUtil.GetBuffDesc(buffDesc, quenchper)
    end
    local sb = LuaStringBuilder.CreateAsTable()
    sb:Append(buffName or "")
    sb:Append(":")
    sb:Append(buffDesc or "")
    local s = sb:ToString()
    sb:Destroy()
    return s
end

function StringUtil.AdaptBuffIdClickUrl(str, colorStr)
    if StringUtil.IsEmpty(str) then
        return
    end
    if not colorStr then
        colorStr = "[0000FF]"
    end
    return string.gsub(str, "%[enchantbuff%](%d+)%[/enchantbuff%]",
        function(id)
            id = tonumber(id)
            local bufferData = Table_Buffer[id]
            local sb = LuaStringBuilder.CreateAsTable()
            sb:Append("[url=enchantbuff=")
            sb:Append(id)
            sb:Append("][u][c]")
            sb:Append(colorStr)
            sb:Append(ZhString.EnchantAttrUp_CombineAttr)
            sb:Append("[-][/c][/u][/url]")
            sb:Append(StringUtil.GetEnchantBuffInlineDesc(bufferData, 1))
            local s = sb:ToString()
            sb:Destroy()
            return s
        end)
end

function StringUtil.HasGotoModeToClick(str)
    return not StringUtil.IsEmpty(str) and string.match(str, "%[/gotomode%]") ~= nil
end

function StringUtil.AdaptGotoModeClickUrl(str, colorStr)
    str = OverSea.LangManager.Instance():GetLangByKey(str)
    if StringUtil.IsEmpty(str) then
        return
    end
    if not colorStr then
        colorStr = "[51DCFF]"
    end
    return string.gsub(str, "%[gotomode=(%d+),showicon=(%d+)%]([^%[]+)%[/gotomode%]",
        function(gotomode, showicon, content)
            gotomode = tonumber(gotomode)
            showicon = tonumber(showicon)
            if not gotomode then
                return
            end
            local sb = LuaStringBuilder.CreateAsTable()
            if showicon and 0 < showicon then
                sb:Append("{uiicon=tips_icon_11}")
            end
            sb:Append("[url=gotomode=")
            sb:Append(gotomode)
            sb:Append("][u][c]")
            sb:Append(colorStr)
            sb:Append(content or "")
            sb:Append("[-][/c][/u][/url]")
            local s = sb:ToString()
            sb:Destroy()
            return s
        end)
end

function StringUtil.CheckTextValidForDisplay(str)
    return CheckTextValidForDisplay(str)
end

function StringUtil.HasCharacter(str, label)
    local font = label.bitmapFont.dynamicFont
    for i = 1, #str do
        local code = string.byte(str, i)
        if not font:HasCharacter(code) then
            return false
        end
    end
    return true
end

function StringUtil.ValidatePhoneNumber(phone)
    return not (StringUtil.IsEmpty(phone) or not string.match(phone, "^%+?%d[%d%- ]*%d$"))
end

function StringUtil.ValidateEmail(email)
    return not (StringUtil.IsEmpty(email)
        or not string.match(email, "^[_%w%.%-]+@[%w%.%-]+%.[%a]+%.*%a*$"))
end

function StringUtil.ReplaceChars(str, pos, len, symbol)
    local result = ""
    local strLen = string.len(str)
    for i = 1, strLen do
        if not (pos <= i) or not (i <= pos + len - 1) then
            result = result .. string.sub(str, i, i)
        else
            result = result .. symbol
        end
    end
    return result
end

function StringUtil.ReplacePhoneOrEmail(str)
    local result = str
    if string.find(str, "@") then
        local pos = string.find(str, "@")
        if 2 < pos then
            result = StringUtil.ReplaceChars(str, 3, pos - 3, "*")
        end
    else
        result = StringUtil.ReplaceChars(str, 4, 4, "*")
    end
    return result
end

function StringUtil.AdaptItemPreviewClickUrl(str, colorStr)
    if StringUtil.IsEmpty(str) then
        return
    end
    if not colorStr then
        colorStr = "[0000FF]"
    end
    return string.gsub(str, "%[preview%](.-)%[/preview%]",
        function(des)
            local sb = LuaStringBuilder.CreateAsTable()
            sb:Append("[url=preview=")
            sb:Append("][u][c]")
            sb:Append(colorStr)
            sb:Append(des)
            sb:Append("[-][/c][/u][/url]")
            local s = sb:ToString()
            sb:Destroy()
            return s
        end)
end

function StringUtil.HasPreviewToClick(str)
    return not StringUtil.IsEmpty(str) and string.match(str, "%[/preview%]") ~= nil
end

function StringUtil.FormatMillionNumToStr(num)
    if num < 100000 then
        return tostring(num)
    else
        return string.format("%sM", string.format("%.2f", num / 10000))
    end
end
