-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/UserData/PortraitData.txt

PortraitData = class("PortraitData")

function PortraitData:ctor(sex)
    if sex then

    end
    self.allPortraits = {}
    self.manPortraits = {}
    self.manPortraits[1] = {}
    self.manPortraits[2] = {}
    self.otherPortraits = {}
    self.allFrame = {}
    for k, v in pairs(Table_HeadImage) do
        if v.Type == 3 then
            self.allFrame[k] = v
            v.Lock = 1
        else
            self.allPortraits[k] = v
            v.Lock = 1
            if v.Type == 1 then
                if v.sex == nil then
                    self.manPortraits[1][k] = v
                    self.manPortraits[2][k] = v
                else
                    self.manPortraits[v.sex][k] = v
                end
            elseif v.Type == 2 then
                self.otherPortraits[k] = v
            end
        end
    end
end

function PortraitData:UnlockPortrait(id)
    local data = self.allPortraits[id]
    if data ~= nil then
        data.Lock = 0
    end
end

function PortraitData:UnlockFrame(id)
    local data = self.allFrame[id]
    if data ~= nil then
        data.Lock = 0
    end
end

function PortraitData:GetPortrait(id)
    return self.allPortraits[id]
end

function PortraitData:GetFrame(id)
    return self.allFrame[id]
end

function PortraitData:GetManPortraits(sex)
    if not sex then
        sex = 1
    end
    return self.manPortraits[sex]
end

function PortraitData:GetOrderManPortraits(sex)
    if not sex then
        sex = 1
    end
    local manPortraits = self.manPortraits[sex]
    local result = {}
    for k, v in pairs(manPortraits) do
        result[#result + 1] = v
    end
    table.sort(result,
        function(a, b)
            if a.Lock == b.Lock then
                return a.id < b.id
            else
                return a.Lock < b.Lock
            end
        end)
    return result
end

function PortraitData:GetOrderOtherPortraits()
    local result = {}
    for k, v in pairs(self.otherPortraits) do
        table.insert(result, v)
    end
    table.sort(result,
        function(a, b)
            if a.Lock == b.Lock then
                return a.id < b.id
            else
                return a.Lock < b.Lock
            end
        end)
    return result
end

function PortraitData:GetOrderFrames()
    local result = {}
    for k, v in pairs(self.allFrame) do
        table.insert(result, v)
    end
    table.sort(result,
        function(a, b)
            if a.Lock == b.Lock then
                return a.id < b.id
            else
                return a.Lock < b.Lock
            end
        end)
    return result
end
