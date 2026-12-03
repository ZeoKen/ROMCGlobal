-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameFlow/BehaviourTree/Editor/BTDecoratorEditor.txt

BTCondition.Schema = {
    { ParamType = "boolean", ParamName = "invertResult", Required = false },
    { ParamType = "custom", ParamName = "passRet", Required = false },
    { ParamType = "custom", ParamName = "failRet", Required = false }
}
BTSelectCondition.Schema = {}
BTDefine.InheritSchema(BTSelectCondition.Schema, BTCondition.Schema)
BTSelectCondition.Comments = [[规则类似BTSelector，同时会返回passRet和failRet。
]]
BTSequenceCondition.Schema = {}
BTDefine.InheritSchema(BTSequenceCondition.Schema, BTCondition.Schema)
BTSequenceCondition.Comments = [[规则类似BTSequence，同时会返回passRet和failRet。
]]
BTCompareBB.Schema = {
    {
        ParamType = "string",
        ParamName = "serviceKey",
        Required = false,
        ValueOptionsByTableKey = BTDefine.BBOptions
    },
    {
        ParamType = "integer",
        ParamName = "bbKey",
        Required = true,
        ValueOptionsByParam = { DepParamName = "serviceKey" }
    },
    { ParamType = "custom", ParamName = "val", Required = true },
    {
        ParamType = "integer",
        ParamName = "op",
        Required = true,
        ValueOptionsByTable = BTDefine.LogicOp
    }
}
BTDefine.InheritSchema(BTCompareBB.Schema, BTCondition.Schema)
BTCompareBB.Comments = [[继承Condition，比较Blackboard上的数值与指定数值
serviceKey 收集器数据在Blackboard上的key，通常为收集器的名字
bbKey 数据的key
val 指定的数值
op 操作符，比如大于、等于、小于...
]]
BTCompareBB2.Schema = {
    {
        ParamType = "string",
        ParamName = "serviceKey",
        Required = false,
        ValueOptionsByTableKey = BTDefine.BBOptions
    },
    {
        ParamType = "integer",
        ParamName = "bbKey",
        Required = true,
        ValueOptionsByParam = { DepParamName = "serviceKey" }
    },
    { ParamType = "integer", ParamName = "bbKey2", Required = true },
    {
        ParamType = "integer",
        ParamName = "op",
        Required = true,
        ValueOptionsByTable = BTDefine.LogicOp
    }
}
BTDefine.InheritSchema(BTCompareBB2.Schema, BTCondition.Schema)
BTCompareBB2 = [[继承Condition，比较Blackboard上的2个数值
serviceKey 收集器数据在Blackboard上的key，通常为收集器的名字
bbKey 数据1的key
bbKey 数据2的key
op 操作符，比如大于、等于、小于...
]]
BTCompareBBCustom.Schema = {
    { ParamType = "blackboard", ParamName = "bbParam", Required = true },
    {
        ParamType = "integer",
        ParamName = "op",
        Required = true,
        ValueOptionsByTable = BTDefine.LogicOp
    }
}
BTDefine.InheritSchema(BTCompareBBCustom.Schema, BTCondition.Schema)
BTCompareBBCustom = [[比较自定义的黑板参数
bbParam 自定义黑板参数
op 操作符，比如大于、等于、小于...
]]
BTTargetCondition.Schema = {
    {
        ParamType = "integer",
        ParamName = "tag",
        Required = true,
        ValueOptionsByTable = BTDefine.Finders
    },
    { ParamType = "custom", ParamName = "id", Required = true }
}
BTDefine.InheritSchema(BTTargetCondition.Schema, BTCondition.Schema)
BTHasArrived.Schema = {
    { ParamType = "position", ParamName = "targetPosition", Required = true },
    { ParamType = "number", ParamName = "tolerance", Required = true, DefaultValue = 0.01 }
}
BTDefine.InheritSchema(BTHasArrived.Schema, BTTargetCondition.Schema)
BTHasArrived.Comments = [[对象是否到达目的地
tag 对象标签，如果是GlobalTarget，则前置节点必须指定ChangeTarget服务
tolerance 判断是否到达的误差值
]]
BTHasRotatedTo.Schema = {
    { ParamType = "rotation", ParamName = "targetRotation", Required = true },
    { ParamType = "number", ParamName = "tolerance", Required = true, DefaultValue = 0.99 }
}
BTDefine.InheritSchema(BTHasRotatedTo.Schema, BTTargetCondition.Schema)
BTHasRotatedTo.Comments = [[对象是否旋转到指定角度
tag 对象标签，如果是GlobalTarget，则前置节点必须指定ChangeTarget服务
tolerance 判断是否到达的误差值，该值为 向量夹角的余弦值，通常不需要修改。
]]
BTIsLookingAt.Schema = {
    { ParamType = "position", ParamName = "targetPosition", Required = true },
    { ParamType = "number", ParamName = "tolerance", Required = true, DefaultValue = 0.99 }
}
BTDefine.InheritSchema(BTIsLookingAt.Schema, BTTargetCondition.Schema)
BTIsLookingAt.Comments = [[对象是否看向某处
tag 对象标签，如果是GlobalTarget，则前置节点必须指定ChangeTarget服务
tolerance 判断是否到达的误差值，该值为 向量夹角的余弦值，通常不需要修改。
]]
BTCheckAnimatorProgress.Schema = {
    { ParamType = "string", ParamName = "stateName", Required = false },
    { ParamType = "number", ParamName = "normalizedTime", Required = true },
    {
        ParamType = "integer",
        ParamName = "op",
        Required = true,
        ValueOptionsByTable = BTDefine.LogicOp
    }
}
BTDefine.InheritSchema(BTCheckAnimatorProgress.Schema, BTTargetCondition.Schema)
BTCheckAnimatorProgress.Comments = [[检查Animator播放进度 InTransition时返回失败
stateName 可选，检查stateName是否匹配
normalizedTime 当前进度
op 比较符
可以用来检查当前是否在播某个动作，或者是否已经播完
]]
BTCheckAnimatorIntParam.Schema = {
    { ParamType = "string", ParamName = "paramName", Required = true },
    { ParamType = "integer", ParamName = "paramVal", Required = true },
    {
        ParamType = "integer",
        ParamName = "op",
        Required = true,
        ValueOptionsByTable = BTDefine.LogicOp
    }
}
BTDefine.InheritSchema(BTCheckAnimatorIntParam.Schema, BTTargetCondition.Schema)
BTCheckAnimatorIntParam.Comments = [[检查Animator Integer 参数
paramName 参数名
paramVal 参数值
op 比较符
可以用来检查当前是否在播某个动作，或者是否已经播完
]]
BTCheckWildMvpState.Schema = {
    { ParamType = "integer", ParamName = "monsterid", Required = true },
    {
        ParamType = "integer",
        ParamName = "state",
        Required = true,
        ValueOptionsByTable = BTCheckWildMvpState.MonsterStates
    },
    {
        ParamType = "integer",
        ParamName = "op",
        Required = true,
        ValueOptionsByTable = BTDefine.LogicOp
    }
}
BTDefine.InheritSchema(BTCheckWildMvpState.Schema, BTCondition.Schema)
BTCheckAnimatorIntParam.Comments = [[检查 星 MVP 怪物状态
monsterid 怪物ID, 对应 MonsterList 表id
state 状态 Alive = 1 存活 | Dead = 2 死亡 | Unknown = 3 未招唤
op 比较符
]]
