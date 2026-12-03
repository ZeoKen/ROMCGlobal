-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameFlow/BehaviourTree/Editor/BTCompositeEditor.txt

BTSelector.Comments = [[顺序执行Children，当某个子节点返回成功时结束并返回成功。所有子节点返回失败时返回失败。
如果设置了preCondition，当preCondition返回失败时，直接返回失败。
]]
BTConditionalSelector.Schema = {
    { ParamType = "boolean", ParamName = "alwaysExec", Required = true }
}
BTConditionalSelector.Comments = [[根据preCondition返回的序号选择执行的子节点
必须配置preCondition，且通过Condition的passRet和failRet返回给Selector作为执行子节点的序号。
]]
BTSequence.Comments = [[顺序执行Children，当某个子节点返回失败时结束并返回失败。所有子节点都返回成功时返回成功。
如果设置了preCondition，当preCondition返回失败时，直接返回失败。
]]
BTParallel.Comments = [[顺序执行所有Children，并返回成功。
如果设置了preCondition，当preCondition返回失败时，直接返回失败。
]]
BTCooldown.Schema = { { ParamType = "number", ParamName = "cd", Required = true } }
BTCooldown.Comments = [[提供cooldown功能
一般挂一个子Composite，机制类似parallel，顺序执行所有子节点，当有1个子节点返回成功时，开始cd
]]
