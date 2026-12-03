-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Hint_TiShiZhiYin/Table_BattlePassTask_NoviceServer.txt

Table_BattlePassTask = {
    [1] = {
        id = 1,
        Tab = 1,
        Index = 1,
        Type = 20,
        TargetNum = 1,
        Title = "每日登录",
        Desc = "登录游戏",
        Goto = _EmptyTable,
        Message = { 43120 },
        Exp = 20
    },
    [3] = {
        id = 3,
        Tab = 1,
        Index = 3,
        Type = 22,
        TargetNum = 1,
        Title = "宠物互动",
        Desc = "与宠物互动1次",
        Goto = _EmptyTable,
        Message = { 43121 },
        Exp = 20
    },
    [4] = {
        id = 4,
        Tab = 1,
        Index = 4,
        Type = 23,
        TargetNum = 1,
        Title = "走南闯北",
        Desc = "传送1次",
        Goto = { 980, 981, 982, 983, 984, 985, 986, 987 },
        Message = _EmptyTable,
        Exp = 20
    },
    [5] = {
        id = 5,
        Tab = 1,
        Index = 5,
        Type = 25,
        Param1 = 40,
        TargetNum = 1,
        Title = "灵丹妙药",
        Desc = "使用1次药剂/效果类道具",
        Goto = { 8021 },
        Message = _EmptyTable,
        Exp = 20
    },
    [6] = {
        id = 6,
        Tab = 1,
        Index = 6,
        Type = 26,
        Param1 = 1,
        TargetNum = 60,
        Title = "小试牛刀",
        Desc = "消耗60分钟玩法时长",
        Goto = { 2090 },
        Message = _EmptyTable,
        Exp = 20
    },
    [7] = {
        id = 7,
        Tab = 1,
        Index = 7,
        Type = 26,
        Param1 = 1,
        TargetNum = 120,
        Title = "愈战愈勇",
        Desc = "消耗120分钟玩法时长",
        Goto = { 2090 },
        Message = _EmptyTable,
        Exp = 20
    },
    [8] = {
        id = 8,
        Tab = 1,
        Index = 8,
        Type = 26,
        Param1 = 1,
        TargetNum = 180,
        Title = "酣畅淋漓",
        Desc = "消耗180分钟玩法时长",
        Goto = { 2090 },
        Message = _EmptyTable,
        Exp = 20
    },
    [101] = {
        id = 101,
        Tab = 2,
        Index = 1,
        Type = 27,
        TargetNum = 1,
        Title = "卡片收集",
        Desc = "获得1张卡片",
        Goto = { 8194 },
        Message = _EmptyTable,
        Exp = 80
    },
    [102] = {
        id = 102,
        Tab = 2,
        Index = 2,
        Type = 28,
        TargetNum = 1,
        Title = "改头换面",
        Desc = "进行1次幻化",
        Goto = _EmptyTable,
        Message = { 43124 },
        Exp = 80
    },
    [103] = {
        id = 103,
        Tab = 2,
        Index = 3,
        Type = 29,
        TargetNum = 1,
        Title = "能工巧匠",
        Desc = "制作1个头饰/装备",
        Goto = { 701, 702, 703, 704, 705, 706, 707, 708, 709, 710, 699, 700 },
        Message = _EmptyTable,
        Exp = 80
    },
    [104] = {
        id = 104,
        Tab = 2,
        Index = 4,
        Type = 30,
        Param1 = 0,
        TargetNum = 3000,
        Title = "魔物杀手",
        Desc = "累计消灭3000只魔物",
        Goto = { 5005, 5009, 5014, 5035, 5020, 5023, 5028 },
        Message = _EmptyTable,
        Exp = 80
    },
    [105] = {
        id = 105,
        Tab = 2,
        Index = 5,
        Type = 30,
        Param1 = 0,
        TargetNum = 8000,
        Title = "魔物克星",
        Desc = "累计消灭8000只魔物",
        Goto = { 5005, 5009, 5014, 5035, 5020, 5023, 5028 },
        Message = _EmptyTable,
        Exp = 100
    },
    [106] = {
        id = 106,
        Tab = 2,
        Index = 6,
        Type = 30,
        Param1 = 4,
        TargetNum = 5,
        Title = "消灭mini",
        Desc = "累计消灭5只mini",
        Goto = { 2090 },
        Message = { 43123 },
        Exp = 100
    },
    [107] = {
        id = 107,
        Tab = 2,
        Index = 7,
        Type = 30,
        Param1 = 5,
        TargetNum = 5,
        Title = "消灭MVP",
        Desc = "累计消灭5只MVP",
        Goto = { 2090 },
        Message = { 43123 },
        Exp = 100
    }
}
Table_BattlePassTask_fields = {
    "id", "Tab", "Index", "Type", "Param1", "Param2", "TargetNum", "Title", "Desc", "Goto",
    "Message", "Exp"
}
return Table_BattlePassTask
