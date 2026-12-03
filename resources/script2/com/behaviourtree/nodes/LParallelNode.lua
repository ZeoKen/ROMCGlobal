-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/BehaviourTree/Nodes/LParallelNode.txt

autoImport("LParentNode")
LParallelNode = class("LParallelNode", LParentNode)

function LParallelNode:Update()
    local state = nil
    for i = 1, #self.childrenNodes do
        self.childrenNodes[i]:Update()
    end
    return TaskState.Running
end
