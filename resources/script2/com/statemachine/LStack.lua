-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/StateMachine/LStack.txt

LStack = class("LStack")

function LStack:ctor()
    self:Clear()
end

function LStack:GetCount()
    return #self.list
end

function LStack:IsEmpty()
    return self:GetCount() == 0
end

function LStack:Clear()
    self.list = {}
end

function LStack:BetterClear()
    TableUtility.TableClear(self.list)
end

function LStack:Push(obj)
    self.list[#self.list + 1] = obj
end

function LStack:Pop()
    if 0 < self:GetCount() then
        return table.remove(self.list, #self.list)
    else
        return nil
    end
end

function LStack:Peek()
    return self.list[#self.list]
end

function LStack:RemoveNum(num)
    if self:GetCount() <= num then
        self:Clear()
    else
        table.remove(self.list, num)
    end
end

function LStack:Remove(obj)
    return TableUtil.Remove(self.list, obj)
end

function LStack:Has(obj)
    return self:GetDepth(obj) ~= 0
end

function LStack:GetDepth(obj)
    return TableUtil.ArrayIndexOf(self.list, obj)
end

function LStack:GetDepthByFunc(obj, func, owner)
    for i = 1, #self.list do
        if func(owner, obj, self.list[i]) then
            return i
        end
    end
    return 0
end
