-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Util/TableUtil.txt

TableUtil = {}

function TableUtil.FindKeyByValue(t, v)
    for key, value in pairs(t) do
        if v == value then
            return key
        end
    end
    return nil
end

function TableUtil:GetValue(t, func)
    for k, v in pairs(t) do
        local b = func(v)
        if b then
            return v
        end
    end
    return nil
end

function TableUtil.ArrayCopy(dest, src)
    for i = 1, #src do
        dest[i] = src[i]
    end
end

function TableUtil.HashToArray(hash, targetArray)
    if not targetArray then
        targetArray = {}
    end
    for k, v in pairs(hash) do
        targetArray[#targetArray + 1] = v
    end
    return targetArray
end

function TableUtil.EraseEndZero(num)
    local data1 = math.floor(num)
    local data2 = math.floor(num * 10) / 10
    if data2 == data1 then
        return data1
    else
        return num
    end
end

function TableUtil.InsertArray(dest, src)
    if type(dest) ~= "table" or not src then
        return dest
    end
    if type(src) == "table" then
        for i = 1, #src do
            table.insert(dest, src[i])
        end
    else
        table.insert(dest, src)
    end
    return dest
end

function TableUtil.HasValue(t, v)
    local key = TableUtil.FindKeyByValue(t, v)
    return key ~= nil
end

function TableUtil.IndexOf(tab, obj)
    for _, o in pairs(tab) do
        if o == obj then
            return _
        end
    end
    return 0
end

function TableUtil.ArrayIndexOf(tab, obj)
    for i = 1, #tab do
        if tab[i] == obj then
            return i
        end
    end
    return 0
end

function TableUtil.Remove(tab, obj)
    for _, o in pairs(tab) do
        if o == obj then
            table.remove(tab, _)
            return _
        end
    end
    return 0
end

function TableUtil:TableToStr(t)
    local s = ""
    if t == nil then
        return "nil" .. "\n"
    end
    for k, v in pairs(t) do
        if type(v) == "table" then
            s = s .. k .. "_" .. TableUtil:TableToStr(v)
        elseif v == nil then
            s = s .. k .. "_" .. "nil" .. "\n"
        else
            s = s .. k .. "_" .. tostring(v) .. "\n"
        end
    end
    return s
end

function TableUtil.Print(msg)
    MyLuaSrv.EnablePrint = true
    if MyLuaSrv.EnablePrint then
        local out = {}

        local function write(value)
            out[#out + 1] = value
        end

        TableUtil.innerPrint(write, msg)
        ROLogger.Log(table.concat(out))
    end
end

function TableUtil.innerPrint(write, t)
    if not MyLuaSrv.EnablePrint then
        return
    end
    do
        local print_r_cache = {}

        local function sub_print_r(t, indent)
            if t == nil then
                write(indent .. "*" .. "nil")
            elseif print_r_cache[tostring(t)] then
                write(indent .. "*" .. tostring(t))
            else
                print_r_cache[tostring(t)] = true
                if type(t) == "table" then
                    if t.ListFields == nil then
                        for pos, val in pairs(t) do
                            if type(pos) ~= "table" then
                                if type(val) == "table" then
                                    write(indent .. "[" .. pos .. "] => " .. tostring(t) .. " {"
                                        .. "\n")
                                    sub_print_r(val, indent .. string.rep("  ", string.len(pos) + 8))
                                    write(indent .. string.rep(" ", string.len(pos) + 6) .. "}"
                                        .. "\n")
                                elseif type(val) == "string" then
                                    write(indent .. "[" .. pos .. '] => "' .. val .. '"' .. "\n")
                                elseif type(val) ~= "function" then
                                    write(indent .. "[" .. pos .. "] => " .. tostring(val) .. "\n")
                                end
                            end
                        end
                    else
                        write(indent .. tostring(t) .. "\n")
                    end
                else
                    write(indent .. tostring(t) .. "\n")
                end
            end
        end

        if t == nil then
            write("nil" .. "\n")
        elseif type(t) == "table" then
            if t.ListFields == nil then
                write(tostring(t) .. " {" .. "\n")
                sub_print_r(t, "  ")
                write("}" .. "\n")
            else
                write(tostring(t) .. "\n")
            end
        else
            sub_print_r(t, "  " .. "\n")
        end
    end
end

function TableUtil.filter(func, tbl)
    local newtbl = {}
    for i, v in pairs(tbl) do
        if func(v) then
            newtbl[i] = v
        end
    end
    return newtbl
end

function TableUtil.deepcopy(tDest, tSrc)
    for key, value in pairs(tSrc) do
        if type(value) ~= "table" or value.spuer ~= nil then
            tDest[key] = value
        else
            tDest[key] = {}
            TableUtil.deepcopy(tDest[key], value)
        end
    end
end

function table.deepcopy(object)
    local lookup_table = {}

    local function _copy(object)
        if type(object) ~= "table" then
            return object
        end
        if lookup_table[object] then
            return lookup_table[object]
        end
        local new_table = {}
        lookup_table[object] = new_table
        for index, value in pairs(object) do
            new_table[_copy(index)] = _copy(value)
        end
        local mt = getmetatable(object)
        if mt then
            setmetatable(new_table, mt)
        end
        return new_table
    end

    return _copy(object)
end

function TableUtil.split(szFullString, szSeparator)
    local nFindStartIndex = 1
    local nSplitIndex = 1
    local nSplitArray = {}
    while true do
        local nFindLastIndex = string.find(szFullString, szSeparator, nFindStartIndex)
        if not nFindLastIndex then
            break
        end
        nSplitArray[nSplitIndex] = string.sub(szFullString, nFindStartIndex, nFindLastIndex - 1)
        nFindStartIndex = nFindLastIndex + string.len(szSeparator)
        nSplitIndex = nSplitIndex + 1
    end
    nSplitArray[nSplitIndex] = string.sub(szFullString, nFindStartIndex, string.len(szFullString))
    return nSplitArray
end

function TableUtil.Array2RowArray(array, row, row_array)
    if not array or not row or row <= 1 then
        return
    end
    if not row_array then
        row_array = {}
    end
    for i = 1, #array do
        local divisor = math.floor(i / row)
        local remainder = i % row
        local _row = remainder == 0 and divisor or divisor + 1
        local row_data = row_array[_row]
        if not row_data then
            row_data = {}
            row_array[_row] = row_data
        end
        row_data[#row_data + 1] = array[i]
    end
    return row_array
end

function innerString(root)
    if type(root) == "table" then
        local cache = { [root] = "." }

        local function _dump(t, space, name)
            local temp = {}
            for k, v in pairs(t) do
                local key = tostring(k)
                if cache[v] then
                    local tempStr = string.format("[%s]=> %s", key, cache[v])
                    table.insert(temp, tempStr)
                elseif type(v) == "table" then
                    local new_key = name .. "." .. key
                    cache[v] = new_key
                    local space2 = space .. string.rep(" ", #key + 5)
                    local tableStr = _dump(v, space2, new_key)
                    local tempStr = string.format([[[%s]=>
%s%s]],
                        key, space2, tableStr)
                    table.insert(temp, tempStr)
                else
                    local tempStr = string.format("[%s]=> %s", key, tostring(v))
                    table.insert(temp, tempStr)
                end
            end
            return string.format("%s", table.concat(temp, "\n" .. space))
        end

        return _dump(root, "", "Table")
    else
        return tostring(root)
    end
end

function printData(key, data)
    if not MyLuaSrv.EnablePrint then
        return
    end
    if not data then
        data = key
    end
    print(innerString(data))
    LogUtility.Info(innerString(data))
end

function printOrange(data, ...)
    helpPrint(data, "orange", ...)
end

function printRed(data, ...)
    helpPrint(data, "red", ...)
end

function printGreen(data, ...)
    helpPrint(data, "green", ...)
end

function helpPrint(data, color, ...)
    printByColor(data, color)
    local parama = { ... }
    for i = 1, #parama do
        printByColor(parama[i], color)
    end
end

function printByColor(data, color)
    local dataStr = ""
    if type(data) == "table" then
        dataStr = innerString(data)
    else
        dataStr = tostring(data)
    end
    dataStr = string.format("<color=%s>%s</color>", color, dataStr)
    print(dataStr)
end

function TableUtil.unserialize(lua)
    local t = type(lua)
    if t == "nil" or lua == "" then
        return nil
    end
    if t == "number" or t == "string" or t == "boolean" then
        lua = tostring(lua)
    else
        error("can not unserialize a " .. t .. " type.")
    end
    lua = "return " .. lua
    local func = loadstring(lua)
    if func == nil then
        return nil
    else
        return func()
    end
end

function TableUtil.Array2Vector3(array)
    return LuaVector3(array[1] or 0, array[2] or 0, array[3] or 0)
end

function math.clamp(num, min, max)
    if num < min then
        num = min
    elseif max < num then
        num = max
    end
    return num
end

function math.clamp01(value)
    if value < 0 then
        return 0
    end
    return 1 < value and 1 or value
end

function math.randomFloat(min, max)
    return math.random() * (max - min) + min
end

function math.lerp(a, b, t)
    return a + (b - a) * math.clamp01(t)
end

function TableUtil.ToStringEx(value)
    if type(value) == "table" then
        return TableUtil.TableToStrEx(value)
    end
    if type(value) == "string" then
        return "'" .. value .. "'"
    else
        return tostring(value)
    end
end

function TableUtil.TableToStrEx(t)
    if t == nil then
        return ""
    end
    local retstr = "{"
    local i = 1
    for key, value in pairs(t) do
        local signal = ","
        if i == 1 then
            signal = ""
        end
        if key == i then
            retstr = retstr .. signal .. TableUtil.ToStringEx(value)
        elseif type(key) == "number" or type(key) == "string" then
            retstr = retstr .. signal .. "[" .. TableUtil.ToStringEx(key) .. "]="
                .. TableUtil.ToStringEx(value)
        elseif type(key) == "userdata" then
            retstr = retstr .. signal .. "*s" .. TableUtil.TableToStrEx(getmetatable(key)) .. "*e"
                .. "=" .. TableUtil.ToStringEx(value)
        else
            retstr = retstr .. signal .. key .. "=" .. TableUtil.ToStringEx(value)
        end
        i = i + 1
    end
    retstr = retstr .. "}"
    return retstr
end

function TableUtil.TableIsEmpty(t)
    return _G.next(t) == nil
end

function math.round(value)
    return math.floor(value + 0.5)
end

function print(...)

end
