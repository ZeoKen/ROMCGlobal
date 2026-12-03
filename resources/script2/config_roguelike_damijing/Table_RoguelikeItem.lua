-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Roguelike_DaMiJing/Table_RoguelikeItem.txt

Table_RoguelikeItem_t = {
    PassiveEffect = {
        { action = "room_buff", buffids = { 166500 }, type = "rogue_item_effect" },
        { action = "room_buff", buffids = { 166510 }, type = "rogue_item_effect" },
        { action = "room_buff", buffids = { 166520 }, type = "rogue_item_effect" },
        { action = "raid_buff", buffids = { 166530 }, type = "rogue_item_effect" },
        { action = "room_buff", buffids = { 166540 }, type = "rogue_item_effect" },
        { action = "raid_buff", buffids = { 166550 }, type = "rogue_item_effect" },
        {
            action = "room_buff",
            buffids = { 166560 },
            room_type = { 3, 4, 5 },
            type = "rogue_item_effect"
        },
        { action = "add_shop_count", num = 1, type = "rogue_item_effect" },
        { action = "add_shop_count", num = 2, type = "rogue_item_effect" },
        { action = "add_shop_count", num = 3, type = "rogue_item_effect" },
        { action = "add_shop_count", num = 4, type = "rogue_item_effect" },
        { action = "add_shop_count", num = 5, type = "rogue_item_effect" },
        { action = "room_buff", buffids = { 166570 }, type = "rogue_item_effect" },
        { action = "room_buff", buffids = { 166580 }, type = "rogue_item_effect" },
        { action = "extra_level", type = "rogue_item_effect" },
        { action = "room_buff", buffids = { 166590 }, type = "rogue_item_effect" },
        { action = "room_buff", buffids = { 166600 }, type = "rogue_item_effect" },
        { action = "extra_coin", num = 5, type = "rogue_item_effect" },
        { action = "extra_coin", num = 10, type = "rogue_item_effect" },
        { action = "extra_coin", num = 15, type = "rogue_item_effect" },
        { action = "extra_coin", num = 20, type = "rogue_item_effect" },
        { action = "extra_coin", num = 25, type = "rogue_item_effect" },
        {
            action = "room_buff",
            buffids = { 166610 },
            room_type = { 3, 4, 5 },
            type = "rogue_item_effect"
        },
        { action = "raid_buff", buffids = { 165734 }, type = "rogue_item_effect" },
        { action = "raid_buff", buffids = { 166615 }, type = "rogue_item_effect" },
        { action = "raid_buff", buffids = { 166616 }, type = "rogue_item_effect" },
        { action = "raid_buff", buffids = { 166618 }, type = "rogue_item_effect" },
        { action = "unlockroom", type = "rogue_item_effect" },
        { action = "raid_buff", buffids = { 166619 }, type = "rogue_item_effect" },
        { action = "extra_key_effect", to_shopuseitem = 1, type = "rogue_item_effect" },
        { action = "extra_key_effect", to_coin = 100, type = "rogue_item_effect" },
        { action = "extra_key_effect", to_itemlv = 1, type = "rogue_item_effect" },
        { action = "raid_buff", buffids = { 166620 }, type = "rogue_item_effect" }
    },
    UseEffect = {
        { id = 74500005, type = "client_useskill" }, { ids = { 165870, 165785 }, type = "addbuff" },
        { action = "del_scene_effect", type = "rogue_item_effect" },
        { ids = { 165880, 165787 }, type = "addbuff" }, { id = 74490001, type = "client_useskill" },
        { action = "goroom", room_type = 7, type = "rogue_item_effect" },
        { id = 165900, type = "addbuff" }, { ids = { 165920, 165791 }, type = "addbuff" },
        { action = "unlockroom", type = "rogue_item_effect" }, { id = 165940, type = "addbuff" },
        { id = 165941, type = "addbuff" },
        {
            behavior = 3,
            disappeartime = 1800,
            id = 280122,
            life = 1,
            num = 5,
            range = 3,
            search = 10,
            type = "summon"
        },
        { ids = { 165950, 165793 }, type = "addbuff" },
        { ids = { 166581, 166582 }, type = "addbuff" }, { hptype = 2, hpvalue = 50, type = "heal" },
        { id = 165751, type = "addbuff" }, { ids = { 130, 131 }, type = "addbuff" },
        { hptype = 2, hpvalue = 30, sptype = 2, spvalue = 30, type = "heal" }
    }
}
Table_RoguelikeItem = {
    [1] = { ItemID = 5901, Name = "##137912", UseEffect = Table_RoguelikeItem_t.UseEffect[1] },
    [2] = { id = 2, PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[1] },
    [3] = { id = 3, Level = 2, PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[1] },
    [4] = { id = 4, Level = 3, PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[1] },
    [5] = { id = 5, Level = 4, PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[1] },
    [6] = { id = 6, Level = 5, PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[1] },
    [7] = {
        id = 7,
        ItemID = 5903,
        Name = "##137827",
        UseEffect = Table_RoguelikeItem_t.UseEffect[2]
    },
    [8] = {
        id = 8,
        ItemID = 5904,
        Name = "##138057",
        UseEffect = Table_RoguelikeItem_t.UseEffect[3]
    },
    [9] = {
        id = 9,
        ItemID = 5905,
        Name = "##137992",
        UseEffect = Table_RoguelikeItem_t.UseEffect[4]
    },
    [10] = {
        id = 10,
        ItemID = 5906,
        Name = "##138140",
        UseEffect = Table_RoguelikeItem_t.UseEffect[5]
    },
    [11] = {
        id = 11,
        ItemID = 5907,
        Name = "##138052",
        UseEffect = Table_RoguelikeItem_t.UseEffect[6]
    },
    [12] = {
        id = 12,
        ItemID = 5908,
        Name = "##138105",
        UseEffect = Table_RoguelikeItem_t.UseEffect[7]
    },
    [13] = {
        id = 13,
        ItemID = 5909,
        Name = "##137949",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[2]
    },
    [14] = {
        id = 14,
        ItemID = 5909,
        Name = "##137949",
        Level = 2,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[2]
    },
    [15] = {
        id = 15,
        ItemID = 5909,
        Name = "##137949",
        Level = 3,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[2]
    },
    [16] = {
        id = 16,
        ItemID = 5909,
        Name = "##137949",
        Level = 4,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[2]
    },
    [17] = {
        id = 17,
        ItemID = 5909,
        Name = "##137949",
        Level = 5,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[2]
    },
    [18] = {
        id = 18,
        ItemID = 5910,
        Name = "##138120",
        UseEffect = Table_RoguelikeItem_t.UseEffect[8],
        CDTime = 10
    },
    [19] = {
        id = 19,
        ItemID = 5911,
        Name = "##125870",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[3]
    },
    [20] = {
        id = 20,
        ItemID = 5911,
        Name = "##125870",
        Level = 2,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[3]
    },
    [21] = {
        id = 21,
        ItemID = 5911,
        Name = "##125870",
        Level = 3,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[3]
    },
    [22] = {
        id = 22,
        ItemID = 5911,
        Name = "##125870",
        Level = 4,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[3]
    },
    [23] = {
        id = 23,
        ItemID = 5911,
        Name = "##125870",
        Level = 5,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[3]
    },
    [24] = {
        id = 24,
        ItemID = 5912,
        Name = "##137879",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[4]
    },
    [25] = {
        id = 25,
        ItemID = 5912,
        Name = "##137879",
        Level = 2,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[4]
    },
    [26] = {
        id = 26,
        ItemID = 5912,
        Name = "##137879",
        Level = 3,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[4]
    },
    [27] = {
        id = 27,
        ItemID = 5912,
        Name = "##137879",
        Level = 4,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[4]
    },
    [28] = {
        id = 28,
        ItemID = 5912,
        Name = "##137879",
        Level = 5,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[4]
    },
    [29] = {
        id = 29,
        ItemID = 5913,
        Name = "##138161",
        UseEffect = Table_RoguelikeItem_t.UseEffect[9]
    },
    [30] = {
        id = 30,
        ItemID = 5914,
        Name = "##137996",
        UseEffect = Table_RoguelikeItem_t.UseEffect[10]
    },
    [31] = {
        id = 31,
        ItemID = 5915,
        Name = "##137956",
        UseEffect = Table_RoguelikeItem_t.UseEffect[11]
    },
    [32] = {
        id = 32,
        ItemID = 5916,
        Name = "##137822",
        UseEffect = Table_RoguelikeItem_t.UseEffect[12]
    },
    [33] = {
        id = 33,
        ItemID = 5917,
        Name = "##138005",
        UseEffect = Table_RoguelikeItem_t.UseEffect[13]
    },
    [34] = {
        id = 34,
        ItemID = 5940,
        Name = "##304512",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[5]
    },
    [35] = {
        id = 35,
        ItemID = 5940,
        Name = "##304512",
        Level = 2,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[5]
    },
    [36] = {
        id = 36,
        ItemID = 5940,
        Name = "##304512",
        Level = 3,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[5]
    },
    [37] = {
        id = 37,
        ItemID = 5940,
        Name = "##304512",
        Level = 4,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[5]
    },
    [38] = {
        id = 38,
        ItemID = 5940,
        Name = "##304512",
        Level = 5,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[5]
    },
    [39] = {
        id = 39,
        ItemID = 5941,
        Name = "##304510",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[6]
    },
    [40] = {
        id = 40,
        ItemID = 5941,
        Name = "##304510",
        Level = 2,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[6]
    },
    [41] = {
        id = 41,
        ItemID = 5941,
        Name = "##304510",
        Level = 3,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[6]
    },
    [42] = {
        id = 42,
        ItemID = 5941,
        Name = "##304510",
        Level = 4,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[6]
    },
    [43] = {
        id = 43,
        ItemID = 5941,
        Name = "##304510",
        Level = 5,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[6]
    },
    [44] = {
        id = 44,
        ItemID = 5942,
        Name = "##304528",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[7]
    },
    [45] = {
        id = 45,
        ItemID = 5942,
        Name = "##304528",
        Level = 2,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[7]
    },
    [46] = {
        id = 46,
        ItemID = 5942,
        Name = "##304528",
        Level = 3,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[7]
    },
    [47] = {
        id = 47,
        ItemID = 5942,
        Name = "##304528",
        Level = 4,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[7]
    },
    [48] = {
        id = 48,
        ItemID = 5942,
        Name = "##304528",
        Level = 5,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[7]
    },
    [49] = {
        id = 49,
        ItemID = 5943,
        Name = "##304514",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[8]
    },
    [50] = {
        id = 50,
        ItemID = 5943,
        Name = "##304514",
        Level = 2,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[9]
    },
    [51] = {
        id = 51,
        ItemID = 5943,
        Name = "##304514",
        Level = 3,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[10]
    },
    [52] = {
        id = 52,
        ItemID = 5943,
        Name = "##304514",
        Level = 4,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[11]
    },
    [53] = {
        id = 53,
        ItemID = 5943,
        Name = "##304514",
        Level = 5,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[12]
    },
    [54] = {
        id = 54,
        ItemID = 5944,
        Name = "##304499",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[13]
    },
    [55] = {
        id = 55,
        ItemID = 5944,
        Name = "##304499",
        Level = 2,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[13]
    },
    [56] = {
        id = 56,
        ItemID = 5944,
        Name = "##304499",
        Level = 3,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[13]
    },
    [57] = {
        id = 57,
        ItemID = 5944,
        Name = "##304499",
        Level = 4,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[13]
    },
    [58] = {
        id = 58,
        ItemID = 5944,
        Name = "##304499",
        Level = 5,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[13]
    },
    [59] = {
        id = 59,
        ItemID = 5945,
        Name = "##304450",
        UseEffect = Table_RoguelikeItem_t.UseEffect[14],
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[14]
    },
    [60] = {
        id = 60,
        ItemID = 5946,
        Name = "##304441",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[15]
    },
    [61] = {
        id = 61,
        ItemID = 5947,
        Name = "##304419",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[16]
    },
    [62] = {
        id = 62,
        ItemID = 5948,
        Name = "##304459",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[17]
    },
    [63] = {
        id = 63,
        ItemID = 5918,
        Name = "##126338",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[18]
    },
    [64] = {
        id = 64,
        ItemID = 5918,
        Name = "##126338",
        Level = 2,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[19]
    },
    [65] = {
        id = 65,
        ItemID = 5918,
        Name = "##126338",
        Level = 3,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[20]
    },
    [66] = {
        id = 66,
        ItemID = 5918,
        Name = "##126338",
        Level = 4,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[21]
    },
    [67] = {
        id = 67,
        ItemID = 5918,
        Name = "##126338",
        Level = 5,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[22]
    },
    [68] = {
        id = 68,
        ItemID = 5919,
        Name = "##245455",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[23]
    },
    [69] = {
        id = 69,
        ItemID = 5919,
        Name = "##245455",
        Level = 2,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[23]
    },
    [70] = {
        id = 70,
        ItemID = 5919,
        Name = "##245455",
        Level = 3,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[23]
    },
    [71] = {
        id = 71,
        ItemID = 5919,
        Name = "##245455",
        Level = 4,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[23]
    },
    [72] = {
        id = 72,
        ItemID = 5919,
        Name = "##245455",
        Level = 5,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[23]
    },
    [73] = {
        id = 73,
        ItemID = 5920,
        Name = "##245457",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[24]
    },
    [74] = {
        id = 74,
        ItemID = 5920,
        Name = "##245457",
        Level = 2,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[24]
    },
    [75] = {
        id = 75,
        ItemID = 5920,
        Name = "##245457",
        Level = 3,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[24]
    },
    [76] = {
        id = 76,
        ItemID = 5920,
        Name = "##245457",
        Level = 4,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[24]
    },
    [77] = {
        id = 77,
        ItemID = 5920,
        Name = "##245457",
        Level = 5,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[24]
    },
    [78] = {
        id = 78,
        ItemID = 5921,
        Name = "##126026",
        UseEffect = Table_RoguelikeItem_t.UseEffect[15]
    },
    [79] = {
        id = 79,
        ItemID = 5922,
        Name = "##113513",
        UseEffect = Table_RoguelikeItem_t.UseEffect[16]
    },
    [80] = {
        id = 80,
        ItemID = 5923,
        Name = "##113661",
        UseEffect = Table_RoguelikeItem_t.UseEffect[17]
    },
    [81] = {
        id = 81,
        ItemID = 5925,
        Name = "##1101538",
        UseEffect = Table_RoguelikeItem_t.UseEffect[18]
    },
    [82] = {
        id = 82,
        ItemID = 5980,
        Name = "##1101254",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[25]
    },
    [83] = {
        id = 83,
        ItemID = 5980,
        Name = "##1101254",
        Level = 2,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[25]
    },
    [84] = {
        id = 84,
        ItemID = 5980,
        Name = "##1101254",
        Level = 3,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[25]
    },
    [85] = {
        id = 85,
        ItemID = 5980,
        Name = "##1101254",
        Level = 4,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[25]
    },
    [86] = {
        id = 86,
        ItemID = 5980,
        Name = "##1101254",
        Level = 5,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[25]
    },
    [87] = {
        id = 87,
        ItemID = 5981,
        Name = "##1101256",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[26]
    },
    [88] = {
        id = 88,
        ItemID = 5981,
        Name = "##1101256",
        Level = 2,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[26]
    },
    [89] = {
        id = 89,
        ItemID = 5981,
        Name = "##1101256",
        Level = 3,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[26]
    },
    [90] = {
        id = 90,
        ItemID = 5981,
        Name = "##1101256",
        Level = 4,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[26]
    },
    [91] = {
        id = 91,
        ItemID = 5981,
        Name = "##1101256",
        Level = 5,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[26]
    },
    [92] = {
        id = 92,
        ItemID = 5984,
        Name = "##1101258",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[27]
    },
    [93] = {
        id = 93,
        ItemID = 5984,
        Name = "##1101258",
        Level = 2,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[27]
    },
    [94] = {
        id = 94,
        ItemID = 5984,
        Name = "##1101258",
        Level = 3,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[27]
    },
    [95] = {
        id = 95,
        ItemID = 5984,
        Name = "##1101258",
        Level = 4,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[27]
    },
    [96] = {
        id = 96,
        ItemID = 5984,
        Name = "##1101258",
        Level = 5,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[27]
    },
    [97] = {
        id = 97,
        ItemID = 5985,
        Name = "##1101260",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[28],
        NoConsume = 1
    },
    [98] = {
        id = 98,
        ItemID = 5986,
        Name = "##1101262",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[29]
    },
    [99] = {
        id = 99,
        ItemID = 5986,
        Name = "##1101262",
        Level = 2,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[29]
    },
    [100] = {
        id = 100,
        ItemID = 5986,
        Name = "##1101262",
        Level = 3,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[29]
    },
    [101] = {
        id = 101,
        ItemID = 5986,
        Name = "##1101262",
        Level = 4,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[29]
    },
    [102] = {
        id = 102,
        ItemID = 5986,
        Name = "##1101262",
        Level = 5,
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[29]
    },
    [103] = {
        id = 103,
        ItemID = 5987,
        Name = "##1101264",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[30]
    },
    [104] = {
        id = 104,
        ItemID = 5988,
        Name = "##1101266",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[31]
    },
    [105] = {
        id = 105,
        ItemID = 5989,
        Name = "##1101268",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[32]
    },
    [106] = {
        id = 106,
        ItemID = 5990,
        Name = "##1101270",
        PassiveEffect = Table_RoguelikeItem_t.PassiveEffect[33]
    }
}
local cell_mt = {
    __index = {
        ItemID = 5902,
        Level = 1,
        Name = "##138237",
        PassiveEffect = _EmptyTable,
        RepeatReturnMoney = 100,
        UseEffect = _EmptyTable,
        id = 1
    }
}
for _, d in pairs(Table_RoguelikeItem) do
    setmetatable(d, cell_mt)
end
