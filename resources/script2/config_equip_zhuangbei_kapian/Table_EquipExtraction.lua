-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Equip_ZhuangBei_KaPian/Table_EquipExtraction.txt

Table_EquipExtraction_t = {
    BuffIds = {
        { { buff = { 48190 }, lv = 0 } }, { { buff = { 48210 }, lv = 0 } },
        { { buff = { 48410 }, lv = 0 } }, { { buff = { 48170 }, lv = 0 } },
        { { buff = { 48370 }, lv = 0 } }, { { buff = { 48300 }, lv = 0 } },
        { { buff = { 48230 }, lv = 0 } }, { { buff = { 48400, 48402 }, lv = 0 } },
        { { buff = { 48250 }, lv = 0 } }, { { buff = { 48280 }, lv = 0 } },
        { { buff = { 48530 }, lv = 0 } }, { { buff = { 48440 }, lv = 0 } },
        { { buff = { 48550 }, lv = 0 } }, { { buff = { 48520 }, lv = 0 } },
        { { buff = { 48570 }, lv = 0 } }, { { buff = { 48040, 48041 }, lv = 0 } },
        { { buff = { 48050, 48051 }, lv = 0 } }, { { buff = { 48060, 48061 }, lv = 0 } },
        { { buff = { 48070, 48071 }, lv = 0 } }, { { buff = { 48140 }, lv = 0 } },
        { { buff = { 48220 }, lv = 0 } }, { { buff = { 48080 }, lv = 0 } },
        { { buff = { 48030 }, lv = 0 } }, { { buff = { 48100 }, lv = 0 } },
        { { buff = { 48090 }, lv = 0 } }, { { buff = { 48510 }, lv = 0 } },
        { { buff = { 48120 }, lv = 0 } }, { { buff = { 48540 }, lv = 0 } },
        { { buff = { 48130 }, lv = 0 } }, { { buff = { 48340 }, lv = 0 } },
        { { buff = { 48330 }, lv = 0 } }, { { buff = { 48200 }, lv = 0 } },
        { { buff = { 48160 }, lv = 0 } }, { { buff = { 48390 }, lv = 0 } },
        {
            { buff = { 48020 }, lv = 0 }, { buff = { 48021 }, lv = 5 },
            { buff = { 48022 }, lv = 10 }, { buff = { 48023 }, lv = 15 }
        },
        { { buff = { 48350 }, lv = 0 } }, { { buff = { 48310 }, lv = 0 } },
        { { buff = { 48240 }, lv = 0 } }, { { buff = { 48270 }, lv = 0 } },
        { { buff = { 48290 }, lv = 0 } }, { { buff = { 48010 }, lv = 0 } },
        { { buff = { 48420 }, lv = 0 } }, { { buff = { 48150 }, lv = 0 } },
        { { buff = { 48320 }, lv = 0 } }, { { buff = { 48000, 48001 }, lv = 0 } },
        { { buff = { 48460 }, lv = 0 } }, { { buff = { 48180 }, lv = 0 } },
        { { buff = { 48430 }, lv = 0 } }, { { buff = { 48360 }, lv = 0 } },
        { { buff = { 48380 }, lv = 0 } }, { { buff = { 48450 }, lv = 0 } },
        { { buff = { 48110 }, lv = 0 } }, { { buff = { 48260 }, lv = 0 } },
        { { buff = { 48005, 48006 }, lv = 0 } }
    },
    ComposeEquip = {
        { 40016, 140016, 40059, 140059 }, { 41867, 141867 }, { 41616, 141616 }, { 44309, 144309 },
        { 42059, 142059, 42060, 142060 }, { 44303, 144303 }, { 43064, 143064 }, { 42040, 142040 },
        { 40038, 140038, 40016, 140016 }, { 42584, 142584 }, { 40011, 140011 }, { 41566, 141566 },
        { 40663, 140663 }, { 62551, 162551 }, { 41809, 141809 }, { 41582, 141582 },
        { 41292, 141292 }, { 42216, 142216 }, { 40319, 140319 }, { 40066, 140066 },
        { 41272, 141272 }, { 40038, 140038, 40059, 140059 }, { 41868, 141868 }, { 62507, 162507 },
        { 42524, 142524 }, { 40661, 140661 }, { 41509, 141509 }, { 40620, 140620 },
        { 40633, 140633 }, { 41510, 141510 }, { 40360, 140360 }, { 41835, 141835 },
        { 40660, 140660 }, { 43030, 143030 }, { 42059, 142059, 42099, 142099 },
        { 42060, 142060, 42099, 142099 }, { 42105, 142105 }
    },
    RefineLvCost = {
        { 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90 },
        { 60, 60, 60, 60, 60, 60, 65, 70, 75, 80, 90, 110, 125, 140, 160, 200 },
        { 30, 30, 30, 30, 30, 40, 45, 55, 65, 75, 90, 110, 125, 140, 160, 200 }
    }
}
Table_EquipExtraction = {
    [40007] = {
        id = 40007,
        BuffIds = Table_EquipExtraction_t.BuffIds[33],
        Dsc = "##282870",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [40011] = {
        id = 40011,
        BuffIds = Table_EquipExtraction_t.BuffIds[20],
        Dsc = "##307609",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[20]
    },
    [40016] = {
        id = 40016,
        BuffIds = Table_EquipExtraction_t.BuffIds[3],
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[22],
        AttrType = 2
    },
    [40031] = {
        id = 40031,
        BuffIds = Table_EquipExtraction_t.BuffIds[38],
        Dsc = "##282867",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [40038] = {
        id = 40038,
        BuffIds = Table_EquipExtraction_t.BuffIds[3],
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[1],
        AttrType = 2
    },
    [40041] = {
        id = 40041,
        BuffIds = Table_EquipExtraction_t.BuffIds[4],
        Dsc = "##282868",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [40059] = {
        id = 40059,
        BuffIds = Table_EquipExtraction_t.BuffIds[3],
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[9],
        AttrType = 2
    },
    [40066] = {
        id = 40066,
        BuffIds = Table_EquipExtraction_t.BuffIds[20],
        Dsc = "##307609",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[11]
    },
    [40319] = {
        id = 40319,
        BuffIds = Table_EquipExtraction_t.BuffIds[34],
        Dsc = "##304347",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[31]
    },
    [40320] = {
        id = 40320,
        BuffIds = Table_EquipExtraction_t.BuffIds[43],
        Dsc = "##157442",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [40346] = {
        id = 40346,
        BuffIds = Table_EquipExtraction_t.BuffIds[47],
        Dsc = "##157901",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [40360] = {
        id = 40360,
        BuffIds = Table_EquipExtraction_t.BuffIds[34],
        Dsc = "##304347",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[19]
    },
    [40373] = {
        id = 40373,
        BuffIds = Table_EquipExtraction_t.BuffIds[36],
        Dsc = "##155172",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [40376] = {
        id = 40376,
        BuffIds = Table_EquipExtraction_t.BuffIds[50],
        Dsc = "##282845",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [40610] = {
        id = 40610,
        BuffIds = Table_EquipExtraction_t.BuffIds[31],
        Dsc = "##282857",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [40613] = {
        id = 40613,
        BuffIds = Table_EquipExtraction_t.BuffIds[49],
        Dsc = "##154538",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [40620] = {
        id = 40620,
        BuffIds = Table_EquipExtraction_t.BuffIds[41],
        Dsc = "##282869",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[33]
    },
    [40633] = {
        id = 40633,
        BuffIds = Table_EquipExtraction_t.BuffIds[37],
        Dsc = "##300467",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[26]
    },
    [40660] = {
        id = 40660,
        BuffIds = Table_EquipExtraction_t.BuffIds[41],
        Dsc = "##282869",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[28]
    },
    [40661] = {
        id = 40661,
        BuffIds = Table_EquipExtraction_t.BuffIds[37],
        Dsc = "##300467",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[29]
    },
    [40663] = {
        id = 40663,
        BuffIds = Table_EquipExtraction_t.BuffIds[23],
        Dsc = "##282873",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[30]
    },
    [40679] = {
        id = 40679,
        BuffIds = Table_EquipExtraction_t.BuffIds[44],
        Dsc = "##282863",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [40682] = {
        id = 40682,
        BuffIds = Table_EquipExtraction_t.BuffIds[45],
        Dsc = "##282862",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1
    },
    [40733] = {
        id = 40733,
        BuffIds = Table_EquipExtraction_t.BuffIds[16],
        Dsc = "##282846",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1
    },
    [40734] = {
        id = 40734,
        BuffIds = Table_EquipExtraction_t.BuffIds[17],
        Dsc = "##282855",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1
    },
    [40735] = {
        id = 40735,
        BuffIds = Table_EquipExtraction_t.BuffIds[18],
        Dsc = "##282866",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1
    },
    [40736] = {
        id = 40736,
        BuffIds = Table_EquipExtraction_t.BuffIds[19],
        Dsc = "##282861",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1
    },
    [40773] = {
        id = 40773,
        BuffIds = Table_EquipExtraction_t.BuffIds[32],
        Dsc = "##282853",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [40784] = {
        id = 40784,
        BuffIds = Table_EquipExtraction_t.BuffIds[54],
        Dsc = "##282852",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1
    },
    [41218] = {
        id = 41218,
        BuffIds = Table_EquipExtraction_t.BuffIds[2],
        Dsc = "##282874",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [41226] = {
        id = 41226,
        BuffIds = Table_EquipExtraction_t.BuffIds[5],
        Dsc = "##282848",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [41272] = {
        id = 41272,
        BuffIds = Table_EquipExtraction_t.BuffIds[29],
        Dsc = "##155081",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[17]
    },
    [41292] = {
        id = 41292,
        BuffIds = Table_EquipExtraction_t.BuffIds[29],
        Dsc = "##155081",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[21]
    },
    [41507] = {
        id = 41507,
        BuffIds = Table_EquipExtraction_t.BuffIds[21],
        Dsc = "##304345",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [41509] = {
        id = 41509,
        BuffIds = Table_EquipExtraction_t.BuffIds[22],
        Dsc = "##282851",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[12]
    },
    [41510] = {
        id = 41510,
        BuffIds = Table_EquipExtraction_t.BuffIds[23],
        Dsc = "##282873",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[13]
    },
    [41566] = {
        id = 41566,
        BuffIds = Table_EquipExtraction_t.BuffIds[22],
        Dsc = "##282851",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[27]
    },
    [41582] = {
        id = 41582,
        BuffIds = Table_EquipExtraction_t.BuffIds[8],
        Dsc = "##282849",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[3]
    },
    [41616] = {
        id = 41616,
        BuffIds = Table_EquipExtraction_t.BuffIds[8],
        Dsc = "##282849",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[16]
    },
    [41809] = {
        id = 41809,
        BuffIds = Table_EquipExtraction_t.BuffIds[25],
        Dsc = "##282854",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[23]
    },
    [41822] = {
        id = 41822,
        BuffIds = Table_EquipExtraction_t.BuffIds[52],
        Dsc = "##282864",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1
    },
    [41824] = {
        id = 41824,
        BuffIds = Table_EquipExtraction_t.BuffIds[1],
        Dsc = "##157115",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [41835] = {
        id = 41835,
        BuffIds = Table_EquipExtraction_t.BuffIds[6],
        Dsc = "##300413",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[2]
    },
    [41836] = {
        id = 41836,
        BuffIds = Table_EquipExtraction_t.BuffIds[7],
        Dsc = "##304346",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [41838] = {
        id = 41838,
        BuffIds = Table_EquipExtraction_t.BuffIds[53],
        Dsc = "##282865",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [41839] = {
        id = 41839,
        BuffIds = Table_EquipExtraction_t.BuffIds[39],
        Dsc = "##156009",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [41840] = {
        id = 41840,
        BuffIds = Table_EquipExtraction_t.BuffIds[10],
        Dsc = "##282871",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [41841] = {
        id = 41841,
        BuffIds = Table_EquipExtraction_t.BuffIds[40],
        Dsc = "##112320",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [41867] = {
        id = 41867,
        BuffIds = Table_EquipExtraction_t.BuffIds[6],
        Dsc = "##300413",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[32]
    },
    [41868] = {
        id = 41868,
        BuffIds = Table_EquipExtraction_t.BuffIds[25],
        Dsc = "##282854",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[15]
    },
    [41877] = {
        id = 41877,
        BuffIds = Table_EquipExtraction_t.BuffIds[27],
        Dsc = "##282876",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1
    },
    [42036] = {
        id = 42036,
        BuffIds = Table_EquipExtraction_t.BuffIds[26],
        Dsc = "##532544",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        AttrType = 2
    },
    [42039] = {
        id = 42039,
        BuffIds = Table_EquipExtraction_t.BuffIds[28],
        Dsc = "##532902",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        AttrType = 2
    },
    [42040] = {
        id = 42040,
        BuffIds = Table_EquipExtraction_t.BuffIds[14],
        Dsc = "##532923",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[37],
        AttrType = 2
    },
    [42042] = {
        id = 42042,
        BuffIds = Table_EquipExtraction_t.BuffIds[30],
        Dsc = "##112296",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[18]
    },
    [42059] = {
        id = 42059,
        BuffIds = Table_EquipExtraction_t.BuffIds[12],
        Dsc = "##532459",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[36],
        AttrType = 2
    },
    [42060] = {
        id = 42060,
        BuffIds = Table_EquipExtraction_t.BuffIds[12],
        Dsc = "##532459",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[35],
        AttrType = 2
    },
    [42099] = {
        id = 42099,
        BuffIds = Table_EquipExtraction_t.BuffIds[12],
        Dsc = "##532459",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[5],
        AttrType = 2
    },
    [42105] = {
        id = 42105,
        BuffIds = Table_EquipExtraction_t.BuffIds[14],
        Dsc = "##532923",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[8],
        AttrType = 2
    },
    [42110] = {
        id = 42110,
        BuffIds = Table_EquipExtraction_t.BuffIds[42],
        Dsc = "##532685",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        AttrType = 2
    },
    [42524] = {
        id = 42524,
        BuffIds = Table_EquipExtraction_t.BuffIds[15],
        Dsc = "##532484",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[10],
        AttrType = 2
    },
    [42569] = {
        id = 42569,
        BuffIds = Table_EquipExtraction_t.BuffIds[35],
        Dsc = "##282850",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1
    },
    [42584] = {
        id = 42584,
        BuffIds = Table_EquipExtraction_t.BuffIds[15],
        Dsc = "##532484",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[25],
        AttrType = 2
    },
    [43005] = {
        id = 43005,
        BuffIds = Table_EquipExtraction_t.BuffIds[48],
        Dsc = "##532848",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        AttrType = 2
    },
    [43025] = {
        id = 43025,
        BuffIds = Table_EquipExtraction_t.BuffIds[11],
        Dsc = "##292671",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        AttrType = 2
    },
    [43030] = {
        id = 43030,
        BuffIds = Table_EquipExtraction_t.BuffIds[13],
        Dsc = "##532565",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[7],
        AttrType = 2
    },
    [43064] = {
        id = 43064,
        BuffIds = Table_EquipExtraction_t.BuffIds[13],
        Dsc = "##532565",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[34],
        AttrType = 2
    },
    [44303] = {
        id = 44303,
        BuffIds = Table_EquipExtraction_t.BuffIds[9],
        Dsc = "##282875",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[4]
    },
    [44309] = {
        id = 44309,
        BuffIds = Table_EquipExtraction_t.BuffIds[9],
        Dsc = "##282875",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[6]
    },
    [47051] = {
        id = 47051,
        BuffIds = Table_EquipExtraction_t.BuffIds[51],
        Dsc = "##532753",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        AttrType = 2
    },
    [48018] = {
        id = 48018,
        BuffIds = Table_EquipExtraction_t.BuffIds[46],
        Dsc = "##533213",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        AttrType = 2
    },
    [62507] = {
        id = 62507,
        BuffIds = Table_EquipExtraction_t.BuffIds[24],
        Dsc = "##282844",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[14]
    },
    [62551] = {
        id = 62551,
        BuffIds = Table_EquipExtraction_t.BuffIds[24],
        Dsc = "##282844",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[24]
    },
    [140007] = {
        id = 140007,
        BuffIds = Table_EquipExtraction_t.BuffIds[33],
        Dsc = "##282870",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [140011] = {
        id = 140011,
        BuffIds = Table_EquipExtraction_t.BuffIds[20],
        Dsc = "##307609",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[20]
    },
    [140016] = {
        id = 140016,
        BuffIds = Table_EquipExtraction_t.BuffIds[3],
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[22],
        AttrType = 2
    },
    [140031] = {
        id = 140031,
        BuffIds = Table_EquipExtraction_t.BuffIds[38],
        Dsc = "##282867",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [140038] = {
        id = 140038,
        BuffIds = Table_EquipExtraction_t.BuffIds[3],
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[1],
        AttrType = 2
    },
    [140041] = {
        id = 140041,
        BuffIds = Table_EquipExtraction_t.BuffIds[4],
        Dsc = "##282868",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [140059] = {
        id = 140059,
        BuffIds = Table_EquipExtraction_t.BuffIds[3],
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[9],
        AttrType = 2
    },
    [140066] = {
        id = 140066,
        BuffIds = Table_EquipExtraction_t.BuffIds[20],
        Dsc = "##307609",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[11]
    },
    [140319] = {
        id = 140319,
        BuffIds = Table_EquipExtraction_t.BuffIds[34],
        Dsc = "##304347",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[31]
    },
    [140320] = {
        id = 140320,
        BuffIds = Table_EquipExtraction_t.BuffIds[43],
        Dsc = "##157442",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [140346] = {
        id = 140346,
        BuffIds = Table_EquipExtraction_t.BuffIds[47],
        Dsc = "##157901",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [140360] = {
        id = 140360,
        BuffIds = Table_EquipExtraction_t.BuffIds[34],
        Dsc = "##304347",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[19]
    },
    [140373] = {
        id = 140373,
        BuffIds = Table_EquipExtraction_t.BuffIds[36],
        Dsc = "##155172",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [140376] = {
        id = 140376,
        BuffIds = Table_EquipExtraction_t.BuffIds[50],
        Dsc = "##282845",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [140610] = {
        id = 140610,
        BuffIds = Table_EquipExtraction_t.BuffIds[31],
        Dsc = "##282857",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [140613] = {
        id = 140613,
        BuffIds = Table_EquipExtraction_t.BuffIds[49],
        Dsc = "##154538",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [140620] = {
        id = 140620,
        BuffIds = Table_EquipExtraction_t.BuffIds[41],
        Dsc = "##282869",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[33]
    },
    [140633] = {
        id = 140633,
        BuffIds = Table_EquipExtraction_t.BuffIds[37],
        Dsc = "##300467",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[26]
    },
    [140660] = {
        id = 140660,
        BuffIds = Table_EquipExtraction_t.BuffIds[41],
        Dsc = "##282869",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[28]
    },
    [140661] = {
        id = 140661,
        BuffIds = Table_EquipExtraction_t.BuffIds[37],
        Dsc = "##300467",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[29]
    },
    [140663] = {
        id = 140663,
        BuffIds = Table_EquipExtraction_t.BuffIds[23],
        Dsc = "##282873",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[30]
    },
    [140679] = {
        id = 140679,
        BuffIds = Table_EquipExtraction_t.BuffIds[44],
        Dsc = "##282863",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [140682] = {
        id = 140682,
        BuffIds = Table_EquipExtraction_t.BuffIds[45],
        Dsc = "##282862",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1
    },
    [140733] = {
        id = 140733,
        BuffIds = Table_EquipExtraction_t.BuffIds[16],
        Dsc = "##282846",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1
    },
    [140734] = {
        id = 140734,
        BuffIds = Table_EquipExtraction_t.BuffIds[17],
        Dsc = "##282855",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1
    },
    [140735] = {
        id = 140735,
        BuffIds = Table_EquipExtraction_t.BuffIds[18],
        Dsc = "##282866",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1
    },
    [140736] = {
        id = 140736,
        BuffIds = Table_EquipExtraction_t.BuffIds[19],
        Dsc = "##282861",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1
    },
    [140773] = {
        id = 140773,
        BuffIds = Table_EquipExtraction_t.BuffIds[32],
        Dsc = "##282853",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [140784] = {
        id = 140784,
        BuffIds = Table_EquipExtraction_t.BuffIds[54],
        Dsc = "##282852",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1
    },
    [141218] = {
        id = 141218,
        BuffIds = Table_EquipExtraction_t.BuffIds[2],
        Dsc = "##282874",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [141226] = {
        id = 141226,
        BuffIds = Table_EquipExtraction_t.BuffIds[5],
        Dsc = "##282848",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [141272] = {
        id = 141272,
        BuffIds = Table_EquipExtraction_t.BuffIds[29],
        Dsc = "##155081",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[17]
    },
    [141292] = {
        id = 141292,
        BuffIds = Table_EquipExtraction_t.BuffIds[29],
        Dsc = "##155081",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[21]
    },
    [141507] = {
        id = 141507,
        BuffIds = Table_EquipExtraction_t.BuffIds[21],
        Dsc = "##304345",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [141509] = {
        id = 141509,
        BuffIds = Table_EquipExtraction_t.BuffIds[22],
        Dsc = "##282851",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[12]
    },
    [141510] = {
        id = 141510,
        BuffIds = Table_EquipExtraction_t.BuffIds[23],
        Dsc = "##282873",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[13]
    },
    [141566] = {
        id = 141566,
        BuffIds = Table_EquipExtraction_t.BuffIds[22],
        Dsc = "##282851",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[27]
    },
    [141582] = {
        id = 141582,
        BuffIds = Table_EquipExtraction_t.BuffIds[8],
        Dsc = "##282849",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[3]
    },
    [141616] = {
        id = 141616,
        BuffIds = Table_EquipExtraction_t.BuffIds[8],
        Dsc = "##282849",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[16]
    },
    [141809] = {
        id = 141809,
        BuffIds = Table_EquipExtraction_t.BuffIds[25],
        Dsc = "##282854",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[23]
    },
    [141822] = {
        id = 141822,
        BuffIds = Table_EquipExtraction_t.BuffIds[52],
        Dsc = "##282864",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1
    },
    [141824] = {
        BuffIds = Table_EquipExtraction_t.BuffIds[1],
        Dsc = "##157115",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [141835] = {
        id = 141835,
        BuffIds = Table_EquipExtraction_t.BuffIds[6],
        Dsc = "##300413",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[2]
    },
    [141836] = {
        id = 141836,
        BuffIds = Table_EquipExtraction_t.BuffIds[7],
        Dsc = "##304346",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [141838] = {
        id = 141838,
        BuffIds = Table_EquipExtraction_t.BuffIds[53],
        Dsc = "##282865",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [141839] = {
        id = 141839,
        BuffIds = Table_EquipExtraction_t.BuffIds[39],
        Dsc = "##156009",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [141840] = {
        id = 141840,
        BuffIds = Table_EquipExtraction_t.BuffIds[10],
        Dsc = "##282871",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [141841] = {
        id = 141841,
        BuffIds = Table_EquipExtraction_t.BuffIds[40],
        Dsc = "##112320",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1]
    },
    [141867] = {
        id = 141867,
        BuffIds = Table_EquipExtraction_t.BuffIds[6],
        Dsc = "##300413",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[32]
    },
    [141868] = {
        id = 141868,
        BuffIds = Table_EquipExtraction_t.BuffIds[25],
        Dsc = "##282854",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[15]
    },
    [141877] = {
        id = 141877,
        BuffIds = Table_EquipExtraction_t.BuffIds[27],
        Dsc = "##282876",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1
    },
    [142036] = {
        id = 142036,
        BuffIds = Table_EquipExtraction_t.BuffIds[26],
        Dsc = "##532544",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        AttrType = 2
    },
    [142039] = {
        id = 142039,
        BuffIds = Table_EquipExtraction_t.BuffIds[28],
        Dsc = "##532902",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        AttrType = 2
    },
    [142040] = {
        id = 142040,
        BuffIds = Table_EquipExtraction_t.BuffIds[14],
        Dsc = "##532923",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[37],
        AttrType = 2
    },
    [142042] = {
        id = 142042,
        BuffIds = Table_EquipExtraction_t.BuffIds[30],
        Dsc = "##112296",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[18]
    },
    [142059] = {
        id = 142059,
        BuffIds = Table_EquipExtraction_t.BuffIds[12],
        Dsc = "##532459",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[36],
        AttrType = 2
    },
    [142060] = {
        id = 142060,
        BuffIds = Table_EquipExtraction_t.BuffIds[12],
        Dsc = "##532459",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[35],
        AttrType = 2
    },
    [142099] = {
        id = 142099,
        BuffIds = Table_EquipExtraction_t.BuffIds[12],
        Dsc = "##532459",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[5],
        AttrType = 2
    },
    [142105] = {
        id = 142105,
        BuffIds = Table_EquipExtraction_t.BuffIds[14],
        Dsc = "##532923",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[8],
        AttrType = 2
    },
    [142110] = {
        id = 142110,
        BuffIds = Table_EquipExtraction_t.BuffIds[42],
        Dsc = "##532685",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        AttrType = 2
    },
    [142524] = {
        id = 142524,
        BuffIds = Table_EquipExtraction_t.BuffIds[15],
        Dsc = "##532484",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[10],
        AttrType = 2
    },
    [142569] = {
        id = 142569,
        BuffIds = Table_EquipExtraction_t.BuffIds[35],
        Dsc = "##282850",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1
    },
    [142584] = {
        id = 142584,
        BuffIds = Table_EquipExtraction_t.BuffIds[15],
        Dsc = "##532484",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[25],
        AttrType = 2
    },
    [143005] = {
        id = 143005,
        BuffIds = Table_EquipExtraction_t.BuffIds[48],
        Dsc = "##532848",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[2],
        RefreshType = 1,
        AttrType = 2
    },
    [143025] = {
        id = 143025,
        BuffIds = Table_EquipExtraction_t.BuffIds[11],
        Dsc = "##292671",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        AttrType = 2
    },
    [143030] = {
        id = 143030,
        BuffIds = Table_EquipExtraction_t.BuffIds[13],
        Dsc = "##532565",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[7],
        AttrType = 2
    },
    [143064] = {
        id = 143064,
        BuffIds = Table_EquipExtraction_t.BuffIds[13],
        Dsc = "##532565",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[34],
        AttrType = 2
    },
    [144303] = {
        id = 144303,
        BuffIds = Table_EquipExtraction_t.BuffIds[9],
        Dsc = "##282875",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[4]
    },
    [144309] = {
        id = 144309,
        BuffIds = Table_EquipExtraction_t.BuffIds[9],
        Dsc = "##282875",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[1],
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[6]
    },
    [162507] = {
        id = 162507,
        BuffIds = Table_EquipExtraction_t.BuffIds[24],
        Dsc = "##282844",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[14]
    },
    [162551] = {
        id = 162551,
        BuffIds = Table_EquipExtraction_t.BuffIds[24],
        Dsc = "##282844",
        RefineLvCost = Table_EquipExtraction_t.RefineLvCost[3],
        RefreshType = 1,
        ComposeEquip = Table_EquipExtraction_t.ComposeEquip[24]
    }
}
local cell_mt = {
    __index = {
        AttrType = 1,
        BuffIds = _EmptyTable,
        ComposeEquip = _EmptyTable,
        Dsc = "##532847",
        RefineLvCost = _EmptyTable,
        RefreshType = 0,
        id = 141824
    }
}
for _, d in pairs(Table_EquipExtraction) do
    setmetatable(d, cell_mt)
end
