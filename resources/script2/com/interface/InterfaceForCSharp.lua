-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Interface/InterfaceForCSharp.txt

using("UnityEngine")
using("RO")
require("Script.Main.Import")
autoImport("oop")
autoImport("LuaGameObject_Sample")
local InterfaceForCSharp = {}

function InterfaceForCSharp.Command(cmd)

end

function InterfaceForCSharp.RegisterGameObject(obj)
    local pStr = "Empty"
    local properties = obj.properties
    if nil ~= properties and 0 < #properties then
        pStr = "{" .. properties[1]
        for i = 2, #properties do
            pStr = pStr .. ", " .. properties[i]
        end
        pStr = pStr .. "}"
    end
    if LuaGameObject_Sample.Type == obj.type then
        return LuaGameObject_Sample.Me():Add(obj)
    else
        return true
    end
end

function InterfaceForCSharp.UnregisterGameObject(obj)
    if LuaGameObject_Sample.Type == obj.type then
        return LuaGameObject_Sample.Me():Remove(obj)
    else
        return true
    end
end

return InterfaceForCSharp
