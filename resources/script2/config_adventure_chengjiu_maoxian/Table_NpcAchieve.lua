-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Adventure_ChengJiu_MaoXian/Table_NpcAchieve.txt

Table_NpcAchieve_t = {
    Condition = {
        { group = 3, level = 2, type = "prestige" }, { group = 3, level = 3, type = "prestige" },
        { group = 3, level = 4, type = "prestige" }, { group = 3, level = 5, type = "prestige" },
        { group = 3, level = 6, type = "prestige" }, { group = 3, level = 7, type = "prestige" },
        { group = 3, level = 8, type = "prestige" }, { group = 3, level = 9, type = "prestige" }
    },
    Reward = {
        { { 52120, 500 } }, { { 52120, 1500 } }, { { 52120, 3000 } }, { { 52358, 2 } },
        { { 7300, 10 } }, { { 3006025, 1 } }, { { 52120, 1000 } }, { { 52120, 2000 } },
        { { 52425, 50 } }, { { 52425, 100 } }, { { 52425, 200 } }, { { 52425, 400 } },
        { { 52913, 2 } }, { { 52913, 3 } }, { { 52913, 5 } }, { { 52912, 1 } }, { { 52913, 10 } },
        { { 52170, 500 } }, { { 52170, 1000 } }, { { 52170, 2000 } }, { { 52170, 3000 } },
        { { 52358, 3 } }, { { 3720, 3 } }, { { 3720, 6 } }, { { 52170, 4000 } }, { { 5797, 4 } },
        { { 5798, 4 } }, { { 5797, 6 } }, { { 5798, 6 } }, { { 5798, 8 } }, { { 52913, 4 } },
        { { 8368, 1 } }, { { 8369, 1 } }, { { 8370, 1 } }, { { 8371, 1 } }, { { 8372, 1 } },
        { { 8373, 1 } }, { { 8374, 1 } }, { { 8375, 1 } }, { { 8376, 1 } }, { { 8377, 1 } },
        { { 8378, 1 } }, { { 8379, 1 } }, { { 8380, 1 } }, { { 8381, 1 } }, { { 8382, 1 } }
    }
}
Table_NpcAchieve = {
    [1] = {
        Param1 = 54550,
        TargetNum = 50,
        Title = "##42635569",
        Desc = "##44702042",
        Reward = Table_NpcAchieve_t.Reward[1]
    },
    [2] = {
        id = 2,
        Param1 = 54550,
        TargetNum = 250,
        Title = "##42635571",
        Desc = "##44702043",
        Reward = Table_NpcAchieve_t.Reward[2]
    },
    [3] = {
        id = 3,
        Condition = Table_NpcAchieve_t.Condition[1],
        Param1 = 54550,
        TargetNum = 500,
        Title = "##42635573",
        Desc = "##42635572",
        Reward = Table_NpcAchieve_t.Reward[3]
    },
    [4] = {
        id = 4,
        Condition = Table_NpcAchieve_t.Condition[2],
        Param1 = 54550,
        TargetNum = 1500,
        Title = "##42635575",
        Desc = "##44702044",
        Reward = Table_NpcAchieve_t.Reward[4]
    },
    [5] = {
        id = 5,
        Condition = Table_NpcAchieve_t.Condition[3],
        Param1 = 54550,
        TargetNum = 2500,
        Title = "##42635577",
        Desc = "##42641541",
        Reward = Table_NpcAchieve_t.Reward[4]
    },
    [6] = {
        id = 6,
        Condition = Table_NpcAchieve_t.Condition[4],
        Param1 = 54550,
        TargetNum = 3500,
        Title = "##42635579",
        Desc = "##44702045",
        Reward = Table_NpcAchieve_t.Reward[5]
    },
    [7] = {
        id = 7,
        Condition = Table_NpcAchieve_t.Condition[5],
        Param1 = 54550,
        TargetNum = 5000,
        Title = "##42635581",
        Desc = "##42635578",
        Reward = Table_NpcAchieve_t.Reward[6]
    },
    [8] = {
        id = 8,
        Param1 = 54557,
        TargetNum = 25,
        Title = "##42635583",
        Desc = "##44702046",
        Reward = Table_NpcAchieve_t.Reward[1]
    },
    [9] = {
        id = 9,
        Param1 = 54557,
        TargetNum = 50,
        Title = "##42635585",
        Desc = "##42635584",
        Reward = Table_NpcAchieve_t.Reward[7]
    },
    [10] = {
        id = 10,
        Condition = Table_NpcAchieve_t.Condition[1],
        Param1 = 54557,
        TargetNum = 150,
        Title = "##42635587",
        Desc = "##44702047",
        Reward = Table_NpcAchieve_t.Reward[8]
    },
    [11] = {
        id = 11,
        Condition = Table_NpcAchieve_t.Condition[2],
        Param1 = 54557,
        TargetNum = 250,
        Title = "##42635589",
        Desc = "##44702048",
        Reward = Table_NpcAchieve_t.Reward[3]
    },
    [12] = {
        id = 12,
        Condition = Table_NpcAchieve_t.Condition[3],
        Param1 = 54557,
        TargetNum = 400,
        Title = "##42635591",
        Desc = "##44702049",
        Reward = Table_NpcAchieve_t.Reward[4]
    },
    [13] = {
        id = 13,
        Condition = Table_NpcAchieve_t.Condition[4],
        Param1 = 54557,
        TargetNum = 600,
        Title = "##42635593",
        Desc = "##44702050",
        Reward = Table_NpcAchieve_t.Reward[4]
    },
    [14] = {
        id = 14,
        Condition = Table_NpcAchieve_t.Condition[5],
        Param1 = 54557,
        TargetNum = 800,
        Title = "##42635595",
        Desc = "##42635588",
        Reward = Table_NpcAchieve_t.Reward[5]
    },
    [15] = {
        id = 15,
        Condition = Table_NpcAchieve_t.Condition[6],
        Param1 = 54557,
        TargetNum = 1000,
        Title = "##42635597",
        Desc = "##44702051",
        Reward = Table_NpcAchieve_t.Reward[6]
    },
    [16] = {
        id = 16,
        Param1 = 54555,
        TargetNum = 25,
        Title = "##42635599",
        Desc = "##44702052",
        Reward = Table_NpcAchieve_t.Reward[9]
    },
    [17] = {
        id = 17,
        Param1 = 54555,
        TargetNum = 50,
        Title = "##42635601",
        Desc = "##42635600",
        Reward = Table_NpcAchieve_t.Reward[10]
    },
    [18] = {
        id = 18,
        Condition = Table_NpcAchieve_t.Condition[1],
        Param1 = 54555,
        TargetNum = 150,
        Title = "##42635603",
        Desc = "##44702053",
        Reward = Table_NpcAchieve_t.Reward[11]
    },
    [19] = {
        id = 19,
        Condition = Table_NpcAchieve_t.Condition[2],
        Param1 = 54555,
        TargetNum = 250,
        Title = "##42635605",
        Desc = "##44702054",
        Reward = Table_NpcAchieve_t.Reward[12]
    },
    [20] = {
        id = 20,
        Condition = Table_NpcAchieve_t.Condition[3],
        Param1 = 54555,
        TargetNum = 400,
        Title = "##42635607",
        Desc = "##44702055",
        Reward = Table_NpcAchieve_t.Reward[4]
    },
    [21] = {
        id = 21,
        Condition = Table_NpcAchieve_t.Condition[4],
        Param1 = 54555,
        TargetNum = 600,
        Title = "##42635609",
        Desc = "##44702056",
        Reward = Table_NpcAchieve_t.Reward[4]
    },
    [22] = {
        id = 22,
        Condition = Table_NpcAchieve_t.Condition[5],
        Param1 = 54555,
        TargetNum = 800,
        Title = "##42635611",
        Desc = "##42635604",
        Reward = Table_NpcAchieve_t.Reward[5]
    },
    [23] = {
        id = 23,
        Condition = Table_NpcAchieve_t.Condition[6],
        Param1 = 54555,
        TargetNum = 1000,
        Title = "##42635613",
        Desc = "##44702057",
        Reward = Table_NpcAchieve_t.Reward[6]
    },
    [24] = {
        id = 24,
        GroupID = 2,
        Type = 62,
        Param1 = 4,
        Title = "##42635615",
        Desc = "##42641553",
        Reward = Table_NpcAchieve_t.Reward[13]
    },
    [25] = {
        id = 25,
        GroupID = 2,
        Type = 62,
        Param1 = 4,
        TargetNum = 10,
        Title = "##42635617",
        Desc = "##42641554",
        Reward = Table_NpcAchieve_t.Reward[13]
    },
    [26] = {
        id = 26,
        GroupID = 2,
        Type = 62,
        Condition = Table_NpcAchieve_t.Condition[1],
        Param1 = 4,
        TargetNum = 15,
        Title = "##42635619",
        Desc = "##42641555",
        Reward = Table_NpcAchieve_t.Reward[13]
    },
    [27] = {
        id = 27,
        GroupID = 2,
        Type = 62,
        Condition = Table_NpcAchieve_t.Condition[2],
        Param1 = 4,
        TargetNum = 20,
        Title = "##42635621",
        Desc = "##42641556",
        Reward = Table_NpcAchieve_t.Reward[14]
    },
    [28] = {
        id = 28,
        GroupID = 2,
        Type = 62,
        Condition = Table_NpcAchieve_t.Condition[3],
        Param1 = 4,
        TargetNum = 30,
        Title = "##42635623",
        Reward = Table_NpcAchieve_t.Reward[14]
    },
    [29] = {
        id = 29,
        GroupID = 2,
        Type = 62,
        Condition = Table_NpcAchieve_t.Condition[4],
        Param1 = 4,
        TargetNum = 40,
        Title = "##42635625",
        Desc = "##42641558",
        Reward = Table_NpcAchieve_t.Reward[14]
    },
    [30] = {
        id = 30,
        GroupID = 2,
        Type = 62,
        Condition = Table_NpcAchieve_t.Condition[5],
        Param1 = 4,
        TargetNum = 50,
        Title = "##42635627",
        Desc = "##42641559",
        Reward = Table_NpcAchieve_t.Reward[15]
    },
    [31] = {
        id = 31,
        GroupID = 2,
        Type = 62,
        Condition = Table_NpcAchieve_t.Condition[6],
        Param1 = 4,
        TargetNum = 70,
        Title = "##42635629",
        Desc = "##42641560",
        Reward = Table_NpcAchieve_t.Reward[15]
    },
    [32] = {
        id = 32,
        GroupID = 2,
        Type = 62,
        Condition = Table_NpcAchieve_t.Condition[7],
        Param1 = 4,
        TargetNum = 100,
        Title = "##42635631",
        Desc = "##42641561",
        Reward = Table_NpcAchieve_t.Reward[16]
    },
    [33] = {
        id = 33,
        GroupID = 2,
        Type = 62,
        Param1 = 5,
        TargetNum = 1,
        Title = "##42635633",
        Desc = "##42641562",
        Reward = Table_NpcAchieve_t.Reward[14]
    },
    [34] = {
        id = 34,
        GroupID = 2,
        Type = 62,
        Param1 = 5,
        Title = "##42635635",
        Desc = "##42641563",
        Reward = Table_NpcAchieve_t.Reward[14]
    },
    [35] = {
        id = 35,
        GroupID = 2,
        Type = 62,
        Condition = Table_NpcAchieve_t.Condition[1],
        Param1 = 5,
        TargetNum = 10,
        Title = "##42635637",
        Desc = "##42641564",
        Reward = Table_NpcAchieve_t.Reward[14]
    },
    [36] = {
        id = 36,
        GroupID = 2,
        Type = 62,
        Condition = Table_NpcAchieve_t.Condition[2],
        Param1 = 5,
        TargetNum = 15,
        Title = "##42635639",
        Desc = "##42641565",
        Reward = Table_NpcAchieve_t.Reward[15]
    },
    [37] = {
        id = 37,
        GroupID = 2,
        Type = 62,
        Condition = Table_NpcAchieve_t.Condition[3],
        Param1 = 5,
        TargetNum = 20,
        Title = "##42635641",
        Desc = "##42641566",
        Reward = Table_NpcAchieve_t.Reward[15]
    },
    [38] = {
        id = 38,
        GroupID = 2,
        Type = 62,
        Condition = Table_NpcAchieve_t.Condition[4],
        Param1 = 5,
        TargetNum = 25,
        Title = "##42635643",
        Desc = "##42641567",
        Reward = Table_NpcAchieve_t.Reward[15]
    },
    [39] = {
        id = 39,
        GroupID = 2,
        Type = 62,
        Condition = Table_NpcAchieve_t.Condition[5],
        Param1 = 5,
        TargetNum = 30,
        Title = "##42635645",
        Desc = "##42641568",
        Reward = Table_NpcAchieve_t.Reward[17]
    },
    [40] = {
        id = 40,
        GroupID = 2,
        Type = 62,
        Condition = Table_NpcAchieve_t.Condition[6],
        Param1 = 5,
        TargetNum = 40,
        Title = "##42635647",
        Desc = "##42641569",
        Reward = Table_NpcAchieve_t.Reward[17]
    },
    [41] = {
        id = 41,
        GroupID = 2,
        Type = 62,
        Condition = Table_NpcAchieve_t.Condition[7],
        Param1 = 5,
        TargetNum = 50,
        Title = "##42635649",
        Desc = "##42641570",
        Reward = Table_NpcAchieve_t.Reward[16]
    },
    [42] = {
        id = 42,
        GroupID = 3,
        Param1 = 852257,
        Title = "##42635651",
        Desc = "##44702058",
        Reward = Table_NpcAchieve_t.Reward[18]
    },
    [43] = {
        id = 43,
        GroupID = 3,
        Param1 = 852257,
        TargetNum = 15,
        Title = "##42635653",
        Desc = "##44702059",
        Reward = Table_NpcAchieve_t.Reward[19]
    },
    [44] = {
        id = 44,
        GroupID = 3,
        Condition = Table_NpcAchieve_t.Condition[1],
        Param1 = 852257,
        TargetNum = 25,
        Desc = "##44702060",
        Reward = Table_NpcAchieve_t.Reward[20]
    },
    [45] = {
        id = 45,
        GroupID = 3,
        Condition = Table_NpcAchieve_t.Condition[2],
        Param1 = 852257,
        TargetNum = 50,
        Title = "##42635657",
        Desc = "##42641573",
        Reward = Table_NpcAchieve_t.Reward[21]
    },
    [46] = {
        id = 46,
        GroupID = 3,
        Condition = Table_NpcAchieve_t.Condition[3],
        Param1 = 852257,
        TargetNum = 100,
        Title = "##42635659",
        Desc = "##42635652",
        Reward = Table_NpcAchieve_t.Reward[22]
    },
    [47] = {
        id = 47,
        GroupID = 3,
        Condition = Table_NpcAchieve_t.Condition[4],
        Param1 = 852257,
        TargetNum = 150,
        Title = "##42635661",
        Desc = "##44702061",
        Reward = Table_NpcAchieve_t.Reward[23]
    },
    [48] = {
        id = 48,
        GroupID = 3,
        Condition = Table_NpcAchieve_t.Condition[5],
        Param1 = 852257,
        TargetNum = 250,
        Title = "##42635663",
        Desc = "##44702062",
        Reward = Table_NpcAchieve_t.Reward[24]
    },
    [49] = {
        id = 49,
        GroupID = 3,
        Param1 = 852260,
        TargetNum = 1,
        Title = "##42635665",
        Desc = "##44702063",
        Reward = Table_NpcAchieve_t.Reward[19]
    },
    [50] = {
        id = 50,
        GroupID = 3,
        Param1 = 852260,
        Title = "##42635667",
        Desc = "##42641576",
        Reward = Table_NpcAchieve_t.Reward[20]
    },
    [51] = {
        id = 51,
        GroupID = 3,
        Condition = Table_NpcAchieve_t.Condition[1],
        Param1 = 852260,
        TargetNum = 20,
        Title = "##42635669",
        Desc = "##44702064",
        Reward = Table_NpcAchieve_t.Reward[25]
    },
    [52] = {
        id = 52,
        GroupID = 3,
        Condition = Table_NpcAchieve_t.Condition[2],
        Param1 = 852260,
        TargetNum = 40,
        Title = "##42635671",
        Desc = "##42641578",
        Reward = Table_NpcAchieve_t.Reward[22]
    },
    [53] = {
        id = 53,
        GroupID = 3,
        Condition = Table_NpcAchieve_t.Condition[3],
        Param1 = 852260,
        TargetNum = 75,
        Title = "##42635673",
        Desc = "##44702065",
        Reward = Table_NpcAchieve_t.Reward[23]
    },
    [54] = {
        id = 54,
        GroupID = 3,
        Condition = Table_NpcAchieve_t.Condition[4],
        Param1 = 852260,
        TargetNum = 100,
        Title = "##42635675",
        Desc = "##42635666",
        Reward = Table_NpcAchieve_t.Reward[24]
    },
    [55] = {
        id = 55,
        GroupID = 3,
        Param1 = 852258,
        Title = "##42635677",
        Desc = "##44702066",
        Reward = Table_NpcAchieve_t.Reward[10]
    },
    [56] = {
        id = 56,
        GroupID = 3,
        Param1 = 852258,
        TargetNum = 15,
        Title = "##42635679",
        Desc = "##44702067",
        Reward = Table_NpcAchieve_t.Reward[11]
    },
    [57] = {
        id = 57,
        GroupID = 3,
        Param1 = 852258,
        TargetNum = 30,
        Title = "##42635681",
        Desc = "##42641583",
        Reward = Table_NpcAchieve_t.Reward[12]
    },
    [58] = {
        id = 58,
        GroupID = 3,
        Condition = Table_NpcAchieve_t.Condition[1],
        Param1 = 852258,
        TargetNum = 50,
        Title = "##42635683",
        Desc = "##44702068",
        Reward = Table_NpcAchieve_t.Reward[22]
    },
    [59] = {
        id = 59,
        GroupID = 3,
        Condition = Table_NpcAchieve_t.Condition[2],
        Param1 = 852258,
        TargetNum = 75,
        Title = "##42635685",
        Desc = "##44702069",
        Reward = Table_NpcAchieve_t.Reward[23]
    },
    [60] = {
        id = 60,
        GroupID = 3,
        Condition = Table_NpcAchieve_t.Condition[3],
        Param1 = 852258,
        TargetNum = 100,
        Title = "##42635687",
        Desc = "##42635678",
        Reward = Table_NpcAchieve_t.Reward[24]
    },
    [61] = {
        id = 61,
        GroupID = 4,
        Type = 52,
        Param1 = 154,
        Title = "##42635689",
        Desc = "##44702070",
        Reward = Table_NpcAchieve_t.Reward[26]
    },
    [62] = {
        id = 62,
        GroupID = 4,
        Type = 52,
        Param1 = 154,
        TargetNum = 15,
        Title = "##42635691",
        Desc = "##44702071",
        Reward = Table_NpcAchieve_t.Reward[26]
    },
    [63] = {
        id = 63,
        GroupID = 4,
        Type = 52,
        Condition = Table_NpcAchieve_t.Condition[1],
        Param1 = 154,
        TargetNum = 25,
        Title = "##42635693",
        Desc = "##44702072",
        Reward = Table_NpcAchieve_t.Reward[27]
    },
    [64] = {
        id = 64,
        GroupID = 4,
        Type = 52,
        Condition = Table_NpcAchieve_t.Condition[2],
        Param1 = 154,
        TargetNum = 35,
        Title = "##42635695",
        Desc = "##44702073",
        Reward = Table_NpcAchieve_t.Reward[28]
    },
    [65] = {
        id = 65,
        GroupID = 4,
        Type = 52,
        Condition = Table_NpcAchieve_t.Condition[3],
        Param1 = 154,
        TargetNum = 45,
        Title = "##42635697",
        Desc = "##44702074",
        Reward = Table_NpcAchieve_t.Reward[28]
    },
    [66] = {
        id = 66,
        GroupID = 4,
        Type = 52,
        Condition = Table_NpcAchieve_t.Condition[4],
        Param1 = 154,
        TargetNum = 60,
        Title = "##42635699",
        Desc = "##44702075",
        Reward = Table_NpcAchieve_t.Reward[29]
    },
    [67] = {
        id = 67,
        GroupID = 4,
        Type = 52,
        Condition = Table_NpcAchieve_t.Condition[5],
        Param1 = 154,
        TargetNum = 75,
        Title = "##42635701",
        Desc = "##44702076",
        Reward = Table_NpcAchieve_t.Reward[29]
    },
    [68] = {
        id = 68,
        GroupID = 4,
        Type = 52,
        Condition = Table_NpcAchieve_t.Condition[6],
        Param1 = 154,
        TargetNum = 100,
        Title = "##42635703",
        Desc = "##44702077",
        Reward = Table_NpcAchieve_t.Reward[29]
    },
    [69] = {
        id = 69,
        GroupID = 4,
        Type = 52,
        Condition = Table_NpcAchieve_t.Condition[7],
        Param1 = 154,
        TargetNum = 125,
        Title = "##42635705",
        Desc = "##44702078",
        Reward = Table_NpcAchieve_t.Reward[30]
    },
    [70] = {
        id = 70,
        GroupID = 4,
        Type = 52,
        Condition = Table_NpcAchieve_t.Condition[8],
        Param1 = 154,
        TargetNum = 150,
        Title = "##42635707",
        Desc = "##42635702",
        Reward = Table_NpcAchieve_t.Reward[30]
    },
    [71] = {
        id = 71,
        GroupID = 5,
        Type = 53,
        Param1 = 1,
        Title = "##42641587",
        Desc = "##42641588",
        Reward = Table_NpcAchieve_t.Reward[14]
    },
    [72] = {
        id = 72,
        GroupID = 5,
        Type = 53,
        Param1 = 2,
        TargetNum = 8,
        Title = "##42641589",
        Desc = "##42641590",
        Reward = Table_NpcAchieve_t.Reward[14]
    },
    [73] = {
        id = 73,
        GroupID = 5,
        Type = 53,
        Param1 = 3,
        TargetNum = 4,
        Title = "##42641591",
        Desc = "##42641592",
        Reward = Table_NpcAchieve_t.Reward[14]
    },
    [74] = {
        id = 74,
        GroupID = 5,
        Type = 53,
        Param1 = 4,
        TargetNum = 4,
        Title = "##42641593",
        Desc = "##42641594",
        Reward = Table_NpcAchieve_t.Reward[14]
    },
    [75] = {
        id = 75,
        GroupID = 5,
        Type = 56,
        TargetNum = 100,
        Title = "##42641595",
        Desc = "##42641596",
        Reward = Table_NpcAchieve_t.Reward[13]
    },
    [76] = {
        id = 76,
        GroupID = 5,
        Type = 56,
        Param1 = 4,
        TargetNum = 10,
        Title = "##42641597",
        Desc = "##42641598",
        Reward = Table_NpcAchieve_t.Reward[14]
    },
    [77] = {
        id = 77,
        GroupID = 5,
        Type = 55,
        Param1 = 4,
        TargetNum = 1,
        Title = "##42641599",
        Desc = "##42641600",
        Reward = Table_NpcAchieve_t.Reward[15]
    },
    [78] = {
        id = 78,
        GroupID = 5,
        Type = 57,
        TargetNum = 6,
        Title = "##42641601",
        Desc = "##42641602",
        Reward = Table_NpcAchieve_t.Reward[15]
    },
    [79] = {
        id = 79,
        GroupID = 5,
        Type = 57,
        TargetNum = 10,
        Title = "##42641603",
        Desc = "##44181934",
        Reward = Table_NpcAchieve_t.Reward[17]
    },
    [80] = {
        id = 80,
        GroupID = 5,
        Type = 58,
        TargetNum = 2,
        Title = "##42641605",
        Desc = "##44181935",
        Reward = Table_NpcAchieve_t.Reward[14]
    },
    [81] = {
        id = 81,
        GroupID = 5,
        Type = 58,
        Title = "##42641607",
        Desc = "##44181936",
        Reward = Table_NpcAchieve_t.Reward[15]
    },
    [82] = {
        id = 82,
        GroupID = 5,
        Type = 58,
        Param1 = 1,
        TargetNum = 1,
        Title = "##42641609",
        Desc = "##44181937",
        Reward = Table_NpcAchieve_t.Reward[14]
    },
    [83] = {
        id = 83,
        GroupID = 5,
        Type = 58,
        Param1 = 1,
        TargetNum = 2,
        Title = "##42641611",
        Desc = "##44181938",
        Reward = Table_NpcAchieve_t.Reward[15]
    },
    [84] = {
        id = 84,
        GroupID = 5,
        Type = 59,
        Param1 = 9,
        TargetNum = 1,
        Title = "##42641613",
        Desc = "##42641614",
        Reward = Table_NpcAchieve_t.Reward[15]
    },
    [85] = {
        id = 85,
        GroupID = 5,
        Type = 59,
        Param1 = 10,
        TargetNum = 1,
        Title = "##42641615",
        Desc = "##42641616",
        Reward = Table_NpcAchieve_t.Reward[17]
    },
    [86] = {
        id = 86,
        GroupID = 6,
        Type = 54,
        TargetNum = 4200000000,
        Title = "##42641617",
        Desc = "##42641618",
        Reward = Table_NpcAchieve_t.Reward[13]
    },
    [87] = {
        id = 87,
        GroupID = 6,
        Type = 60,
        Param1 = 276614,
        TargetNum = 25,
        Title = "##42641619",
        Desc = "##42641620",
        Reward = Table_NpcAchieve_t.Reward[14]
    },
    [88] = {
        id = 88,
        GroupID = 6,
        Param1 = 276621,
        TargetNum = 500,
        Title = "##42641621",
        Desc = "##42641622",
        Reward = Table_NpcAchieve_t.Reward[14]
    },
    [89] = {
        id = 89,
        GroupID = 6,
        Type = 32,
        Param1 = 4703,
        Title = "##42641623",
        Desc = "##42641665",
        Reward = Table_NpcAchieve_t.Reward[13]
    },
    [90] = {
        id = 90,
        GroupID = 6,
        Type = 32,
        Param1 = 4706,
        Title = "##42641625",
        Desc = "##42641666",
        Reward = Table_NpcAchieve_t.Reward[13]
    },
    [91] = {
        id = 91,
        GroupID = 6,
        Type = 32,
        Param1 = 4714,
        Title = "##42641627",
        Desc = "##42641667",
        Reward = Table_NpcAchieve_t.Reward[31]
    },
    [92] = {
        id = 92,
        GroupID = 7,
        Type = 64,
        Param1 = 1,
        TargetNum = 3,
        Title = "##45910403",
        Desc = "##45910404",
        Reward = Table_NpcAchieve_t.Reward[32]
    },
    [93] = {
        id = 93,
        GroupID = 7,
        Type = 64,
        Param1 = 1,
        TargetNum = 6,
        Title = "##45910405",
        Desc = "##45910406",
        Reward = Table_NpcAchieve_t.Reward[33]
    },
    [94] = {
        id = 94,
        GroupID = 7,
        Type = 64,
        Param1 = 1,
        TargetNum = 9,
        Title = "##45910407",
        Desc = "##45910408",
        Reward = Table_NpcAchieve_t.Reward[34]
    },
    [95] = {
        id = 95,
        GroupID = 7,
        Type = 64,
        Param1 = 1,
        TargetNum = 12,
        Title = "##45910409",
        Desc = "##45910410",
        Reward = Table_NpcAchieve_t.Reward[35]
    },
    [96] = {
        id = 96,
        GroupID = 7,
        Type = 64,
        Param1 = 1,
        TargetNum = 15,
        Title = "##45910411",
        Desc = "##45910412",
        Reward = Table_NpcAchieve_t.Reward[36]
    },
    [97] = {
        id = 97,
        GroupID = 8,
        Type = 64,
        Param1 = 2,
        TargetNum = 3,
        Title = "##45910413",
        Desc = "##45910414",
        Reward = Table_NpcAchieve_t.Reward[37]
    },
    [98] = {
        id = 98,
        GroupID = 8,
        Type = 64,
        Param1 = 2,
        TargetNum = 6,
        Title = "##45910415",
        Desc = "##45910416",
        Reward = Table_NpcAchieve_t.Reward[38]
    },
    [99] = {
        id = 99,
        GroupID = 8,
        Type = 64,
        Param1 = 2,
        TargetNum = 9,
        Title = "##45910417",
        Desc = "##45910418",
        Reward = Table_NpcAchieve_t.Reward[39]
    },
    [100] = {
        id = 100,
        GroupID = 8,
        Type = 64,
        Param1 = 2,
        TargetNum = 12,
        Title = "##45910419",
        Desc = "##45910420",
        Reward = Table_NpcAchieve_t.Reward[40]
    },
    [101] = {
        id = 101,
        GroupID = 8,
        Type = 64,
        Param1 = 2,
        TargetNum = 15,
        Title = "##45910421",
        Desc = "##45910422",
        Reward = Table_NpcAchieve_t.Reward[41]
    },
    [102] = {
        id = 102,
        GroupID = 9,
        Type = 64,
        Param1 = 3,
        TargetNum = 3,
        Title = "##45910423",
        Desc = "##45910424",
        Reward = Table_NpcAchieve_t.Reward[42]
    },
    [103] = {
        id = 103,
        GroupID = 9,
        Type = 64,
        Param1 = 3,
        TargetNum = 6,
        Title = "##45910425",
        Desc = "##45910426",
        Reward = Table_NpcAchieve_t.Reward[43]
    },
    [104] = {
        id = 104,
        GroupID = 9,
        Type = 64,
        Param1 = 3,
        TargetNum = 9,
        Title = "##45910427",
        Desc = "##45910428",
        Reward = Table_NpcAchieve_t.Reward[44]
    },
    [105] = {
        id = 105,
        GroupID = 9,
        Type = 64,
        Param1 = 3,
        TargetNum = 12,
        Title = "##45910429",
        Desc = "##45910430",
        Reward = Table_NpcAchieve_t.Reward[45]
    },
    [106] = {
        id = 106,
        GroupID = 9,
        Type = 64,
        Param1 = 3,
        TargetNum = 15,
        Title = "##45910431",
        Desc = "##45910432",
        Reward = Table_NpcAchieve_t.Reward[46]
    }
}
local cell_mt = {
    __index = {
        Condition = _EmptyTable,
        Desc = "##42641557",
        GroupID = 1,
        Reward = _EmptyTable,
        TargetNum = 5,
        Title = "##42635655",
        Type = 61,
        id = 1
    }
}
for _, d in pairs(Table_NpcAchieve) do
    setmetatable(d, cell_mt)
end
