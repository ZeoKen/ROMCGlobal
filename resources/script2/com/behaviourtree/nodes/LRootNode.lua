-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/BehaviourTree/Nodes/LRootNode.txt

autoImport("LNode")
LRootNode = class("LRootNode", LNode)

function LRootNode:ctor(behaviorTree)
    LRootNode.super.ctor(self, behaviorTree)
    self.directeNode = nil
end

function LRootNode:SetDirecteNode(node)
    if self.directeNode ~= node then
        self.directeNode = node
        LNode.SetParentNode(self.directeNode, self)
    end
end

function LRootNode:OnUpdate()
    if self.directeNode == nil then
        return TaskState.Success
    else
        return self.directeNode:Update()
    end
end

function LRootNode:OnStart()
    self.isStart = true
end

function LRootNode:OnEnd()
    LRootNode.super.OnEnd(self)
end
