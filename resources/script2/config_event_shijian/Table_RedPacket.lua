-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Event_ShiJian/Table_RedPacket.txt

Table_RedPacket_t = {
    channel = { { 3 }, { 3, 13 }, { 5 }, { 4 }, { 2 } },
    context = {
        { "##3481462" }, { "##2833722" }, { "##42536860" },
        { "##1211321", "##1211322", "##1211323", "##1211324", "##1211325" }, { "##1275388" },
        { "##1234556" }, { "##1275376" }, { "##1275444" }, { "##1275445" }, { "##1275446" },
        { "##1275447" },
        { "##1186642", "##1186643", "##1186644", "##1207868", "##1207869", "##1207870" }
    },
    multi_item = {
        {
            { group_count = 34, highlight = 1, item_count = 10, itemid = 5030, order = 1 },
            { group_count = 33, item_count = 10, itemid = 5026, order = 2 },
            { group_count = 33, item_count = 10, itemid = 5027, order = 3 },
            { group_count = 2500, item_count = 10000, itemid = 100, order = 4 }
        },
        {
            { group_count = 20, highlight = 1, item_count = 5, itemid = 7300, order = 1 },
            { group_count = 5, highlight = 1, item_count = 1, itemid = 3006025, order = 2 },
            { group_count = 25, item_count = 20, itemid = 135, order = 3 },
            { group_count = 25, item_count = 12, itemid = 12571, order = 4 },
            { group_count = 25, item_count = 12, itemid = 12572, order = 5 },
            { group_count = 2000, item_count = 10000, itemid = 100, order = 6 }
        },
        {
            { group_count = 10, highlight = 1, item_count = 1, itemid = 380050, order = 1 },
            { group_count = 15, highlight = 1, item_count = 1, itemid = 380030, order = 2 },
            { group_count = 20, item_count = 1, itemid = 380020, order = 3 },
            { group_count = 40, item_count = 1, itemid = 380010, order = 4 },
            { group_count = 20, item_count = 1, itemid = 381000, order = 5 },
            { group_count = 1500, item_count = 10000, itemid = 100, order = 6 }
        },
        {
            { group_count = 25, highlight = 1, item_count = 2, itemid = 5930, order = 1 },
            { group_count = 25, item_count = 10, itemid = 5027, order = 2 },
            { group_count = 25, item_count = 10, itemid = 5026, order = 3 },
            { group_count = 25, item_count = 10, itemid = 5030, order = 4 },
            { group_count = 2500, item_count = 10000, itemid = 100, order = 5 }
        },
        {
            { group_count = 6, highlight = 1, item_count = 1, itemid = 7162, order = 1 },
            { group_count = 10, highlight = 1, item_count = 2, itemid = 6756, order = 2 },
            { group_count = 20, item_count = 12, itemid = 6755, order = 3 },
            { group_count = 1000, item_count = 10000, itemid = 100, order = 4 }
        },
        {
            { group_count = 30, highlight = 1, item_count = 2, itemid = 3720, order = 1 },
            { group_count = 20, highlight = 1, item_count = 1, itemid = 3003080, order = 2 },
            { group_count = 500, item_count = 100, itemid = 156, order = 3 },
            { group_count = 2500, item_count = 10000, itemid = 100, order = 4 }
        },
        {
            { group_count = 25, highlight = 1, item_count = 100, itemid = 52836, order = 1 },
            { group_count = 25, item_count = 100, itemid = 52835, order = 2 },
            { group_count = 1500, item_count = 10000, itemid = 100, order = 3 }
        }
    },
    reward = {
        { { 8038, 1 } }, { { 3003080, 30 }, { 156, 300 }, { 5551, 30 } },
        { { 3003080, 20 }, { 156, 200 }, { 5551, 20 } }, { { 3003080, 10 }, { 156, 100 } }
    },
    thanksContext = {
        { "##1234557", "##1234558", "##1234559", "##1234560" },
        { "##1207891", "##1207892", "##1207893", "##1207894", "##1207895" }
    },
    totalMoneyLimit = {
        { 20000000, 20000000 }, { 50000000, 50000000 }, { 150000, 150000 }, { 300000, 300000 },
        { 400000, 400000 }, { 35000000, 35000000 }, { 60000000, 60000000 }, { 80000000, 80000000 },
        { 100000, 100000 }, { 200, 200 }, { 500, 500 }, { 1888, 1888 }, { 200000, 200000 },
        { 1000, 1000 }, { 800, 800 }, { 750, 750 }, { 400, 400 }, { 2500, 2500 },
        { 25000000, 25000000 }, { 30, 30 }, { 40, 40 }, { 50, 50 }, { 36, 36 }, { 1000000, 1000000 },
        { 10, 10 }
    },
    totalNumLimit = {
        { 20, 100 }, { 1, 100 }, { 10, 10 }, { 30, 100 }, { 50, 100 }, { 80, 100 }, { 30, 30 },
        { 20, 20 }, { 1, 10 }, { 1, 1 }, { 6, 6 }
    }
}
Table_RedPacket = {
    [8019] = {
        id = 8019,
        returnItem = 8039,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        reward = Table_RedPacket_t.reward[1],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[7],
        hideContext = 1,
        context = Table_RedPacket_t.context[7],
        source = "gvg"
    },
    [8020] = {
        id = 8020,
        returnItem = 8040,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        reward = Table_RedPacket_t.reward[1],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[8],
        hideContext = 1,
        context = Table_RedPacket_t.context[7],
        source = "gvg"
    },
    [8021] = {
        id = 8021,
        returnItem = 8041,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        reward = Table_RedPacket_t.reward[1],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        hideContext = 1,
        context = Table_RedPacket_t.context[7],
        source = "gvg"
    },
    [8022] = {
        id = 8022,
        returnItem = 8042,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        moneyID = 5030,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[14],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[7],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8023] = {
        id = 8023,
        returnItem = 8043,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        moneyID = 5026,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[10],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[7],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8024] = {
        id = 8024,
        returnItem = 8044,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        moneyID = 5027,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[10],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[7],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8025] = {
        id = 8025,
        returnItem = 8045,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        moneyID = 135,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[15],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[7],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8026] = {
        id = 8026,
        returnItem = 8046,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        moneyID = 12571,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[16],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[7],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8027] = {
        id = 8027,
        returnItem = 8047,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        moneyID = 12572,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[17],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[7],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8028] = {
        id = 8028,
        returnItem = 8048,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        moneyID = 52835,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[18],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[7],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8029] = {
        id = 8029,
        returnItem = 8049,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[19],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[7],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8030] = {
        id = 8030,
        returnItem = 8050,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        moneyID = 52836,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[15],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[8],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8031] = {
        id = 8031,
        returnItem = 8051,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        moneyID = 5930,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[20],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[8],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8032] = {
        id = 8032,
        returnItem = 8052,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        moneyID = 381000,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[21],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[8],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8033] = {
        id = 8033,
        returnItem = 8053,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        moneyID = 7300,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[22],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[8],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8034] = {
        id = 8034,
        returnItem = 8054,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        moneyID = 6755,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[10],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[8],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8035] = {
        id = 8035,
        returnItem = 8055,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        moneyID = 3720,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[23],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[8],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8106] = {
        id = 8106,
        returnItem = 8112,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        multi_item = Table_RedPacket_t.multi_item[2],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[2],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8107] = {
        id = 8107,
        returnItem = 8113,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        multi_item = Table_RedPacket_t.multi_item[3],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[2],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8108] = {
        id = 8108,
        returnItem = 8114,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        multi_item = Table_RedPacket_t.multi_item[4],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[2],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8109] = {
        id = 8109,
        returnItem = 8115,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        multi_item = Table_RedPacket_t.multi_item[5],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[2],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8110] = {
        id = 8110,
        returnItem = 8116,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        multi_item = Table_RedPacket_t.multi_item[6],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[2],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8111] = {
        id = 8111,
        returnItem = 8117,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        multi_item = Table_RedPacket_t.multi_item[7],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[2],
        hideContext = 1,
        context = Table_RedPacket_t.context[5],
        source = "gvg"
    },
    [8281] = {
        id = 8281,
        channel = Table_RedPacket_t.channel[2],
        multi_item = Table_RedPacket_t.multi_item[2],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[2],
        hideContext = 1,
        context = Table_RedPacket_t.context[2],
        source = "gvg_new"
    },
    [8282] = {
        id = 8282,
        channel = Table_RedPacket_t.channel[2],
        multi_item = Table_RedPacket_t.multi_item[3],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[2],
        hideContext = 1,
        context = Table_RedPacket_t.context[2],
        source = "gvg_new"
    },
    [8283] = {
        id = 8283,
        channel = Table_RedPacket_t.channel[2],
        multi_item = Table_RedPacket_t.multi_item[4],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[2],
        hideContext = 1,
        context = Table_RedPacket_t.context[2],
        source = "gvg_new"
    },
    [8284] = {
        id = 8284,
        channel = Table_RedPacket_t.channel[2],
        multi_item = Table_RedPacket_t.multi_item[5],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[2],
        hideContext = 1,
        context = Table_RedPacket_t.context[2],
        source = "gvg_new"
    },
    [8285] = {
        id = 8285,
        channel = Table_RedPacket_t.channel[2],
        multi_item = Table_RedPacket_t.multi_item[6],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[2],
        hideContext = 1,
        context = Table_RedPacket_t.context[2],
        source = "gvg_new"
    },
    [8286] = {
        id = 8286,
        channel = Table_RedPacket_t.channel[2],
        multi_item = Table_RedPacket_t.multi_item[7],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[2],
        hideContext = 1,
        context = Table_RedPacket_t.context[2],
        source = "gvg_new"
    },
    [8327] = {
        id = 8327,
        channel = Table_RedPacket_t.channel[2],
        multi_item = Table_RedPacket_t.multi_item[1],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[2],
        hideContext = 1,
        context = Table_RedPacket_t.context[2],
        source = "gvg_new"
    },
    [3005458] = {
        id = 3005458,
        channel = Table_RedPacket_t.channel[3],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[9],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2],
        source = "##2833808"
    },
    [3006061] = {
        id = 3006061,
        channel = Table_RedPacket_t.channel[3],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[9],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2],
        source = "##2833808"
    },
    [3006062] = {
        id = 3006062,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[9],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2],
        source = "##2833808"
    },
    [3006412] = {
        id = 3006412,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 151,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[10],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[4],
        context = Table_RedPacket_t.context[6],
        thanksContext = Table_RedPacket_t.thanksContext[1],
        source = "##2833811",
        GuildBind = 1
    },
    [3006413] = {
        id = 3006413,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 151,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[11],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[5],
        context = Table_RedPacket_t.context[6],
        thanksContext = Table_RedPacket_t.thanksContext[1],
        source = "##2833811",
        GuildBind = 1
    },
    [3006414] = {
        id = 3006414,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 151,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[12],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[6],
        context = Table_RedPacket_t.context[6],
        thanksContext = Table_RedPacket_t.thanksContext[1],
        source = "##2833811",
        GuildBind = 1
    },
    [3006901] = {
        id = 3006901,
        channel = Table_RedPacket_t.channel[3],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[9],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2],
        source = "##2833808"
    },
    [3006902] = {
        id = 3006902,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[9],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2],
        source = "##2833808"
    },
    [3007523] = {
        id = 3007523,
        returnItem = 3007772,
        channel = Table_RedPacket_t.channel[3],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[9],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2],
        source = "##2833808"
    },
    [3007524] = {
        id = 3007524,
        returnItem = 3007773,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[9],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2],
        source = "##2833808"
    },
    [3007730] = {
        id = 3007730,
        returnItem = 3007735,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        reward = Table_RedPacket_t.reward[2],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[9],
        hideContext = 1,
        context = Table_RedPacket_t.context[8],
        thanksContext = Table_RedPacket_t.thanksContext[1]
    },
    [3007731] = {
        id = 3007731,
        returnItem = 3007736,
        channel = Table_RedPacket_t.channel[2],
        target = 3,
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[24],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[9],
        context = Table_RedPacket_t.context[9],
        thanksContext = Table_RedPacket_t.thanksContext[1]
    },
    [3007732] = {
        id = 3007732,
        returnItem = 3007737,
        channel = Table_RedPacket_t.channel[4],
        target = 1,
        reward = Table_RedPacket_t.reward[3],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[10],
        context = Table_RedPacket_t.context[10],
        thanksContext = Table_RedPacket_t.thanksContext[1]
    },
    [3007733] = {
        id = 3007733,
        returnItem = 3007738,
        channel = Table_RedPacket_t.channel[1],
        target = 2,
        reward = Table_RedPacket_t.reward[4],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[10],
        hideContext = 1,
        context = Table_RedPacket_t.context[11],
        thanksContext = Table_RedPacket_t.thanksContext[1]
    },
    [3007734] = {
        id = 3007734,
        returnItem = 3007739,
        channel = Table_RedPacket_t.channel[5],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[24],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[11],
        context = Table_RedPacket_t.context[12],
        thanksContext = Table_RedPacket_t.thanksContext[1]
    },
    [3007991] = {
        id = 3007991,
        returnItem = 3007997,
        channel = Table_RedPacket_t.channel[3],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[13],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2]
    },
    [3007992] = {
        id = 3007992,
        returnItem = 3007998,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[13],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2]
    },
    [3008291] = {
        id = 3008291,
        returnItem = 3008298,
        channel = Table_RedPacket_t.channel[3],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[13],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2]
    },
    [3008292] = {
        id = 3008292,
        returnItem = 3008299,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[13],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2]
    },
    [3009371] = {
        id = 3009371,
        returnItem = 3009375,
        channel = Table_RedPacket_t.channel[3],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[13],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2]
    },
    [3009372] = {
        id = 3009372,
        returnItem = 3009376,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[13],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2]
    },
    [3011560] = {
        id = 3011560,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 152,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[10],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[1],
        context = Table_RedPacket_t.context[6],
        thanksContext = Table_RedPacket_t.thanksContext[1],
        GuildBind = 1
    },
    [3011561] = {
        id = 3011561,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 152,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[11],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[1],
        context = Table_RedPacket_t.context[6],
        thanksContext = Table_RedPacket_t.thanksContext[1],
        GuildBind = 1
    },
    [3011831] = {
        id = 3011831,
        returnItem = 3011835,
        channel = Table_RedPacket_t.channel[3],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[13],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2]
    },
    [3011832] = {
        id = 3011832,
        returnItem = 3011836,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[13],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2]
    },
    [3012620] = {
        id = 3012620,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 140,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[3],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[1],
        context = Table_RedPacket_t.context[3],
        thanksContext = Table_RedPacket_t.thanksContext[1],
        GuildBind = 1
    },
    [3012621] = {
        id = 3012621,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 140,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[4],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[1],
        context = Table_RedPacket_t.context[3],
        thanksContext = Table_RedPacket_t.thanksContext[1],
        GuildBind = 1
    },
    [3012622] = {
        id = 3012622,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 140,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[5],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[1],
        context = Table_RedPacket_t.context[3],
        thanksContext = Table_RedPacket_t.thanksContext[1],
        GuildBind = 1
    },
    [3012623] = {
        id = 3012623,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[6],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[1],
        context = Table_RedPacket_t.context[3],
        thanksContext = Table_RedPacket_t.thanksContext[1],
        GuildBind = 1
    },
    [3012624] = {
        id = 3012624,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[7],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[1],
        context = Table_RedPacket_t.context[3],
        thanksContext = Table_RedPacket_t.thanksContext[1],
        GuildBind = 1
    },
    [3012625] = {
        id = 3012625,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[8],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[1],
        context = Table_RedPacket_t.context[3],
        thanksContext = Table_RedPacket_t.thanksContext[1],
        GuildBind = 1
    },
    [3012711] = {
        id = 3012711,
        returnItem = 3012714,
        channel = Table_RedPacket_t.channel[3],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[13],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2]
    },
    [3012712] = {
        id = 3012712,
        returnItem = 3012715,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[13],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2]
    },
    [3013901] = {
        id = 3013901,
        returnItem = 3013904,
        channel = Table_RedPacket_t.channel[3],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[13],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2]
    },
    [3013902] = {
        id = 3013902,
        returnItem = 3013905,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[13],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2]
    },
    [3043066] = {
        id = 3043066,
        returnItem = 3043074,
        channel = Table_RedPacket_t.channel[3],
        moneyID = 3043062,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[25],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2]
    },
    [3043067] = {
        id = 3043067,
        returnItem = 3043072,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[13],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2]
    },
    [3043068] = {
        id = 3043068,
        returnItem = 3043073,
        channel = Table_RedPacket_t.channel[3],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[13],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2]
    },
    [10000133] = {
        channel = Table_RedPacket_t.channel[1],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[1],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[1],
        context = Table_RedPacket_t.context[1],
        thanksContext = Table_RedPacket_t.thanksContext[1],
        GuildBind = 1
    },
    [10000134] = {
        id = 10000134,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[2],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[1],
        context = Table_RedPacket_t.context[1],
        thanksContext = Table_RedPacket_t.thanksContext[1],
        GuildBind = 1
    },
    [10000333] = {
        id = 10000333,
        channel = Table_RedPacket_t.channel[3],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[13],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2]
    },
    [10000334] = {
        id = 10000334,
        channel = Table_RedPacket_t.channel[1],
        moneyID = 100,
        totalMoneyLimit = Table_RedPacket_t.totalMoneyLimit[13],
        totalNumLimit = Table_RedPacket_t.totalNumLimit[3],
        context = Table_RedPacket_t.context[4],
        thanksContext = Table_RedPacket_t.thanksContext[2]
    }
}
local cell_mt = {
    __index = {
        channel = _EmptyTable,
        context = _EmptyTable,
        id = 10000133,
        multi_item = _EmptyTable,
        redPacketType = 1,
        reward = _EmptyTable,
        source = "",
        thanksContext = _EmptyTable,
        totalMoneyLimit = _EmptyTable,
        totalNumLimit = _EmptyTable
    }
}
for _, d in pairs(Table_RedPacket) do
    setmetatable(d, cell_mt)
end
