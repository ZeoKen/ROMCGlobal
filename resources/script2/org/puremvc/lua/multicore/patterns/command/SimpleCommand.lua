-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/org/puremvc/lua/multicore/patterns/command/SimpleCommand.txt

local Notifier = import("..observer.Notifier")
local SimpleCommand = class("SimpleCommand", Notifier)

function SimpleCommand:ctor()
    SimpleCommand.super.ctor(self)
end

function SimpleCommand:execute(notification)

end

return SimpleCommand
