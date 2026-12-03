-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Pool/LuaTablePool.txt

LuaTablePool = class("LuaTablePool")

function LuaTablePool:ctor(name, maxCount)
    self.name = name
    self.maxCount = maxCount or 10
    self.pool = {}
end

function LuaTablePool:Get()
    if 0 < #self.pool then
        local cacheTable = table.remove(self.pool)
        return cacheTable
    else
        return nil
    end
end

function LuaTablePool:Put(obj)
    if obj == nil then
        return false
    end
    if not (#self.pool >= self.maxCount) then
        self.pool[#self.pool + 1] = obj
        return true
    end
    if obj.Dipose ~= nil and type(obj.Dipose) == "function" then
        obj:Dipose()
    end
    return false
end
