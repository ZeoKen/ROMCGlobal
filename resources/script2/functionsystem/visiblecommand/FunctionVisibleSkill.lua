-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/VisibleCommand/FunctionVisibleSkill.txt

autoImport("SkillInVisiblePlayerCmd")
FunctionVisibleSkill = class("FunctionVisibleSkill")

function FunctionVisibleSkill.Me()
    if nil == FunctionVisibleSkill.me then
        FunctionVisibleSkill.me = FunctionVisibleSkill.new()
    end
    return FunctionVisibleSkill.me
end

function FunctionVisibleSkill:ctor()
    self.coCmds = {}
    self:Reset()
end

function FunctionVisibleSkill:Reset()
    self:ShutdownAll()
end

function FunctionVisibleSkill:ResetCmd(cmdClass)
    if self.cmd then
        if cmdClass and self.cmd.__cname == cmdClass.__cname then
            return false
        end
        self.cmd:End()
    end
    self.cmd = nil
    if cmdClass then
        self.cmd = cmdClass.new()
        self.cmd:Start()
    end
end

function FunctionVisibleSkill:Start(master, cmdClass)
    return self:ResetCmd(cmdClass)
end

function FunctionVisibleSkill:End(master, cmdClass)
    if not self.cmd or self.cmd.__cname == cmdClass.__cname then
        self:ResetCmd(nil)
        return
    else
        return
    end
end

function FunctionVisibleSkill:ShutdownAll()
    self:Shutdown()
    self:ShutdownCo()
end

function FunctionVisibleSkill:Shutdown()
    self:End(nil, self.cmd)
end

function FunctionVisibleSkill:ShutdownCo()
    for k, v in pairs(self.coCmds) do
        v:End()
    end
    self.coCmds = {}
end

function FunctionVisibleSkill:IsRunning(cmdClass)
    if cmdClass then
        if self.cmd and self.cmd.__cname == cmdClass.__cname then
            return true
        end
        return self.coCmds[cmdClass.__cname] and true or false
    else
        return self.cmd ~= nil
    end
end

function FunctionVisibleSkill:CoStart(master, cmdClass)
    if not cmdClass then
        return nil
    end
    local cmd = self.coCmds[cmdClass.__cname]
    if not cmd then
        cmd = cmdClass.new()
        self.coCmds[cmdClass.__cname] = cmd
        cmd:Start()
    end
    return cmd
end

function FunctionVisibleSkill:CoEnd(master, cmdClass)
    if not cmdClass then
        return
    end
    do
        local cmd = self.coCmds[cmdClass.__cname]
        if cmd then
            cmd:End()
            self.coCmds[cmdClass.__cname] = nil
        end
    end
end
