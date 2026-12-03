-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Adventure_ChengJiu_MaoXian/Table_Appellation_NoviceServer.txt

Table_Appellation_t = {
    BaseProp = {
        { MaxHp = 12 }, { MaxHp = 6 }, { MaxHp = 10 }, { Atk = 2 }, { Atk = 1.5 }, { MAtk = 1.5 },
        { MAtk = 2 }, { MaxHp = 4 }, { MAtk = 6 }, { MAtk = 3 }, { MaxHp = 3 }, { Atk = 3 },
        { Atk = 6 }, { MAtk = 4 }, { Atk = 4 }, { MaxHp = 20 }, { Atk = 2, MAtk = 2 },
        { MaxHp = 40 }, { Atk = 3, MAtk = 3 }, { MaxHp = 8 }, { Atk = 1, MAtk = 1 },
        { Agi = 1, Dex = 1, Int = 1, Luk = 1, Str = 1, Vit = 1 },
        { Agi = 2, Dex = 2, Int = 2, Luk = 2, Str = 2, Vit = 2 },
        { Agi = 3, Dex = 3, Int = 3, Luk = 3, Str = 3, Vit = 3 }, { MaxHp = 9 }
    }
}
Table_Appellation = {
    [1001] = { id = 1001, Name = "见习生", GroupID = 1, PostID = 1002 },
    [1002] = {
        id = 1002,
        Name = "勘察员",
        GroupID = 1,
        PostID = 1003,
        BaseProp = Table_Appellation_t.BaseProp[22]
    },
    [1003] = {
        id = 1003,
        Name = "F级冒险家",
        GroupID = 1,
        PostID = 1004,
        Level = "F",
        BaseProp = Table_Appellation_t.BaseProp[22]
    },
    [1004] = {
        id = 1004,
        Name = "E级冒险家",
        GroupID = 1,
        PostID = 1005,
        Level = "E",
        BaseProp = Table_Appellation_t.BaseProp[22]
    },
    [1005] = {
        id = 1005,
        GroupID = 1,
        PostID = 1006,
        Level = "D",
        BaseProp = Table_Appellation_t.BaseProp[23]
    },
    [1006] = {
        id = 1006,
        Name = "C级冒险家",
        GroupID = 1,
        PostID = 1007,
        Level = "C",
        BaseProp = Table_Appellation_t.BaseProp[23]
    },
    [1007] = {
        id = 1007,
        Name = "B级冒险家",
        GroupID = 1,
        PostID = 1008,
        Level = "B",
        BaseProp = Table_Appellation_t.BaseProp[23]
    },
    [1008] = {
        id = 1008,
        Name = "A级冒险家",
        GroupID = 1,
        PostID = 1009,
        Level = "A",
        BaseProp = Table_Appellation_t.BaseProp[24]
    },
    [1009] = {
        id = 1009,
        Name = "S级冒险家",
        GroupID = 1,
        PostID = 1010,
        Level = "S",
        BaseProp = Table_Appellation_t.BaseProp[24]
    },
    [1010] = {
        id = 1010,
        Name = "SS级冒险家",
        GroupID = 1,
        Level = "SS",
        BaseProp = Table_Appellation_t.BaseProp[24]
    },
    [1021] = { id = 1021, Name = "初心厨工", GroupID = 7, PostID = 1022, Level = "1" },
    [1022] = { Name = "见习厨师", GroupID = 7, PostID = 1023, Level = "2" },
    [1023] = { id = 1023, Name = "新星厨师", GroupID = 7, PostID = 1024, Level = "3" },
    [1024] = { id = 1024, Name = "厨艺游侠", GroupID = 7, PostID = 1025, Level = "4" },
    [1025] = { id = 1025, Name = "烹饪大师", GroupID = 7, PostID = 1026, Level = "5" },
    [1026] = { id = 1026, Name = "厨房艺术家", GroupID = 7, PostID = 1027, Level = "6" },
    [1027] = { id = 1027, Name = "烹饪圣骑士", GroupID = 7, PostID = 1028, Level = "7" },
    [1028] = { id = 1028, Name = "顶级星光厨师", GroupID = 7, PostID = 1029, Level = "8" },
    [1029] = { id = 1029, Name = "皇家厨师长", GroupID = 7, PostID = 1030, Level = "9" },
    [1030] = { id = 1030, Name = "料理之神（不忘初心）", GroupID = 7, Level = "10" },
    [1041] = { id = 1041, Name = "初心美食家", GroupID = 8, PostID = 1042, Level = "1" },
    [1042] = { id = 1042, Name = "味蕾觉醒者", GroupID = 8, PostID = 1043, Level = "2" },
    [1043] = { id = 1043, Name = "吃货明星", GroupID = 8, PostID = 1044, Level = "3" },
    [1044] = { id = 1044, Name = "美食猎人", GroupID = 8, PostID = 1045, Level = "4" },
    [1045] = { id = 1045, Name = "食物指挥家", GroupID = 8, PostID = 1046, Level = "5" },
    [1046] = { id = 1046, Name = "胃之统帅", GroupID = 8, PostID = 1047, Level = "6" },
    [1047] = { id = 1047, Name = "胃之潮流引导者", GroupID = 8, PostID = 1048, Level = "7" },
    [1048] = { id = 1048, Name = "究极食之达人", GroupID = 8, PostID = 1049, Level = "8" },
    [1049] = { id = 1049, Name = "皇家美食鉴定师", GroupID = 8, PostID = 1050, Level = "9" },
    [1050] = { id = 1050, Name = "美食之神（不忘初心）", GroupID = 8, Level = "10" },
    [1051] = {
        id = 1051,
        Name = "神隐",
        TitleSort = 1051,
        BaseProp = Table_Appellation_t.BaseProp[3]
    },
    [1052] = {
        id = 1052,
        Name = "人生赢家",
        TitleSort = 1052,
        BaseProp = Table_Appellation_t.BaseProp[4]
    },
    [1101] = {
        id = 1101,
        Name = "红莲之",
        TitleSort = 1101,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[5]
    },
    [1102] = {
        id = 1102,
        Name = "不动之",
        TitleSort = 1102,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[5]
    },
    [1103] = {
        id = 1103,
        Name = "月光之",
        TitleSort = 1103,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[6]
    },
    [1104] = {
        id = 1104,
        Name = "流星之",
        TitleSort = 1104,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[6]
    },
    [1105] = {
        id = 1105,
        Name = "雷光之",
        TitleSort = 1105,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[5]
    },
    [1106] = {
        id = 1106,
        Name = "太阳之",
        TitleSort = 1106,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[5]
    },
    [1107] = {
        id = 1107,
        Name = "友善的",
        TitleSort = 1107,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[7]
    },
    [1108] = {
        id = 1108,
        Name = "踊跃的",
        TitleSort = 1108,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1109] = {
        id = 1109,
        Name = "热闹的",
        TitleSort = 1109,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1110] = {
        id = 1110,
        Name = "DJ",
        TitleSort = 1110,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[7]
    },
    [1111] = {
        id = 1111,
        Name = "无眠的",
        TitleSort = 1111,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[7]
    },
    [1112] = {
        id = 1112,
        Name = "玫瑰之",
        TitleSort = 1112,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1113] = {
        id = 1113,
        Name = "幸福的",
        TitleSort = 1113,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1114] = {
        id = 1114,
        Name = "握紧的",
        TitleSort = 1114,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1115] = {
        id = 1115,
        Name = "热情的",
        TitleSort = 1115,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1116] = {
        id = 1116,
        Name = "多面之",
        TitleSort = 1116,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[9]
    },
    [1117] = {
        id = 1117,
        Name = "迷人的",
        TitleSort = 1117,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[7]
    },
    [1118] = {
        id = 1118,
        Name = "巨塔之",
        TitleSort = 1118,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[6]
    },
    [1119] = {
        id = 1119,
        Name = "冒险导师",
        TitleSort = 1119,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[10]
    },
    [1120] = {
        id = 1120,
        Name = "初心者",
        TitleSort = 1120,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[11]
    },
    [1121] = {
        id = 1121,
        Name = "冒险者",
        TitleSort = 1121,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1122] = {
        id = 1122,
        Name = "勇者",
        TitleSort = 1122,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1123] = {
        id = 1123,
        Name = "英雄",
        TitleSort = 1123,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1124] = {
        id = 1124,
        Name = "神碑继承者",
        TitleSort = 1124,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1125] = {
        id = 1125,
        Name = "地理学者",
        GroupID = 3,
        TitleSort = 1125,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[4]
    },
    [1126] = {
        id = 1126,
        Name = "地图踏破之",
        GroupID = 3,
        TitleSort = 1126,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[12]
    },
    [1127] = {
        id = 1127,
        Name = "魔物猎人",
        TitleSort = 1127,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[4]
    },
    [1128] = {
        id = 1128,
        Name = "前锋之",
        TitleSort = 1128,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[12]
    },
    [1129] = {
        id = 1129,
        Name = "奥丁之证",
        TitleSort = 1129,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[13]
    },
    [1130] = {
        id = 1130,
        Name = "一闪的",
        TitleSort = 1130,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[4]
    },
    [1131] = {
        id = 1131,
        Name = "宁静之",
        TitleSort = 1131,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[7]
    },
    [1132] = {
        id = 1132,
        Name = "业火之",
        TitleSort = 1132,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[4]
    },
    [1133] = {
        id = 1133,
        Name = "苍翼之",
        TitleSort = 1133,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[4]
    },
    [1134] = {
        id = 1134,
        Name = "铁壁之",
        TitleSort = 1134,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[4]
    },
    [1135] = {
        id = 1135,
        Name = "牺牲者",
        TitleSort = 1135,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[7]
    },
    [1136] = {
        id = 1136,
        Name = "生还者",
        TitleSort = 1136,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1137] = {
        id = 1137,
        Name = "一刀两断",
        TitleSort = 1137,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1138] = {
        id = 1138,
        Name = "鉴赏家",
        TitleSort = 1138,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1139] = {
        id = 1139,
        Name = "守护者",
        TitleSort = 1139,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1140] = {
        id = 1140,
        Name = "匠之技",
        TitleSort = 1140,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1141] = {
        id = 1141,
        Name = "匠之力",
        TitleSort = 1141,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1142] = {
        id = 1142,
        Name = "卡普拉FANS",
        TitleSort = 1142,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1143] = {
        id = 1143,
        Name = "烫头狂魔",
        TitleSort = 1143,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1144] = {
        id = 1144,
        Name = "...的",
        TitleSort = 1144,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1145] = {
        id = 1145,
        Name = "大富豪",
        TitleSort = 1145,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1146] = {
        id = 1146,
        Name = "承包者",
        TitleSort = 1146,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1147] = {
        id = 1147,
        Name = "黄金钥匙",
        TitleSort = 1147,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1148] = {
        id = 1148,
        Name = "时光记录者",
        TitleSort = 1148,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1149] = {
        id = 1149,
        Name = "任性的",
        TitleSort = 1149,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1150] = {
        id = 1150,
        Name = "时光领主",
        TitleSort = 1150,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1151] = {
        id = 1151,
        Name = "自然之友",
        TitleSort = 1151,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1152] = {
        id = 1152,
        Name = "抓宠达人",
        TitleSort = 1152,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1153] = {
        id = 1153,
        Name = "如影随形",
        TitleSort = 1153,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1154] = {
        id = 1154,
        Name = "宠物冒险大师",
        TitleSort = 1154,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1155] = {
        id = 1155,
        Name = "导师",
        TitleSort = 1155,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[11]
    },
    [1156] = {
        id = 1156,
        Name = "引导者",
        TitleSort = 1156,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1157] = {
        id = 1157,
        Name = "黄金",
        TitleSort = 1157,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1158] = {
        id = 1158,
        Name = "冰雪守夜人",
        TitleSort = 1158,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[4]
    },
    [1201] = {
        id = 1201,
        Name = "F级冒险家",
        GroupID = 3,
        TitleSort = 1201,
        PostID = 1202,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[11]
    },
    [1202] = {
        id = 1202,
        Name = "E级冒险家",
        GroupID = 3,
        TitleSort = 1202,
        PostID = 1203,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[11]
    },
    [1203] = {
        id = 1203,
        GroupID = 3,
        TitleSort = 1203,
        PostID = 1204,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1204] = {
        id = 1204,
        Name = "C级冒险家",
        GroupID = 3,
        TitleSort = 1204,
        PostID = 1205,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1205] = {
        id = 1205,
        Name = "B级冒险家",
        GroupID = 3,
        TitleSort = 1205,
        PostID = 1290,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1206] = {
        id = 1206,
        Name = "奥丁的勇士",
        GroupID = 3,
        TitleSort = 1206,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1207] = {
        id = 1207,
        Name = "瓦尔哈拉之手",
        GroupID = 3,
        TitleSort = 1207,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1208] = {
        id = 1208,
        Name = "英灵候选者",
        GroupID = 3,
        TitleSort = 1208,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1209] = {
        id = 1209,
        Name = "英灵的审判",
        GroupID = 3,
        TitleSort = 1209,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1212] = {
        id = 1212,
        Name = "轻笑的",
        GroupID = 3,
        TitleSort = 1212,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1213] = {
        id = 1213,
        Name = "微笑的",
        GroupID = 3,
        TitleSort = 1213,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1214] = {
        id = 1214,
        Name = "魔力静电",
        GroupID = 3,
        TitleSort = 1214,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1215] = {
        id = 1215,
        Name = "魔力灌注",
        GroupID = 3,
        TitleSort = 1215,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1216] = {
        id = 1216,
        Name = "旅店常客",
        GroupID = 3,
        TitleSort = 1216,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1217] = {
        id = 1217,
        Name = "旅店老板",
        GroupID = 3,
        TitleSort = 1217,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1218] = {
        id = 1218,
        Name = "无穷的",
        GroupID = 3,
        TitleSort = 1218,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1219] = {
        id = 1219,
        Name = "无限的",
        GroupID = 3,
        TitleSort = 1219,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1220] = {
        id = 1220,
        Name = "温暖捍卫者",
        TitleSort = 1220,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1221] = {
        id = 1221,
        Name = "逐浪者",
        TitleSort = 1221,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1222] = {
        id = 1222,
        Name = "太阳",
        TitleSort = 1222,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1223] = {
        id = 1223,
        Name = "月亮",
        TitleSort = 1223,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1224] = {
        id = 1224,
        Name = "百鬼猎人",
        TitleSort = 1224,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1225] = {
        id = 1225,
        Name = "挚爱之",
        TitleSort = 1225,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[12]
    },
    [1226] = { id = 1226, Name = "再会之", TitleSort = 1226, OrderType = 0 },
    [1227] = { id = 1227, Name = "心碎之", TitleSort = 1227, OrderType = 0 },
    [1228] = {
        id = 1228,
        Name = "幸福之",
        TitleSort = 1228,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[10]
    },
    [1229] = {
        id = 1229,
        Name = "真爱之",
        TitleSort = 1229,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1230] = {
        id = 1230,
        Name = "天荒地老",
        TitleSort = 1230,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1231] = {
        id = 1231,
        Name = "吃鸡达人",
        TitleSort = 1231,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1232] = {
        id = 1232,
        Name = "炸鸡皇帝",
        TitleSort = 1232,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1239] = {
        id = 1239,
        Name = "宇宙警备队",
        TitleSort = 1239,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1240] = {
        id = 1240,
        Name = "转角遇到爱",
        TitleSort = 1240,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1241] = {
        id = 1241,
        Name = "融合大师",
        TitleSort = 1241,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[11]
    },
    [1242] = {
        id = 1242,
        Name = "好搭档",
        TitleSort = 1242,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1243] = {
        id = 1243,
        Name = "宠溺之",
        TitleSort = 1243,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1244] = {
        id = 1244,
        Name = "与死神共舞",
        TitleSort = 1244,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1245] = {
        id = 1245,
        Name = "鬼囚领主",
        TitleSort = 1245,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1246] = {
        id = 1246,
        Name = "一骑当千",
        TitleSort = 1246,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1247] = {
        id = 1247,
        Name = "爱与勇气",
        TitleSort = 1247,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1248] = {
        id = 1248,
        Name = "适格者",
        TitleSort = 1248,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1249] = {
        id = 1249,
        Name = "神摄手",
        TitleSort = 1249,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1250] = {
        id = 1250,
        Name = "梦罗克保卫者",
        TitleSort = 1250,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1251] = {
        id = 1251,
        Name = "EVA-01",
        TitleSort = 1251,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1252] = {
        id = 1252,
        Name = "见证者",
        TitleSort = 1252,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[11]
    },
    [1253] = {
        id = 1253,
        Name = "梦罗克的荣光",
        TitleSort = 1253,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1254] = {
        id = 1254,
        Name = "遇见",
        TitleSort = 1254,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[3]
    },
    [1255] = {
        id = 1255,
        Name = "王国浪子",
        TitleSort = 1255,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1256] = {
        id = 1256,
        Name = "细雨之",
        TitleSort = 1256,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1257] = {
        id = 1257,
        Name = "冲浪里",
        TitleSort = 1257,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[14]
    },
    [1258] = {
        id = 1258,
        Name = "糖果蜜语",
        TitleSort = 1258,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[15]
    },
    [1259] = {
        id = 1259,
        Name = "梅尔号",
        TitleSort = 1259,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[9]
    },
    [1260] = {
        id = 1260,
        Name = "奢华之",
        TitleSort = 1260,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[13]
    },
    [1261] = {
        id = 1261,
        Name = "曙光",
        TitleSort = 1261,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1262] = { id = 1262, Name = "光与影", TitleSort = 1262, OrderType = 0 },
    [1263] = {
        id = 1263,
        Name = "知晓者",
        TitleSort = 1263,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1264] = {
        id = 1264,
        Name = "祈愿的",
        TitleSort = 1264,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1265] = {
        id = 1265,
        Name = "破碎的",
        TitleSort = 1265,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[10]
    },
    [1266] = {
        id = 1266,
        Name = "黑夜的",
        TitleSort = 1266,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[12]
    },
    [1267] = {
        id = 1267,
        Name = "救赎之光",
        TitleSort = 1267,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[16]
    },
    [1268] = {
        id = 1268,
        Name = "勇敢者",
        TitleSort = 1268,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1269] = {
        id = 1269,
        Name = "彩虹之",
        TitleSort = 1269,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1270] = {
        id = 1270,
        Name = "神祈",
        TitleSort = 1270,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1271] = {
        id = 1271,
        Name = "不落日",
        TitleSort = 1271,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1272] = {
        id = 1272,
        Name = "荒野行者",
        TitleSort = 1272,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1273] = {
        id = 1273,
        Name = "追忆人",
        TitleSort = 1273,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1274] = {
        id = 1274,
        Name = "洛阳旅人",
        TitleSort = 1274,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1275] = {
        id = 1275,
        Name = "惊梦",
        TitleSort = 1275,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [1276] = {
        id = 1276,
        Name = "命运毕业生",
        TitleSort = 1276,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[16]
    },
    [1277] = {
        id = 1277,
        Name = "天生领袖",
        TitleSort = 1277,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[17]
    },
    [1278] = {
        id = 1278,
        Name = "虔诚者",
        TitleSort = 1278,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[18]
    },
    [1279] = {
        id = 1279,
        Name = "稀世策略家",
        TitleSort = 1279,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[19]
    },
    [1280] = {
        id = 1280,
        Name = "魔龙杀手",
        TitleSort = 1280,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[12]
    },
    [1281] = {
        id = 1281,
        Name = "破局者",
        TitleSort = 1281,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[16]
    },
    [1282] = {
        id = 1282,
        Name = "鹰之团",
        TitleSort = 1282,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[10]
    },
    [1283] = {
        id = 1283,
        Name = "寻宝专家",
        TitleSort = 1283,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[20]
    },
    [1284] = {
        id = 1284,
        Name = "荣耀之",
        TitleSort = 1284,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[6]
    },
    [1285] = {
        id = 1285,
        Name = "掌火者",
        TitleSort = 1285,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[12]
    },
    [1286] = {
        id = 1286,
        Name = "祭祀者",
        TitleSort = 1286,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[16]
    },
    [1287] = {
        id = 1287,
        Name = "领航者",
        TitleSort = 1287,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[10]
    },
    [1288] = {
        id = 1288,
        Name = "王室之友",
        TitleSort = 1288,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[17]
    },
    [1289] = {
        id = 1289,
        Name = "八卦达人",
        TitleSort = 1289,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[16]
    },
    [1290] = {
        id = 1290,
        Name = "A级冒险家",
        GroupID = 3,
        TitleSort = 1290,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[18]
    },
    [1292] = {
        id = 1292,
        Name = "虚空守卫",
        TitleSort = 1292,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[11]
    },
    [1293] = {
        id = 1293,
        Name = "虚空清道夫",
        TitleSort = 1293,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[8]
    },
    [1294] = {
        id = 1294,
        Name = "虚空终结者",
        TitleSort = 1294,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [1295] = {
        id = 1295,
        Name = "罪恶克星",
        TitleSort = 1295,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[7]
    },
    [1296] = {
        id = 1296,
        Name = "典狱官",
        TitleSort = 1296,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[14]
    },
    [1297] = {
        id = 1297,
        Name = "魔王杀手",
        TitleSort = 1297,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[9]
    },
    [1298] = {
        id = 1298,
        Name = "宿敌",
        TitleSort = 1298,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[4]
    },
    [1299] = {
        id = 1299,
        Name = "凶名昭著的",
        TitleSort = 1299,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[15]
    },
    [1300] = {
        id = 1300,
        Name = "真正的魔王",
        TitleSort = 1300,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[13]
    },
    [1301] = {
        id = 1301,
        Name = "入梦者",
        TitleSort = 1301,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[19]
    },
    [1302] = {
        id = 1302,
        Name = "破碎者",
        TitleSort = 1302,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[19]
    },
    [1303] = {
        id = 1303,
        Name = "守卫者",
        TitleSort = 1303,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[19]
    },
    [1381] = { id = 1381, Name = "疯玩嘉年华", TitleSort = 1381, OrderType = 0, HideLock = 1 },
    [1382] = { id = 1382, Name = "赛事收藏家", TitleSort = 1382, OrderType = 0, HideLock = 1 },
    [1383] = { id = 1383, Name = "跨服制霸", TitleSort = 1383, OrderType = 0, HideLock = 1 },
    [1384] = { id = 1384, Name = "爱久弥新的勇士", TitleSort = 1384, OrderType = 0, HideLock = 1 },
    [1401] = { id = 1401, Name = "王权征服者", TitleSort = 1401, OrderType = 0 },
    [1402] = { id = 1402, Name = "王权审判者", TitleSort = 1402, OrderType = 0 },
    [1403] = { id = 1403, Name = "荣光征服者", TitleSort = 1403, OrderType = 0 },
    [1404] = { id = 1404, Name = "荣光审判者", TitleSort = 1404, OrderType = 0 },
    [1405] = { id = 1405, Name = "星曜征服者", TitleSort = 1405, OrderType = 0 },
    [1406] = { id = 1406, Name = "星曜审判者", TitleSort = 1406, OrderType = 0 },
    [1407] = { id = 1407, Name = "雷霆征服者", TitleSort = 1407, OrderType = 0 },
    [1408] = { id = 1408, Name = "雷霆审判者", TitleSort = 1408, OrderType = 0 },
    [1409] = { id = 1409, Name = "热血征服者", TitleSort = 1409, OrderType = 0 },
    [1410] = { id = 1410, Name = "热血审判者", TitleSort = 1410, OrderType = 0 },
    [1411] = { id = 1411, Name = "无畏征服者", TitleSort = 1411, OrderType = 0 },
    [1412] = { id = 1412, Name = "无畏审判者", TitleSort = 1412, OrderType = 0 },
    [1431] = { id = 1431, Name = "SSS级护送专员", TitleSort = 1431, OrderType = 0 },
    [1432] = { id = 1432, Name = "SS级护送专员", TitleSort = 1432, OrderType = 0 },
    [1433] = { id = 1433, Name = "S级护送专员", TitleSort = 1433, OrderType = 0 },
    [1434] = { id = 1434, Name = "A级护送专员", TitleSort = 1434, OrderType = 0 },
    [1438] = { id = 1438, Name = "绝世高手", TitleSort = 1438, HideLock = 1 },
    [1439] = { id = 1439, Name = "登峰造极", TitleSort = 1439, HideLock = 1 },
    [1440] = { id = 1440, Name = "名列前茅", TitleSort = 1440, HideLock = 1 },
    [1001301] = {
        id = 1001301,
        Name = "Champion of Classics S1",
        TitleSort = 1001301,
        OrderType = 0
    },
    [1001302] = { id = 1001302, Name = "Master of Classics S1", TitleSort = 1001302, OrderType = 0 },
    [1001303] = { id = 1001303, Name = "Elite of Classics S1", TitleSort = 1001303, OrderType = 0 },
    [1001305] = {
        id = 1001305,
        Name = "Champion of Classics S2",
        TitleSort = 1001305,
        OrderType = 0
    },
    [1001306] = { id = 1001306, Name = "Master of Classics S2", TitleSort = 1001306, OrderType = 0 },
    [1001307] = { id = 1001307, Name = "Elite of Classics S2", TitleSort = 1001307, OrderType = 0 },
    [1001309] = {
        id = 1001309,
        Name = "Champion of Classics S3",
        TitleSort = 1001309,
        OrderType = 0
    },
    [1001310] = { id = 1001310, Name = "Master of Classics S3", TitleSort = 1001310, OrderType = 0 },
    [1001311] = { id = 1001311, Name = "Elite of Classics S3", TitleSort = 1001311, OrderType = 0 },
    [1001330] = {
        id = 1001330,
        Name = "Triumph of Classics S1",
        TitleSort = 1001330,
        OrderType = 0
    },
    [1001331] = {
        id = 1001331,
        Name = "Vanguard of Classics S1",
        TitleSort = 1001331,
        OrderType = 0
    },
    [1001332] = {
        id = 1001332,
        Name = "Marshal of Classics S1",
        TitleSort = 1001332,
        OrderType = 0
    },
    [1001333] = { id = 1001333, Name = "Voice of Classics S1", TitleSort = 1001333, OrderType = 0 },
    [1001334] = {
        id = 1001334,
        Name = "Triumph of Classics S2",
        TitleSort = 1001334,
        OrderType = 0
    },
    [1001335] = {
        id = 1001335,
        Name = "Vanguard of Classics S2",
        TitleSort = 1001335,
        OrderType = 0
    },
    [1001336] = {
        id = 1001336,
        Name = "Marshal of Classics S2",
        TitleSort = 1001336,
        OrderType = 0
    },
    [1001337] = { id = 1001337, Name = "Voice of Classics S2", TitleSort = 1001337, OrderType = 0 },
    [1001338] = {
        id = 1001338,
        Name = "Triumph of Classics S3",
        TitleSort = 1001338,
        OrderType = 0
    },
    [1001339] = {
        id = 1001339,
        Name = "Vanguard of Classics S3",
        TitleSort = 1001339,
        OrderType = 0
    },
    [1001340] = {
        id = 1001340,
        Name = "Marshal of Classics S3",
        TitleSort = 1001340,
        OrderType = 0
    },
    [1001341] = { id = 1001341, Name = "Voice of Classics S3", TitleSort = 1001341, OrderType = 0 },
    [3000709] = {
        id = 3000709,
        Name = "我爱熊本熊",
        TitleSort = 3000709,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [3000841] = {
        id = 3000841,
        Name = "永恒的爱",
        TitleSort = 1268,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[16]
    },
    [3001216] = {
        id = 3001216,
        Name = "2020",
        TitleSort = 3001216,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [3001240] = {
        id = 3001240,
        Name = "饱食之",
        TitleSort = 3001240,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [3001453] = {
        id = 3001453,
        Name = "守护之星",
        TitleSort = 3001453,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [3001454] = {
        id = 3001454,
        Name = "永恒之星",
        TitleSort = 3001454,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [3001611] = {
        id = 3001611,
        Name = "与爱同行",
        TitleSort = 3001611,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[25]
    },
    [3001876] = {
        id = 3001876,
        Name = "不作不死",
        TitleSort = 3001876,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [3002017] = {
        id = 3002017,
        Name = "熊本熊超级粉丝",
        TitleSort = 3002017,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [3002105] = {
        id = 3002105,
        Name = "积极地志愿者",
        TitleSort = 3002105,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [3002127] = {
        id = 3002127,
        Name = "魔神坛斗士",
        TitleSort = 3002127,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[21]
    },
    [3002298] = {
        id = 3002298,
        Name = "我才是大王！",
        TitleSort = 3002298,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [3002306] = {
        id = 3002306,
        Name = "虹光守望者",
        TitleSort = 3002306,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [3002365] = {
        id = 3002365,
        Name = "青春活力",
        TitleSort = 3002365,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [3002418] = {
        id = 3002418,
        Name = "小救星",
        TitleSort = 3002418,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[20]
    },
    [3002558] = {
        id = 3002558,
        Name = "龙见愁",
        TitleSort = 3002558,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[10]
    },
    [3003135] = {
        id = 3003135,
        Name = "2021",
        TitleSort = 3003135,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [3003545] = {
        id = 3003545,
        Name = "神树护理者",
        TitleSort = 3003545,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [3003551] = {
        id = 3003551,
        Name = "神树守护者",
        TitleSort = 3003551,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [3003634] = {
        id = 3003634,
        Name = "软糖猎手",
        TitleSort = 3003634,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [3004186] = {
        id = 3004186,
        Name = "寻宝达人",
        TitleSort = 3004178,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [3004187] = {
        id = 3004187,
        Name = "寻宝精英",
        TitleSort = 3004179,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [3004188] = {
        id = 3004188,
        Name = "寻宝奇兵",
        TitleSort = 3004180,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[11]
    },
    [3004687] = {
        id = 3004687,
        Name = "见习爱神",
        TitleSort = 3004687,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [3005446] = {
        id = 3005446,
        Name = "爱神助理",
        TitleSort = 3005446,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [3005453] = {
        id = 3005453,
        Name = "星之归途",
        TitleSort = 3005453,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[2]
    },
    [3005608] = {
        id = 3005608,
        Name = "2022",
        TitleSort = 3005608,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [3006633] = { id = 3006633, Name = "八宝甜心", TitleSort = 3006633, OrderType = 0 },
    [3007609] = {
        id = 3007609,
        Name = "2023",
        TitleSort = 3005608,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [3010865] = {
        id = 3010865,
        Name = "2024",
        TitleSort = 3010865,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [3012474] = {
        id = 3012474,
        Name = "2025",
        TitleSort = 3012474,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [3014005] = {
        id = 3014005,
        Name = "2027",
        TitleSort = 3014005,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[1]
    },
    [3031857] = {
        id = 3031857,
        Name = "Npc征服者",
        TitleSort = 3031857,
        OrderType = 0,
        BaseProp = Table_Appellation_t.BaseProp[11]
    },
    [3042165] = {
        id = 3042165,
        Name = "[c][edadff]幽寂纨仪客[-][/c]",
        TitleSort = 3042165,
        OrderType = 0
    }
}
local cell_mt = {
    __index = { BaseProp = _EmptyTable, GroupID = 2, Level = "", Name = "D级冒险家", id = 1022 }
}
for _, d in pairs(Table_Appellation) do
    setmetatable(d, cell_mt)
end
