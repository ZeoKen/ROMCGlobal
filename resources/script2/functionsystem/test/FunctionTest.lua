-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/Test/FunctionTest.txt

FunctionTest = class("FunctionTest")

function FunctionTest.Me()
    if nil == FunctionTest.me then
        FunctionTest.me = FunctionTest.new()
    end
    return FunctionTest.me
end

function FunctionTest:ctor()

end

function FunctionTest:Reset()

end

function FunctionTest:TestNpcs()
    local function testFunc(num)
        local map = {}
        for i = 1, num do
            local data = SceneMap_pb.MapNpc()
            data.id = 1234500 + i
            data.name = tostring(data.id)
            data.npcID = 1001
            map[data.id] = LNpc.new(data)
        end
        for k, v in pairs(map) do
            v:OnRemove()
        end
    end

    collectgarbage("collect")
    testFunc(300)
    collectgarbage("collect")
end
