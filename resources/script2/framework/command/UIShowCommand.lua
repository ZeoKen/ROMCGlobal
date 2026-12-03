-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/command/UIShowCommand.txt

UIShowCommand = class("UIShowCommand", pm.SimpleCommand)

function UIShowCommand:execute(note)
    UIManagerProxy.Instance:ShowUI(note.body)
end
