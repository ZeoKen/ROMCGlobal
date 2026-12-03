-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameFlow/BehaviourTree/Decorators/BTSelectCondition.txt

BTSelectCondition = class("BTSelectCondition", BTCondition)
BTSelectCondition.TypeName = "SelectCondition"
BTDefine.RegisterDecorator(BTSelectCondition.TypeName, BTSelectCondition)

function BTSelectCondition:ctor(config)
    BTSelectCondition.super.ctor(self, config)
end

function BTSelectCondition:Dispose()
    BTSelectCondition.super.Dispose(self)
end

function BTSelectCondition:Exec(time, deltaTime, context)
    local outResult = 1
    local execResult, execOutput = nil
    for _, v in ipairs(self.children) do
        execResult, execOutput = v:Exec(time, deltaTime, context)
        if execResult == 0 then
            if execOutput == nil then
                return 0, outResult
            else
                return 0, execOutput
            end
        else
            outResult = outResult + 1
        end
    end
    if self.failRet == nil then
        return 1, outResult
    else
        return 1, self.failRet
    end
end
