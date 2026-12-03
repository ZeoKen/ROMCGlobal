-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/SceneFilter/Actions/SceneChangeUINode.txt

autoImport("LActionNode")
SceneChangeUINode = class("SceneChangeUINode", LActionNode)

function SceneChangeUINode:DoAction()
    return TaskState.Running
end
