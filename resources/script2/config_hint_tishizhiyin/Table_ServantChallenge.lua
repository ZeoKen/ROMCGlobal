-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Hint_TiShiZhiYin/Table_ServantChallenge.txt

Table_ServantChallenge_t = {
    Goto = {
        { 8239 }, { 2095 }, { 8203 }, { 8237 }, { 8236 }, { 65 }, { 8231 }, { 8230 }, { 8220 },
        { 8191 }, { 8186 }, { 8232 }, { 8227 }, { 8189, 8190 }, { 83, 8069 }, { 2096 }, { 8192 },
        { 8240 }, { 8193 }, { 8201 }, { 2000 }, { 3015 }, { 8222 }, { 8194 }, { 8035 },
        { 8244, 6, 16, 17, 18, 23, 33, 301, 302, 303, 304, 305, 306 }, { 27 }, { 8199 }, { 8195 },
        { 8187 }, { 8235 }, { 601 }, { 8196 }, { 8197 }, { 71, 8221 }, { 8198 }, { 8188 }, { 3091 },
        { 8068 }, { 8200 }
    },
    Param = {
        { pos = 7 }, { type = 70 }, { tree_id = 4 }, { adventure_type = 6 },
        { quest_id = { 204470002 } }, { raid_ids = { 7066, 7067, 7068 } }, { quest_id = { 100100 } },
        { quest_id = { 396060019 } }, { quest_id = { 700030001, 700070001 } }, { lv = 40 },
        { quest_id = { 390010001 } }, { groupid = 9 }, { difficulty = 7 }, { type = 1 }, { lv = 50 },
        { lv = 6 }, { achieve_id = 1601002, use_process_num = 1 }, { type = { 4, 5 } },
        { groupid = 10 }, { quest_id = { 200400004 } }, { lv = 1 }, { pet_likablity = 10 },
        { quest_id = { 390020001 } }, { groupid = 11 },
        { achieve_id = 1601082, use_process_num = 1 }, { difficulty = 10002 },
        { raid_ids = { 7032 } }, { quest_id = { 205000001 } }, { adventure_type = 22 },
        { pet_level = 100 }, { lv = 8 }, { raid_ids = { 7033 } },
        {
            quest_id = {
                20940010, 20950012, 20960005, 20970010, 20980001, 20990012, 21000002, 21010006,
                21060012, 21070012, 21080012, 21090005, 21110012, 21120012, 22000012, 22040010,
                22240007, 22280010, 22330001, 22410001, 22480010, 22650010
            }
        },
        { quest_id = { 390040005 } }, { groupid = 13 }, { raid_ids = { 7038 } }
    },
    Reward = {
        { 9234301 }, { 9234302 }, { 9234303 }, { 9234304 }, { 9234305 }, { 9234306 }, { 9234307 },
        { 9234308 }, { 9234309 }, { 9234310 }, { 9234311 }, { 9234312 }, { 9234313 }, { 9234314 },
        { 9234315 }, { 9234316 }, { 9234317 }, { 9234318 }, { 9234319 }, { 9234320 }, { 9234321 },
        { 9234322 }, { 9234323 }, { 9234324 }, { 9234325 }, { 9234326 }, { 9234327 }, { 9234328 },
        { 9234329 }, { 9234330 }, { 9234331 }, { 9234332 }, { 9234333 }, { 9234334 }, { 9234335 },
        { 9234336 }, { 9234337 }, { 9234338 }, { 9234339 }, { 9234340 }, { 9234341 }, { 9234342 },
        { 9234343 }, { 9234344 }, { 9234345 }, { 9234346 }, { 9234347 }, { 9234348 }, { 9234349 },
        { 9234350 }, { 9234351 }, { 9234352 }, { 9234353 }, { 9234354 }, { 9234355 }, { 9234356 },
        { 9234357 }, { 9234358 }, { 9234359 }, { 9234360 }, { 9234361 }, { 9234362 }, { 9234363 },
        { 9234364 }, { 9234365 }, { 9234366 }, { 9234367 }, { 9234368 }, { 9234369 }, { 9234370 },
        { 9234371 }, { 9234372 }, { 9234373 }, { 9234374 }, { 9234375 }, { 9234376 }, { 9234377 },
        { 9234378 }, { 9234379 }, { 9234380 }
    }
}
Table_ServantChallenge = {
    [20001] = {
        Title = "##1243105",
        TargetType = 98,
        TargetNum = 10,
        Reward = Table_ServantChallenge_t.Reward[1],
        Goto = Table_ServantChallenge_t.Goto[1]
    },
    [20002] = {
        id = 20002,
        Title = "##1243106",
        TargetType = 102,
        Param = Table_ServantChallenge_t.Param[1],
        TargetNum = 20,
        Reward = Table_ServantChallenge_t.Reward[2],
        Goto = Table_ServantChallenge_t.Goto[2]
    },
    [20003] = {
        id = 20003,
        Title = "##1243107",
        TargetType = 18,
        Param = Table_ServantChallenge_t.Param[2],
        TargetNum = 4,
        Reward = Table_ServantChallenge_t.Reward[3],
        Goto = Table_ServantChallenge_t.Goto[3]
    },
    [20004] = {
        id = 20004,
        Title = "##1248455",
        TargetType = 104,
        Param = Table_ServantChallenge_t.Param[3],
        TargetNum = 2,
        Reward = Table_ServantChallenge_t.Reward[4],
        Goto = Table_ServantChallenge_t.Goto[4]
    },
    [20005] = {
        id = 20005,
        TargetType = 7,
        Reward = Table_ServantChallenge_t.Reward[5],
        Goto = Table_ServantChallenge_t.Goto[5]
    },
    [20006] = {
        id = 20006,
        Title = "##1253437",
        TargetType = 52,
        TargetNum = 4,
        Reward = Table_ServantChallenge_t.Reward[6],
        Goto = Table_ServantChallenge_t.Goto[6]
    },
    [20007] = {
        id = 20007,
        Title = "##1243111",
        TargetType = 21,
        Param = Table_ServantChallenge_t.Param[4],
        TargetNum = 10,
        Reward = Table_ServantChallenge_t.Reward[7],
        Goto = Table_ServantChallenge_t.Goto[7]
    },
    [20008] = {
        id = 20008,
        Title = "##1243112",
        TargetType = 99,
        TargetNum = 150,
        Reward = Table_ServantChallenge_t.Reward[8],
        Goto = Table_ServantChallenge_t.Goto[8]
    },
    [20009] = {
        id = 20009,
        Title = "##1243113",
        Param = Table_ServantChallenge_t.Param[5],
        Reward = Table_ServantChallenge_t.Reward[9],
        Goto = Table_ServantChallenge_t.Goto[9]
    },
    [20010] = {
        id = 20010,
        Title = "##1243115",
        TargetType = 95,
        Param = Table_ServantChallenge_t.Param[6],
        TargetNum = 3,
        Reward = Table_ServantChallenge_t.Reward[10],
        Goto = Table_ServantChallenge_t.Goto[10]
    },
    [20011] = {
        id = 20011,
        Day = 2,
        Title = "##1243116",
        Param = Table_ServantChallenge_t.Param[7],
        Reward = Table_ServantChallenge_t.Reward[11],
        Goto = Table_ServantChallenge_t.Goto[11]
    },
    [20012] = {
        id = 20012,
        Day = 2,
        Title = "##1248456",
        TargetType = 104,
        Param = Table_ServantChallenge_t.Param[3],
        TargetNum = 7,
        Reward = Table_ServantChallenge_t.Reward[12],
        Goto = Table_ServantChallenge_t.Goto[4]
    },
    [20013] = {
        id = 20013,
        Day = 2,
        Title = "##1243118",
        TargetType = 76,
        TargetNum = 2,
        Reward = Table_ServantChallenge_t.Reward[13],
        Goto = Table_ServantChallenge_t.Goto[12]
    },
    [20014] = {
        id = 20014,
        Day = 2,
        Title = "##1243119",
        TargetType = 60,
        TargetNum = 3,
        Reward = Table_ServantChallenge_t.Reward[14],
        Goto = Table_ServantChallenge_t.Goto[13]
    },
    [20015] = {
        id = 20015,
        Day = 2,
        Title = "##1243120",
        Param = Table_ServantChallenge_t.Param[8],
        Reward = Table_ServantChallenge_t.Reward[15],
        Goto = Table_ServantChallenge_t.Goto[14]
    },
    [20016] = {
        id = 20016,
        Day = 2,
        Title = "##311875",
        Param = Table_ServantChallenge_t.Param[9],
        Reward = Table_ServantChallenge_t.Reward[16],
        Goto = Table_ServantChallenge_t.Goto[15]
    },
    [20017] = {
        id = 20017,
        Day = 2,
        Title = "##1243122",
        TargetType = 56,
        TargetNum = 10,
        Reward = Table_ServantChallenge_t.Reward[17],
        Goto = Table_ServantChallenge_t.Goto[16]
    },
    [20018] = {
        id = 20018,
        Day = 2,
        Title = "##1243123",
        TargetType = 86,
        TargetNum = 6,
        Reward = Table_ServantChallenge_t.Reward[18],
        Goto = Table_ServantChallenge_t.Goto[17]
    },
    [20019] = {
        id = 20019,
        Day = 2,
        Title = "##1253438",
        TargetType = 25,
        TargetNum = 150,
        Reward = Table_ServantChallenge_t.Reward[19],
        Goto = Table_ServantChallenge_t.Goto[18]
    },
    [20020] = {
        id = 20020,
        Day = 2,
        Title = "##1243125",
        TargetType = 27,
        TargetNum = 20,
        Reward = Table_ServantChallenge_t.Reward[20],
        Goto = Table_ServantChallenge_t.Goto[19]
    },
    [20021] = {
        id = 20021,
        Day = 3,
        Title = "##1243126",
        TargetType = 98,
        TargetNum = 50,
        Reward = Table_ServantChallenge_t.Reward[21],
        Goto = Table_ServantChallenge_t.Goto[1]
    },
    [20022] = {
        id = 20022,
        Day = 3,
        Title = "##1243127",
        TargetType = 70,
        Param = Table_ServantChallenge_t.Param[10],
        TargetNum = 3,
        Reward = Table_ServantChallenge_t.Reward[22],
        Goto = Table_ServantChallenge_t.Goto[2]
    },
    [20023] = {
        id = 20023,
        Day = 3,
        Title = "##1243128",
        TargetType = 18,
        Param = Table_ServantChallenge_t.Param[2],
        TargetNum = 16,
        Reward = Table_ServantChallenge_t.Reward[23],
        Goto = Table_ServantChallenge_t.Goto[3]
    },
    [20024] = {
        id = 20024,
        Day = 3,
        Title = "##1243130",
        TargetType = 80,
        TargetNum = 60,
        Reward = Table_ServantChallenge_t.Reward[24],
        Goto = Table_ServantChallenge_t.Goto[20]
    },
    [20025] = {
        id = 20025,
        Day = 3,
        Title = "##1243132",
        TargetType = 38,
        TargetNum = 7,
        Reward = Table_ServantChallenge_t.Reward[25],
        Goto = Table_ServantChallenge_t.Goto[21]
    },
    [20026] = {
        id = 20026,
        Day = 3,
        Title = "##1243133",
        TargetType = 75,
        Reward = Table_ServantChallenge_t.Reward[26],
        Version = "##1056842"
    },
    [20027] = {
        id = 20027,
        Day = 3,
        Title = "##1056875",
        Param = Table_ServantChallenge_t.Param[11],
        Reward = Table_ServantChallenge_t.Reward[27],
        Goto = Table_ServantChallenge_t.Goto[22]
    },
    [20028] = {
        id = 20028,
        Day = 3,
        Title = "##1243134",
        TargetType = 65,
        TargetNum = 2,
        Reward = Table_ServantChallenge_t.Reward[28],
        Goto = Table_ServantChallenge_t.Goto[23]
    },
    [20029] = {
        id = 20029,
        Day = 3,
        Title = "##1243135",
        TargetType = 84,
        Param = Table_ServantChallenge_t.Param[12],
        TargetNum = 3,
        Reward = Table_ServantChallenge_t.Reward[29],
        Goto = Table_ServantChallenge_t.Goto[10]
    },
    [20030] = {
        id = 20030,
        Day = 3,
        Title = "##1253439",
        TargetType = 90,
        Param = Table_ServantChallenge_t.Param[13],
        Reward = Table_ServantChallenge_t.Reward[30],
        Goto = Table_ServantChallenge_t.Goto[24]
    },
    [20031] = {
        id = 20031,
        Day = 4,
        Title = "##1243137",
        TargetType = 49,
        Param = Table_ServantChallenge_t.Param[14],
        TargetNum = 100,
        Reward = Table_ServantChallenge_t.Reward[31],
        Goto = Table_ServantChallenge_t.Goto[25]
    },
    [20032] = {
        id = 20032,
        Day = 4,
        Title = "##1248457",
        TargetType = 104,
        Param = Table_ServantChallenge_t.Param[3],
        TargetNum = 14,
        Reward = Table_ServantChallenge_t.Reward[32],
        Goto = Table_ServantChallenge_t.Goto[4]
    },
    [20033] = {
        id = 20033,
        Day = 4,
        Title = "##1243139",
        TargetType = 70,
        Param = Table_ServantChallenge_t.Param[15],
        TargetNum = 5,
        Reward = Table_ServantChallenge_t.Reward[33],
        Goto = Table_ServantChallenge_t.Goto[2]
    },
    [20034] = {
        id = 20034,
        Day = 4,
        Title = "##1243140",
        TargetType = 72,
        Param = Table_ServantChallenge_t.Param[16],
        Reward = Table_ServantChallenge_t.Reward[34],
        Goto = Table_ServantChallenge_t.Goto[16]
    },
    [20035] = {
        id = 20035,
        Day = 4,
        Title = "##1243141",
        TargetType = 76,
        TargetNum = 5,
        Reward = Table_ServantChallenge_t.Reward[35],
        Goto = Table_ServantChallenge_t.Goto[12]
    },
    [20036] = {
        id = 20036,
        Day = 4,
        Title = "##1253440",
        TargetType = 6,
        Param = Table_ServantChallenge_t.Param[17],
        TargetNum = 10,
        Reward = Table_ServantChallenge_t.Reward[36],
        Goto = Table_ServantChallenge_t.Goto[26]
    },
    [20037] = {
        id = 20037,
        Day = 4,
        Title = "##1243144",
        TargetType = 30,
        TargetNum = 2,
        Reward = Table_ServantChallenge_t.Reward[37],
        Goto = Table_ServantChallenge_t.Goto[27]
    },
    [20038] = {
        id = 20038,
        Day = 4,
        Title = "##1243145",
        TargetType = 88,
        TargetNum = 3,
        Reward = Table_ServantChallenge_t.Reward[38],
        Goto = Table_ServantChallenge_t.Goto[28]
    },
    [20039] = {
        id = 20039,
        Day = 4,
        Title = "##1243146",
        TargetType = 5,
        Param = Table_ServantChallenge_t.Param[18],
        TargetNum = 15,
        Reward = Table_ServantChallenge_t.Reward[39],
        Goto = Table_ServantChallenge_t.Goto[19]
    },
    [20040] = {
        id = 20040,
        Day = 4,
        Title = "##1243148",
        TargetType = 84,
        Param = Table_ServantChallenge_t.Param[19],
        TargetNum = 3,
        Reward = Table_ServantChallenge_t.Reward[40],
        Goto = Table_ServantChallenge_t.Goto[29]
    },
    [20041] = {
        id = 20041,
        Day = 5,
        Title = "##1243149",
        Param = Table_ServantChallenge_t.Param[20],
        Reward = Table_ServantChallenge_t.Reward[41],
        Goto = Table_ServantChallenge_t.Goto[30]
    },
    [20042] = {
        id = 20042,
        Day = 5,
        Title = "##1243150",
        TargetType = 98,
        TargetNum = 80,
        Reward = Table_ServantChallenge_t.Reward[42],
        Goto = Table_ServantChallenge_t.Goto[1]
    },
    [20043] = {
        id = 20043,
        Day = 5,
        Title = "##1243151",
        TargetType = 21,
        Param = Table_ServantChallenge_t.Param[4],
        TargetNum = 30,
        Reward = Table_ServantChallenge_t.Reward[43],
        Goto = Table_ServantChallenge_t.Goto[7]
    },
    [20044] = {
        id = 20044,
        Day = 5,
        Title = "##1243152",
        TargetType = 38,
        TargetNum = 20,
        Reward = Table_ServantChallenge_t.Reward[44],
        Goto = Table_ServantChallenge_t.Goto[21]
    },
    [20045] = {
        id = 20045,
        Day = 5,
        Title = "##1243153",
        TargetType = 78,
        Param = Table_ServantChallenge_t.Param[21],
        TargetNum = 3,
        Reward = Table_ServantChallenge_t.Reward[45],
        Goto = Table_ServantChallenge_t.Goto[31]
    },
    [20046] = {
        id = 20046,
        Day = 5,
        Title = "##1243154",
        TargetType = 47,
        Param = Table_ServantChallenge_t.Param[22],
        Reward = Table_ServantChallenge_t.Reward[46],
        Goto = Table_ServantChallenge_t.Goto[32]
    },
    [20047] = {
        id = 20047,
        Day = 5,
        Title = "##1243156",
        Param = Table_ServantChallenge_t.Param[23],
        Reward = Table_ServantChallenge_t.Reward[47],
        Goto = Table_ServantChallenge_t.Goto[22]
    },
    [20048] = {
        id = 20048,
        Day = 5,
        Title = "##1243157",
        TargetType = 84,
        Param = Table_ServantChallenge_t.Param[24],
        TargetNum = 3,
        Reward = Table_ServantChallenge_t.Reward[48],
        Goto = Table_ServantChallenge_t.Goto[33]
    },
    [20049] = {
        id = 20049,
        Day = 5,
        Title = "##1243158",
        TargetType = 87,
        Reward = Table_ServantChallenge_t.Reward[49],
        Goto = Table_ServantChallenge_t.Goto[34]
    },
    [20050] = {
        id = 20050,
        Day = 5,
        Title = "##1243159",
        TargetType = 86,
        TargetNum = 11,
        Reward = Table_ServantChallenge_t.Reward[50],
        Goto = Table_ServantChallenge_t.Goto[17]
    },
    [20051] = {
        id = 20051,
        Day = 6,
        Title = "##1248458",
        TargetType = 104,
        Param = Table_ServantChallenge_t.Param[3],
        TargetNum = 21,
        Reward = Table_ServantChallenge_t.Reward[51],
        Goto = Table_ServantChallenge_t.Goto[4]
    },
    [20052] = {
        id = 20052,
        Day = 6,
        Title = "##1243161",
        TargetType = 18,
        Param = Table_ServantChallenge_t.Param[2],
        TargetNum = 45,
        Reward = Table_ServantChallenge_t.Reward[52],
        Goto = Table_ServantChallenge_t.Goto[3]
    },
    [20053] = {
        id = 20053,
        Day = 6,
        Title = "##1243163",
        TargetType = 56,
        TargetNum = 50,
        Reward = Table_ServantChallenge_t.Reward[53],
        Goto = Table_ServantChallenge_t.Goto[16]
    },
    [20054] = {
        id = 20054,
        Day = 6,
        Title = "##1243164",
        TargetType = 76,
        TargetNum = 20,
        Reward = Table_ServantChallenge_t.Reward[54],
        Goto = Table_ServantChallenge_t.Goto[7]
    },
    [20055] = {
        id = 20055,
        Day = 6,
        Title = "##1243165",
        TargetType = 92,
        Reward = Table_ServantChallenge_t.Reward[55],
        Goto = Table_ServantChallenge_t.Goto[31]
    },
    [20056] = {
        id = 20056,
        Day = 6,
        Title = "##1253441",
        TargetType = 6,
        Param = Table_ServantChallenge_t.Param[25],
        TargetNum = 10,
        Reward = Table_ServantChallenge_t.Reward[56],
        Goto = Table_ServantChallenge_t.Goto[35]
    },
    [20057] = {
        id = 20057,
        Day = 6,
        Title = "##1243168",
        TargetType = 65,
        TargetNum = 5,
        Reward = Table_ServantChallenge_t.Reward[57],
        Goto = Table_ServantChallenge_t.Goto[23]
    },
    [20058] = {
        id = 20058,
        Day = 6,
        Title = "##1243169",
        TargetType = 27,
        TargetNum = 60,
        Reward = Table_ServantChallenge_t.Reward[58],
        Goto = Table_ServantChallenge_t.Goto[19]
    },
    [20059] = {
        id = 20059,
        Day = 6,
        Title = "##1253442",
        TargetType = 90,
        Param = Table_ServantChallenge_t.Param[26],
        Reward = Table_ServantChallenge_t.Reward[59],
        Goto = Table_ServantChallenge_t.Goto[24]
    },
    [20060] = {
        id = 20060,
        Day = 6,
        Title = "##1243171",
        TargetType = 95,
        Param = Table_ServantChallenge_t.Param[27],
        Reward = Table_ServantChallenge_t.Reward[60],
        Goto = Table_ServantChallenge_t.Goto[36]
    },
    [20061] = {
        id = 20061,
        Day = 7,
        Title = "##1243172",
        Param = Table_ServantChallenge_t.Param[28],
        Reward = Table_ServantChallenge_t.Reward[61],
        Goto = Table_ServantChallenge_t.Goto[37]
    },
    [20062] = {
        id = 20062,
        Day = 7,
        Title = "##1243173",
        TargetType = 38,
        TargetNum = 50,
        Reward = Table_ServantChallenge_t.Reward[62],
        Goto = Table_ServantChallenge_t.Goto[21]
    },
    [20063] = {
        id = 20063,
        Day = 7,
        Title = "##1243174",
        TargetType = 49,
        Param = Table_ServantChallenge_t.Param[14],
        TargetNum = 300,
        Reward = Table_ServantChallenge_t.Reward[63],
        Goto = Table_ServantChallenge_t.Goto[25]
    },
    [20064] = {
        id = 20064,
        Day = 7,
        Title = "##1243175",
        TargetType = 98,
        TargetNum = 150,
        Reward = Table_ServantChallenge_t.Reward[64],
        Goto = Table_ServantChallenge_t.Goto[1]
    },
    [20065] = {
        id = 20065,
        Day = 7,
        Title = "##1243176",
        TargetType = 21,
        Param = Table_ServantChallenge_t.Param[29],
        TargetNum = 15,
        Reward = Table_ServantChallenge_t.Reward[65],
        Goto = Table_ServantChallenge_t.Goto[38]
    },
    [20066] = {
        id = 20066,
        Day = 7,
        Title = "##1243177",
        TargetType = 47,
        Param = Table_ServantChallenge_t.Param[30],
        Reward = Table_ServantChallenge_t.Reward[66],
        Goto = Table_ServantChallenge_t.Goto[32]
    },
    [20067] = {
        id = 20067,
        Day = 7,
        Title = "##1243179",
        TargetType = 72,
        Param = Table_ServantChallenge_t.Param[31],
        Reward = Table_ServantChallenge_t.Reward[67],
        Goto = Table_ServantChallenge_t.Goto[16]
    },
    [20068] = {
        id = 20068,
        Day = 7,
        Title = "##1243180",
        TargetType = 87,
        TargetNum = 3,
        Reward = Table_ServantChallenge_t.Reward[68],
        Goto = Table_ServantChallenge_t.Goto[34]
    },
    [20069] = {
        id = 20069,
        Day = 7,
        Title = "##1243181",
        TargetType = 88,
        TargetNum = 10,
        Reward = Table_ServantChallenge_t.Reward[69],
        Goto = Table_ServantChallenge_t.Goto[28]
    },
    [20070] = {
        id = 20070,
        Day = 7,
        Title = "##1243182",
        TargetType = 95,
        Param = Table_ServantChallenge_t.Param[32],
        Reward = Table_ServantChallenge_t.Reward[70],
        Goto = Table_ServantChallenge_t.Goto[36]
    },
    [20071] = {
        id = 20071,
        Day = 8,
        Title = "##1252168",
        TargetType = 104,
        Param = Table_ServantChallenge_t.Param[3],
        TargetNum = 25,
        Reward = Table_ServantChallenge_t.Reward[71],
        Goto = Table_ServantChallenge_t.Goto[4]
    },
    [20072] = {
        id = 20072,
        Day = 8,
        Title = "##1243184",
        Param = Table_ServantChallenge_t.Param[33],
        Reward = Table_ServantChallenge_t.Reward[72],
        Goto = Table_ServantChallenge_t.Goto[39]
    },
    [20073] = {
        id = 20073,
        Day = 8,
        Title = "##1243185",
        Param = Table_ServantChallenge_t.Param[34],
        Reward = Table_ServantChallenge_t.Reward[73],
        Goto = Table_ServantChallenge_t.Goto[22]
    },
    [20074] = {
        id = 20074,
        Day = 8,
        Title = "##1243186",
        TargetType = 76,
        TargetNum = 50,
        Reward = Table_ServantChallenge_t.Reward[74],
        Goto = Table_ServantChallenge_t.Goto[12]
    },
    [20075] = {
        id = 20075,
        Day = 8,
        Title = "##1243187",
        TargetType = 78,
        Param = Table_ServantChallenge_t.Param[21],
        TargetNum = 10,
        Reward = Table_ServantChallenge_t.Reward[75],
        Goto = Table_ServantChallenge_t.Goto[31]
    },
    [20076] = {
        id = 20076,
        Day = 8,
        Title = "##1243188",
        TargetType = 38,
        TargetNum = 100,
        Reward = Table_ServantChallenge_t.Reward[76],
        Goto = Table_ServantChallenge_t.Goto[21]
    },
    [20077] = {
        id = 20077,
        Day = 8,
        Title = "##1243189",
        TargetType = 56,
        TargetNum = 100,
        Reward = Table_ServantChallenge_t.Reward[77],
        Goto = Table_ServantChallenge_t.Goto[16]
    },
    [20078] = {
        id = 20078,
        Day = 8,
        Title = "##1243190",
        TargetType = 84,
        Param = Table_ServantChallenge_t.Param[35],
        TargetNum = 3,
        Reward = Table_ServantChallenge_t.Reward[78],
        Goto = Table_ServantChallenge_t.Goto[40]
    },
    [20079] = {
        id = 20079,
        Day = 8,
        Title = "##1243191",
        TargetType = 27,
        TargetNum = 80,
        Reward = Table_ServantChallenge_t.Reward[79],
        Goto = Table_ServantChallenge_t.Goto[19]
    },
    [20080] = {
        id = 20080,
        Day = 8,
        Title = "##1243192",
        TargetType = 95,
        Param = Table_ServantChallenge_t.Param[36],
        Reward = Table_ServantChallenge_t.Reward[80],
        Goto = Table_ServantChallenge_t.Goto[36]
    }
}
local cell_mt = {
    __index = {
        Day = 1,
        Exp = 1,
        Goto = _EmptyTable,
        Param = _EmptyTable,
        Reward = _EmptyTable,
        TargetNum = 1,
        TargetType = 2,
        Title = "##312012",
        Version = "",
        id = 20001
    }
}
for _, d in pairs(Table_ServantChallenge) do
    setmetatable(d, cell_mt)
end
