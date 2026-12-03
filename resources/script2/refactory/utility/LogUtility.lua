-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Utility/LogUtility.txt

LogUtility = class("LogUtility")

function LogUtility.SetEnable(enable)
    LogUtility.enable = enable
    ROLogger.enable = enable
end

function LogUtility.IsEnable()
    return LogUtility.enable
end

function LogUtility.SetTraceEnable(enable)
    LogUtility.traceEnable = enable
end

function LogUtility.IsTraceEnable()
    return LogUtility.traceEnable
end

function LogUtility.ToString(v)
    if LogUtility.enable then
        return tostring(v)
    else
        return "ToString not enable"
    end
end

function LogUtility.StringFormat(fmt, ...)
    if LogUtility.enable then
        return String.Format(fmt, ...)
    else
        return "StringFormat not enable"
    end
end

function LogUtility.FormatSize_KB(size)
    return LogUtility.FormatSize(size * 1024)
end

function LogUtility.FormatSize(size)
    if size < 1024 then
        return LogUtility.StringFormat("{0}B", size)
    end
    if size < 1048576 then
        return LogUtility.StringFormat("{0:F2}KB", size / 1024)
    end
    if size < 1073741824 then
        return LogUtility.StringFormat("{0:F3}MB", size / 1048576)
    else
        return LogUtility.StringFormat("{0:F4}GB", size / 1073741824)
    end
end

function LogUtility.Info(msg)
    if not LogUtility.enable then
        return
    end
    if LogUtility.traceEnable then
        msg = String.Format([[{0}
{1}]],
            msg, debug.traceback())
    end
    ROLogger.Log(msg)
end

function LogUtility.Warning(msg)
    if not LogUtility.enable then
        return
    end
    if LogUtility.traceEnable then
        msg = String.Format([[{0}
{1}]],
            msg, debug.traceback())
    end
    ROLogger.LogWarning(msg)
end

function LogUtility.Error(msg)
    if not LogUtility.enable then
        return
    end
    if LogUtility.traceEnable then
        msg = String.Format([[{0}
{1}]],
            msg, debug.traceback())
    end
    ROLogger.LogError(msg)
end

function LogUtility.InfoFormat(fmt, ...)
    if not LogUtility.enable then
        return
    end
    local msg = String.Format(fmt, ...)
    if LogUtility.traceEnable then
        msg = String.Format([[{0}
{1}]],
            msg, debug.traceback())
    end
    ROLogger.Log(msg)
end

function LogUtility.WarningFormat(fmt, ...)
    if not LogUtility.enable then
        return
    end
    local msg = String.Format(fmt, ...)
    if LogUtility.traceEnable then
        msg = String.Format([[{0}
{1}]],
            msg, debug.traceback())
    end
    ROLogger.LogWarning(msg)
end

function LogUtility.ErrorFormat(fmt, ...)
    if not LogUtility.enable then
        return
    end
    local msg = String.Format(fmt, ...)
    if LogUtility.traceEnable then
        msg = String.Format([[{0}
{1}]],
            msg, debug.traceback())
    end
    ROLogger.LogError(msg)
end

function LogUtility.DebugInfo(obj, msg)
    if not LogUtility.enable then
        return
    end
    if LogUtility.traceEnable then
        msg = String.Format([[{0}
{1}]],
            msg, debug.traceback())
    end
    ROLogger.Log(msg, obj)
end

function LogUtility.DebugWarning(obj, msg)
    if not LogUtility.enable then
        return
    end
    if LogUtility.traceEnable then
        msg = String.Format([[{0}
{1}]],
            msg, debug.traceback())
    end
    ROLogger.LogWarning(msg, obj)
end

function LogUtility.DebugError(obj, msg)
    if not LogUtility.enable then
        return
    end
    if LogUtility.traceEnable then
        msg = String.Format([[{0}
{1}]],
            msg, debug.traceback())
    end
    ROLogger.LogError(msg, obj)
end

function LogUtility.DebugInfoFormat(obj, fmt, ...)
    if not LogUtility.enable then
        return
    end
    local msg = String.Format(fmt, ...)
    if LogUtility.traceEnable then
        msg = String.Format([[{0}
{1}]],
            msg, debug.traceback())
    end
    ROLogger.Log(msg, obj)
end

function LogUtility.DebugWarningFormat(obj, fmt, ...)
    if not LogUtility.enable then
        return
    end
    local msg = String.Format(fmt, ...)
    if LogUtility.traceEnable then
        msg = String.Format([[{0}
{1}]],
            msg, debug.traceback())
    end
    ROLogger.LogWarning(msg, obj)
end

function LogUtility.DebugErrorFormat(obj, fmt, ...)
    if not LogUtility.enable then
        return
    end
    local msg = String.Format(fmt, ...)
    if LogUtility.traceEnable then
        msg = String.Format([[{0}
{1}]],
            msg, debug.traceback())
    end
    ROLogger.LogError(msg, obj)
end

local logParam = {}

local function combineMsg(arg1, arg2, arg3, arg4, arg5)
    logParam[1] = arg1
    logParam[2] = arg2
    logParam[3] = arg3
    logParam[4] = arg4
    logParam[5] = arg5
    local msg = ""
    for i = 1, #logParam do
        if logParam[i] ~= nil then
            msg = msg .. LogUtility.ToString(logParam[i])
        end
        if i < #logParam then
            msg = msg .. "  |  "
        end
    end
    TableUtility.ArrayClear(logParam)
    return msg
end

local function _helplog(colorMsg, arg1, arg2, arg3, arg4, arg5)
    if ROLogger.enable then
        LogUtility.Info(colorMsg .. combineMsg(arg1, arg2, arg3, arg4, arg5) .. "</color>")
        return
    else
        return
    end
end

function helplog(arg1, arg2, arg3, arg4, arg5)
    _helplog("<color=yellow>", arg1, arg2, arg3, arg4, arg5)
end

function redlog(arg1, arg2, arg3, arg4, arg5)
    _helplog("<color=red>", arg1, arg2, arg3, arg4, arg5)
end

function mylog(arg1, arg2, arg3, arg4, arg5)

end

function clog(channel, msg1, msg2, msg3, msg4, msg5)
    pcall(function()
        ROLogger.LogChannel(channel, combineMsg(msg1, msg2, msg3, msg4, msg5), nil)
    end)
end

function clogWarnning(channel, msg)
    pcall(function()
        ROLogger.LogWarningChannel(channel, combineMsg(msg1, msg2, msg3, msg4, msg5), nil)
    end)
end

function clogError(channel, msg, params)
    pcall(function()
        ROLogger.LogErrorChannel(channel, combineMsg(msg1, msg2, msg3, msg4, msg5), nil)
    end)
end

function xdlog(arg1, arg2, arg3, arg4, arg5)
    _helplog("<color=lime>", arg1, arg2, arg3, arg4, arg5)
end

function slog(arg1, arg2, arg3, arg4, arg5)
    local oriEnable = LogUtility.traceEnable
    LogUtility.traceEnable = false
    _helplog("<color=red>", arg1, arg2, arg3, arg4, arg5)
    LogUtility.traceEnable = oriEnable
end

function XDLog(key, data)
    MyLuaSrv.EnablePrint = true
    LogUtility.InfoFormat("<color=lime>X.D. Overseas key ===> {0}</color>", key)
    print(innerString(data))
end

function Buglylog(log)
    BuglyManager.GetInstance():Log(log)
end
