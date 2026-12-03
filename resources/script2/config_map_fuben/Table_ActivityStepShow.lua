-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Map_FuBen/Table_ActivityStepShow.txt

Table_ActivityStepShow_t = {
    MapInfo = { { SpriteName = "map_icon_morocc" } },
    Param = { { 56810, 1 } },
    Percentage = {
        { { 50, 28 }, { 80, 44 }, { 100, 86 } }, { { 50, 37 }, { 80, 52 }, { 100, 91 } },
        { { 50, 22 }, { 80, 41 }, { 100, 79 } }, { { 30, 14 }, { 50, 42 }, { 100, 98 } },
        { { 50, 25 }, { 80, 50 }, { 100, 75 } }, { { 30, 14 }, { 50, 42 }, { 100, 100 } },
        { { 50, 33 }, { 80, 53 }, { 100, 82 } }
    },
    Trace_Progress = {
        {
            foreBg = "com_bg_job",
            progressBg = "com_bg_exp",
            show = 1,
            thumb = "celebration_icon_02"
        },
        { foreBg = "com_bg_job", progressBg = "com_bg_exp", show = 1, thumb = "love_icon_01" },
        { foreBg = "com_bg_job", progressBg = "com_bg_exp", show = 1, thumb = "98" },
        { foreBg = "com_bg_job", progressBg = "com_bg_exp", show = 1, thumb = "63" },
        { foreBg = "com_bg_job", progressBg = "com_bg_exp", show = 1, thumb = "modaopao" },
        { foreBg = "com_bg_job", progressBg = "com_bg_exp", show = 1, thumb = "love_icon_02" },
        { foreBg = "com_bg_job", progressBg = "com_bg_exp", show = 1, thumb = "chirstmas_icon_02" }
    }
}
Table_ActivityStepShow = {
    [2050000] = {
        id = 2050000,
        Trace_Title = ",,,20:00~20:30",
        Trace_Text = "##138408",
        Trace_Icon = "polifire_icon_01",
        TraceId = 89,
        LimitLevel = 40
    },
    [2060001] = {
        id = 2060001,
        Trace_Title = "##136394",
        Trace_Text = "##138430",
        Trace_Icon = "chirstmas_icon_01",
        TraceId = 5041,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[7]
    },
    [2060002] = {
        id = 2060002,
        Trace_Title = "##136394",
        Trace_Text = "##138435",
        Trace_Icon = "chirstmas_icon_01",
        TraceId = 5041,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[7]
    },
    [2060003] = {
        id = 2060003,
        Trace_Title = "##136394",
        Trace_Text = "##138417",
        Trace_Icon = "chirstmas_icon_01",
        TraceId = 5041,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[7]
    },
    [2060004] = {
        id = 2060004,
        Trace_Title = "##136394",
        Trace_Text = "##138419",
        Trace_Icon = "chirstmas_icon_01",
        TraceId = 5041,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[7]
    },
    [2060005] = {
        id = 2060005,
        Trace_Title = "##136394",
        Trace_Text = "##138416",
        Trace_Icon = "chirstmas_icon_01",
        TraceId = 5041,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[7]
    },
    [2060006] = {
        id = 2060006,
        Trace_Title = "##136394",
        Trace_Text = "##138420",
        Trace_Icon = "chirstmas_icon_01",
        TraceId = 5041,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[7]
    },
    [2070000] = {
        id = 2070000,
        TraceId = 5042,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[7]
    },
    [2080000] = {
        id = 2080000,
        TraceId = 5042,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[1]
    },
    [2090000] = {
        id = 2090000,
        TraceId = 5042,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[2]
    },
    [2100000] = {
        id = 2100000,
        TraceId = 5042,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[3]
    },
    [2110000] = {
        id = 2110000,
        TraceId = 5042,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[5]
    },
    [2120000] = {
        id = 2120000,
        TraceId = 5042,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[7]
    },
    [2130000] = {
        id = 2130000,
        TraceId = 5042,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[1]
    },
    [2140000] = {
        id = 2140000,
        TraceId = 5042,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[2]
    },
    [2150000] = {
        id = 2150000,
        TraceId = 5042,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[3]
    },
    [2170000] = { id = 2170000, Trace_Text = "##138389", TraceId = 5042, HideMapName = 1 },
    [3060000] = {
        id = 3060000,
        Trace_Title = "20:00~20:30",
        Trace_Text = "##138436",
        Trace_Icon = "",
        TraceId = 8000,
        LimitLevel = 40
    },
    [5170000] = {
        id = 5170000,
        Trace_Title = "##138394",
        Trace_Text = "##138421",
        Trace_Icon = "chirstmas_icon_01",
        TraceId = 5043,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[7],
        Percentage = Table_ActivityStepShow_t.Percentage[2]
    },
    [5170001] = {
        id = 5170001,
        Trace_Title = "##138394",
        Trace_Text = "##138397",
        Trace_Icon = "chirstmas_icon_01",
        TraceId = 5043,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[7],
        Percentage = Table_ActivityStepShow_t.Percentage[3]
    },
    [5170002] = {
        id = 5170002,
        Trace_Title = "##138394",
        Trace_Text = "##138403",
        Trace_Icon = "chirstmas_icon_01",
        TraceId = 5043,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[7],
        Percentage = Table_ActivityStepShow_t.Percentage[5]
    },
    [5170003] = {
        id = 5170003,
        Trace_Title = "##138394",
        Trace_Text = "##138390",
        Trace_Icon = "chirstmas_icon_01",
        TraceId = 5043,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[7],
        Percentage = Table_ActivityStepShow_t.Percentage[7]
    },
    [5170004] = {
        id = 5170004,
        Trace_Title = "##138394",
        Trace_Text = "##138402",
        Trace_Icon = "chirstmas_icon_01",
        TraceId = 5043,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[7],
        Percentage = Table_ActivityStepShow_t.Percentage[1]
    },
    [5170005] = {
        id = 5170005,
        Trace_Title = "##138394",
        Trace_Text = "##138401",
        Trace_Icon = "chirstmas_icon_01",
        TraceId = 5043,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[7],
        Percentage = Table_ActivityStepShow_t.Percentage[2]
    },
    [5170006] = {
        id = 5170006,
        Trace_Title = "##138394",
        Trace_Text = "##138395",
        Trace_Icon = "chirstmas_icon_01",
        TraceId = 5043
    },
    [5340000] = {
        id = 5340000,
        Trace_Title = "20:30~21:00",
        Trace_Text = "##138422",
        TraceId = 5042,
        HideMapName = 1
    },
    [5350000] = {
        id = 5350000,
        Trace_Title = "20:30~21:00",
        TraceId = 5042,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[7]
    },
    [5360000] = {
        id = 5360000,
        Trace_Title = "20:30~21:00",
        TraceId = 5042,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[1]
    },
    [5370000] = {
        id = 5370000,
        Trace_Title = "20:30~21:00",
        TraceId = 5042,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[2]
    },
    [5380000] = {
        id = 5380000,
        Trace_Title = "20:30~21:00",
        TraceId = 5042,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[3]
    },
    [5390000] = {
        id = 5390000,
        Trace_Title = "20:30~21:00",
        TraceId = 5042,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[5]
    },
    [5400000] = {
        id = 5400000,
        Trace_Title = "20:30~21:00",
        TraceId = 5042,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[7]
    },
    [5410000] = {
        id = 5410000,
        Trace_Title = "20:30~21:00",
        TraceId = 5042,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[1]
    },
    [5420000] = {
        id = 5420000,
        Trace_Title = "20:30~21:00",
        TraceId = 5042,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[2]
    },
    [5430000] = {
        id = 5430000,
        Trace_Title = "20:30~21:00",
        TraceId = 5042,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[3]
    },
    [5440000] = {
        id = 5440000,
        Trace_Title = "##138428",
        Trace_Text = "##138405",
        Trace_Icon = "love_icon_01",
        TraceId = 31004,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[6],
        Percentage = Table_ActivityStepShow_t.Percentage[4],
        LimitLevel = 12
    },
    [5480000] = {
        id = 5480000,
        Trace_Title = "##138386",
        Trace_Text = "##138425",
        Trace_Icon = "series_emo",
        TraceId = 31008,
        LimitLevel = 12
    },
    [6010000] = {
        id = 6010000,
        Trace_Title = "",
        Trace_Text = "",
        Trace_Icon = "",
        MapInfo = Table_ActivityStepShow_t.MapInfo[1]
    },
    [6040000] = { id = 6040000, Trace_Title = "##138429", Trace_Text = "##138410", Trace_Icon = "" },
    [6050000] = { id = 6050000, Trace_Title = "##138411", Trace_Text = "##138414", Trace_Icon = "" },
    [6060000] = { id = 6060000, Trace_Title = "##138413", Trace_Text = "##138431", Trace_Icon = "" },
    [6070000] = {
        id = 6070000,
        Trace_Title = "##138424",
        Trace_Text = "##138432",
        Trace_Icon = "love_icon_01",
        TraceId = 31005,
        LimitLevel = 12
    },
    [6080000] = {
        id = 6080000,
        Trace_Title = "##138424",
        Trace_Text = "##138433",
        Trace_Icon = "love_icon_01",
        TraceId = 31006,
        LimitLevel = 12
    },
    [6090000] = {
        id = 6090000,
        Trace_Title = "##138424",
        Trace_Text = "##138391",
        Trace_Icon = "love_icon_01",
        TraceId = 31007,
        LimitLevel = 12
    },
    [6100000] = {
        id = 6100000,
        Trace_Title = "##138427",
        Trace_Text = "##120560",
        TraceId = 5043,
        LimitLevel = 12
    },
    [6110000] = {
        id = 6110000,
        Trace_Title = "##138387",
        Trace_Text = "##138409",
        TraceId = 31004,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[1],
        Percentage = Table_ActivityStepShow_t.Percentage[4],
        LimitLevel = 12
    },
    [6120000] = { id = 6120000, Trace_Title = "##138426", Trace_Text = "##138388", TraceId = 31007 },
    [6130000] = {
        id = 6130000,
        Trace_Title = "##117023",
        Trace_Text = "##138398",
        TraceId = 3028,
        LimitLevel = 12
    },
    [6760000] = {
        id = 6760000,
        Trace_Title = "##138399",
        Trace_Text = "##138406",
        Trace_Icon = "love_icon_01",
        TraceId = 31019,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[2],
        Percentage = Table_ActivityStepShow_t.Percentage[4],
        LimitLevel = 12
    },
    [6770000] = {
        id = 6770000,
        Trace_Title = "##138404",
        Trace_Text = "##138396",
        Trace_Icon = "101",
        TraceId = 31023
    },
    [6780000] = {
        id = 6780000,
        Trace_Title = "##138404",
        Trace_Text = "##138393",
        Trace_Icon = "101",
        TraceId = 31023
    },
    [6800000] = {
        id = 6800000,
        Trace_Title = "##138415",
        Trace_Text = "##138434",
        Trace_Icon = "series_emo",
        TraceId = 31031,
        HideMapName = 1
    },
    [6810000] = {
        id = 6810000,
        Trace_Title = "##138400",
        Trace_Text = "##138392",
        Trace_Icon = "series_emo",
        TraceId = 31033,
        HideMapName = 1
    },
    [6880000] = {
        id = 6880000,
        Trace_Title = "##102684",
        Trace_Text = "##138418",
        Trace_Icon = "haogan",
        TraceId = 31013,
        LimitLevel = 12
    },
    [6890000] = {
        id = 6890000,
        Trace_Title = "##138423",
        Trace_Text = "##138407",
        Trace_Icon = "love_icon_01",
        TraceId = 31036,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[6],
        Percentage = Table_ActivityStepShow_t.Percentage[4],
        LimitLevel = 12
    },
    [6900000] = {
        id = 6900000,
        Trace_Title = "##284802",
        Trace_Text = "##284801",
        Trace_Icon = "102",
        TraceId = 31039
    },
    [6910000] = {
        id = 6910000,
        Trace_Title = "##284806",
        Trace_Text = "##284805",
        Trace_Icon = "love_icon_01",
        TraceId = 31040,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[6],
        Percentage = Table_ActivityStepShow_t.Percentage[4],
        LimitLevel = 12
    },
    [6920000] = {
        id = 6920000,
        Trace_Title = "##299986",
        Trace_Text = "##299988",
        Trace_Icon = "haogan",
        TraceId = 31042
    },
    [6990000] = {
        id = 6990000,
        Trace_Title = "##289496",
        Trace_Text = "##289497",
        Trace_Icon = "Top2",
        TraceId = 31049
    },
    [7010000] = {
        id = 7010000,
        Trace_Title = "##299511",
        Trace_Text = "##299546",
        Trace_Icon = "series_emo",
        TraceId = 31051,
        HideMapName = 1,
        LimitLevel = 12,
        Type = 2,
        Param = Table_ActivityStepShow_t.Param[1]
    },
    [7020000] = {
        id = 7020000,
        Trace_Title = "##309781",
        Trace_Text = "##309780",
        Trace_Icon = "modaopaoda",
        TraceId = 31104,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[5],
        MenuId = 3000021
    },
    [7040000] = {
        id = 7040000,
        Trace_Title = "##306437",
        Trace_Text = "##306436",
        TraceId = 31078,
        LimitLevel = 12
    },
    [7080000] = {
        id = 7080000,
        Trace_Title = "##531248",
        Trace_Text = "##531249",
        Trace_Icon = "series_long",
        TraceId = 31123,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[3],
        Percentage = Table_ActivityStepShow_t.Percentage[6],
        LimitLevel = 121
    },
    [7090000] = {
        id = 7090000,
        Trace_Title = "##531246",
        Trace_Text = "##531247",
        Trace_Icon = "series_emo",
        TraceId = 31089
    },
    [7190000] = {
        id = 7190000,
        Trace_Title = "##309121",
        Trace_Text = "##309120",
        Trace_Icon = "series_emo",
        TraceId = 31090,
        HideMapName = 1
    },
    [7200000] = {
        id = 7200000,
        Trace_Title = "##312388",
        Trace_Text = "##312393",
        Trace_Icon = "series_tianshi",
        TraceId = 31120,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[3],
        Percentage = Table_ActivityStepShow_t.Percentage[4],
        LimitLevel = 12
    },
    [7210000] = {
        id = 7210000,
        Trace_Title = "##312394",
        Trace_Text = "##312393",
        Trace_Icon = "series_tianshi",
        TraceId = 31120,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[3],
        Percentage = Table_ActivityStepShow_t.Percentage[4],
        LimitLevel = 12
    },
    [7220000] = {
        id = 7220000,
        Trace_Title = "##312389",
        Trace_Text = "##312393",
        Trace_Icon = "series_tianshi",
        TraceId = 31120,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[3],
        Percentage = Table_ActivityStepShow_t.Percentage[4],
        LimitLevel = 12
    },
    [7230000] = {
        id = 7230000,
        Trace_Title = "##312387",
        Trace_Text = "##312393",
        Trace_Icon = "series_tianshi",
        TraceId = 31120,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[3],
        Percentage = Table_ActivityStepShow_t.Percentage[4],
        LimitLevel = 12
    },
    [7240000] = {
        id = 7240000,
        Trace_Title = "##312391",
        Trace_Text = "##312393",
        Trace_Icon = "series_tianshi",
        TraceId = 31120,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[3],
        Percentage = Table_ActivityStepShow_t.Percentage[4],
        LimitLevel = 12
    },
    [7260000] = {
        id = 7260000,
        Trace_Title = "##312390",
        Trace_Text = "##312392",
        Trace_Icon = "star_v3",
        TraceId = 31118
    },
    [7270000] = {
        id = 7270000,
        Trace_Title = "##312396",
        Trace_Text = "##312385",
        Trace_Icon = "star_v3",
        TraceId = 31119
    },
    [7280000] = {
        id = 7280000,
        Trace_Title = "##312386",
        Trace_Text = "##312395",
        Trace_Icon = "icon_27",
        TraceId = 31120,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[4],
        Percentage = Table_ActivityStepShow_t.Percentage[4],
        LimitLevel = 12
    },
    [7290000] = {
        id = 7290000,
        Trace_Title = "##312386",
        Trace_Text = "##312395",
        Trace_Icon = "icon_27",
        TraceId = 31120,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[4],
        Percentage = Table_ActivityStepShow_t.Percentage[4],
        LimitLevel = 12
    },
    [7300000] = {
        id = 7300000,
        Trace_Title = "##312386",
        Trace_Text = "##312395",
        Trace_Icon = "icon_27",
        TraceId = 31120,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[4],
        Percentage = Table_ActivityStepShow_t.Percentage[4],
        LimitLevel = 12
    },
    [7310000] = {
        id = 7310000,
        Trace_Title = "##312386",
        Trace_Text = "##312395",
        Trace_Icon = "icon_27",
        TraceId = 31120,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[4],
        Percentage = Table_ActivityStepShow_t.Percentage[4],
        LimitLevel = 12
    },
    [7320000] = {
        id = 7320000,
        Trace_Title = "##312386",
        Trace_Text = "##312395",
        Trace_Icon = "icon_27",
        TraceId = 31120,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[4],
        Percentage = Table_ActivityStepShow_t.Percentage[4],
        LimitLevel = 12
    },
    [7360000] = {
        Trace_Title = "##315280",
        Trace_Text = "##315279",
        Trace_Icon = "love_icon_01",
        TraceId = 31122,
        HideMapName = 1,
        LimitLevel = 12
    },
    [7400000] = {
        id = 7400000,
        Trace_Title = "##315281",
        Trace_Text = "##315282",
        Trace_Icon = "haogan",
        TraceId = 31127,
        LimitLevel = 12
    },
    [7410000] = {
        id = 7410000,
        Trace_Title = "##781122",
        Trace_Text = "##781121",
        Trace_Icon = "ui_HP_1",
        TraceId = 31133,
        LimitLevel = 12
    },
    [7420000] = {
        id = 7420000,
        Trace_Title = "##138427",
        Trace_Text = "##531245",
        TraceId = 5043,
        LimitLevel = 12
    },
    [7430000] = {
        id = 7430000,
        Trace_Title = "##117023",
        Trace_Text = "##788180",
        TraceId = 3028,
        LimitLevel = 12
    },
    [7450000] = {
        id = 7450000,
        Trace_Title = "##1056136",
        Trace_Text = "##1057145",
        Trace_Icon = "series_emo",
        TraceId = 31158,
        HideMapName = 1
    },
    [7470000] = {
        id = 7470000,
        Trace_Title = "##1056135",
        Trace_Text = "##1056137",
        Trace_Icon = "love_icon_01",
        TraceId = 31157,
        HideMapName = 1,
        Trace_Progress = Table_ActivityStepShow_t.Trace_Progress[2],
        Percentage = Table_ActivityStepShow_t.Percentage[4],
        LimitLevel = 12
    },
    [7480000] = {
        id = 7480000,
        Trace_Title = "##1056134",
        Trace_Text = "##1056139",
        TraceId = 31159,
        LimitLevel = 12
    },
    [7490000] = {
        id = 7490000,
        Trace_Title = "##1111472",
        Trace_Text = "##1111473",
        Trace_Icon = "Fellow",
        TraceId = 31162,
        LimitLevel = 12
    },
    [7500000] = {
        id = 7500000,
        Trace_Title = "##1098887",
        Trace_Text = "##1098888",
        Trace_Icon = "haogan",
        TraceId = 31166,
        LimitLevel = 12
    },
    [7590000] = {
        id = 7590000,
        Trace_Title = "##1132591",
        Trace_Text = "##1131650",
        Trace_Icon = "ui_HP_2",
        TraceId = 31162,
        LimitLevel = 12
    },
    [7630000] = {
        id = 7630000,
        Trace_Title = "##1160173",
        Trace_Text = "##1160174",
        Trace_Icon = "Neutral",
        TraceId = 31253,
        LimitLevel = 12
    },
    [7650000] = {
        id = 7650000,
        Trace_Title = "##1151309",
        Trace_Text = "##1151310",
        Trace_Icon = "101",
        TraceId = 31236,
        LimitLevel = 12
    },
    [7660000] = {
        id = 7660000,
        Trace_Title = "##1151311",
        Trace_Text = "##1151312",
        Trace_Icon = "105",
        TraceId = 31243,
        LimitLevel = 12
    },
    [7690000] = {
        id = 7690000,
        Trace_Title = "##1206917",
        Trace_Text = "##1206918",
        TraceId = 3028,
        LimitLevel = 12
    },
    [7700000] = {
        id = 7700000,
        Trace_Title = "##1218822",
        Trace_Text = "##1218823",
        Trace_Icon = "chirstmas_icon_01",
        TraceId = 30050,
        LimitLevel = 12
    }
}
local cell_mt = {
    __index = {
        MapInfo = _EmptyTable,
        Param = _EmptyTable,
        Percentage = _EmptyTable,
        Trace_Icon = "celebration_icon_01",
        Trace_Progress = _EmptyTable,
        Trace_Text = "##138412",
        Trace_Title = "21:00~21:30",
        UnShowMaps = _EmptyTable,
        id = 7360000
    }
}
for _, d in pairs(Table_ActivityStepShow) do
    setmetatable(d, cell_mt)
end
