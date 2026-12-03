-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Util/LuaQueue.txt

LuaQueue = class("LuaQueue")

function LuaQueue:ctor()
    self.container = {}
end

function LuaQueue:Empty()
    return self:Count() <= 0
end

function LuaQueue:Count()
    return #self.container
end

function LuaQueue:Push(v)
    self.container[#self.container + 1] = v
end

function LuaQueue:Pop()
    if self:Empty() then
        return nil
    end
    local v = table.remove(self.container, 1)
    return v
end

function LuaQueue:Peek()
    if self:Empty() then
        return nil
    else
        return self.container[1]
    end
end
