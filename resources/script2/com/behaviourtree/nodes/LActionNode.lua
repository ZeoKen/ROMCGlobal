-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/BehaviourTree/Nodes/LActionNode.txt

autoImport("LNode")
LActionNode = class("LActionNode", LNode)

function LActionNode:DoAction()
    return TaskState.Running
end

function LActionNode:Update()
    return self:DoAction()
end
