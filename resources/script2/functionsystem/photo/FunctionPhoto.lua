-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/Photo/FunctionPhoto.txt

autoImport("PhotoCommandShowGhost")
FunctionPhoto = class("FunctionPhoto")

function FunctionPhoto.Me()
    if nil == FunctionPhoto.me then
        FunctionPhoto.me = FunctionPhoto.new()
    end
    return FunctionPhoto.me
end

function FunctionPhoto:ctor()
    self.cmds = {}
    self:Reset()
end

function FunctionPhoto:Reset()
    self.running = false
    self:RemoveCommand()
end

function FunctionPhoto:ShutDown()
    if self.running then
        self:Reset()
        return
    else
        return
    end
end

function FunctionPhoto:Launch()
    if self.running then
        return
    end
    self.running = true
    self:StartCommand(PhotoCommandShowGhost)
end

function FunctionPhoto:IsRunningCmd(cmdClass)
    local cmd = self.cmds[cmdClass]
    return not (not cmd or not cmd.running)
end

function FunctionPhoto:GetCmd(cmdClass)
    local cmd = self.cmds[cmdClass]
    return cmd
end

function FunctionPhoto:RemoveCommand(cmdClass)
    if not self.cmds then
        return
    end
    if cmdClass then
        local cmd = self.cmds[cmdClass]
        if cmd then
            cmd:ShutDown()
            self.cmds[cmdClass] = nil
        end
    else
        for k, cmd in pairs(self.cmds) do
            cmd:ShutDown()
        end
        self.cmds = {}
    end
end

function FunctionPhoto:StartCommand(cmdClass)
    local cmd = self.cmds[cmdClass]
    if cmd == nil then
        cmd = cmdClass.new()
        self.cmds[cmdClass] = cmd
    end
    cmd:Launch()
end
