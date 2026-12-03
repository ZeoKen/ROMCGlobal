-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameFlow/BehaviourTree/Editor/BTServiceEditor.txt

BTPlayerTriggerCollector.Schema = {
    { ParamType = "number", ParamName = "groupRange", Required = true },
    { ParamType = "collider", ParamName = "collider", Required = true }
}
BTPlayerTriggerCollector.Comments = [[触发器收集器
groupRange 靠近玩家的判定范围
收集以下数据：
UserCount 触发器中玩家的数量
FoundMe 我在不在触发器内
MeStayDuration 我在触发器中的持续时间，单位秒
FoundMeInGroup 我附近有靠近的玩家，并且至少有一人在触发器内
FoundGroup 是否有靠近玩家，并且至少有一人在触发器内
GroupStayDuration 有靠近玩家在触发器内的持续时间，单位秒
MeHandInHand 有与我牵手的玩家，且至少有一人在触发器内
AnyHandInHand 有牵手玩家，且至少有一人在触发器内
MeFirstIn 我是否第一次进入
UserGuids 在触发器内的guid列表
布尔值通过是否大于0来记录，所以Condition中要判定是否时，用Greater than 0的逻辑。
]]
BTPlayerTriggerInOutCollector.Schema = {
    {
        ParamType = "string",
        ParamName = "preServiceName",
        Required = true,
        ValueOptionsByTableKey = BTDefine.BBOptions
    },
    {
        ParamType = "integer",
        ParamName = "bbKey",
        Required = true,
        ValueOptionsByParam = { DepParamName = "preServiceName" }
    }
}
BTPlayerTriggerInOutCollector.Comments = [[触发器收集器，依赖前置收集器返回的数据
收集以下数据：
LastInGuids 上一帧在触发器里的玩家guid列表
FirstInGuids 首次进入触发器的玩家guid列表
FirstOutGuids 首次离开触发器的玩家guid列表
]]
BTBBChangeTarget.Schema = {
    {
        ParamType = "integer",
        ParamName = "tag",
        Required = true,
        ValueOptionsByTable = BTDefine.Finders
    },
    { ParamType = "custom", ParamName = "id", Required = true }
}
BTBBChangeTarget.Comments = [[切换全局唯一操作对象，记录在Blackboard上，给后续节点使用。
tag 用于查询对象的标签，目前支持以下查询器：
	[2] ObjectFinder 挂了LuaGameObject脚本，并且指定Type=29的对象
id 对象的id，tag对应对象查找器的参数
]]
BTBBSetValue.Schema = { { ParamType = "blackboard", ParamName = "bbParam", Required = true } }
BTBBSetValue.Comments = [[设置BlackBoard的变量值
paramName 变量名
paramvVal 变量值
]]
BTBBUnsetValue.Schema = { { ParamType = "blackboard", ParamName = "bbParam", Required = true } }
BTBBUnsetValue.Comments = [[清空BlackBoard上的值
paramName 变量名
paramvVal 不需要填
]]
