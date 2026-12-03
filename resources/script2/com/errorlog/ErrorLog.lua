-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/ErrorLog/ErrorLog.txt

function errorLog(...)

end

function errorLogTest(...)

end

local function parseArgs(...)
    local args = { ... }
    if not (0 < #args) then
        return "No Error Info."
    end
    local str = ""
    for i = 1, #args do
        if str ~= "" then
            str = str .. "\t"
        end
        if type(args[i]) == "table" then
            str = str .. string.format("%s:<color=red>%s</color>", i, innerString(args[i]))
        else
            str = str .. string.format("%s:<color=red>%s</color>", i, tostring(args[i]))
        end
    end
    return str
end

function roerr(...)
    LogUtility.Error(parseArgs(...))
end

function rogoerr(go, ...)
    LogUtility.DebugError(go, parseArgs(...))
end
