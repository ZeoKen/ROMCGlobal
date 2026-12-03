-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Hint_TiShiZhiYin/Table_GuideID.txt

Table_GuideID_t = {
    EffectPos = {
        { x = 0, y = -40 }, { x = 0, y = -12 }, { x = -999, y = -999 }, { x = -170, y = 0 },
        { x = -38.1, y = -10.26 }
    },
    hollows = {
        { "taskQuestBG" }, { "BgTex" },
        {
            { "addPointPageCenterRegion", 0 }, { "addPointPageCenterRegion", 1 },
            { "addPointPageCenterRegion", 4 }, { "addPointPageCenterRegion", 5 }
        },
        {
            { "addPointPageCenterRegion", 0 }, { "addPointPageCenterRegion", 2 },
            { "addPointPageCenterRegion", 4 }
        },
        {
            { "addPointPageCenterRegion", 2 }, { "addPointPageCenterRegion", 3 },
            { "addPointPageCenterRegion", 4 }
        },
        {
            { "addPointPageCenterRegion", 0 }, { "addPointPageCenterRegion", 3 },
            { "addPointPageCenterRegion", 4 }
        },
        {
            { "addPointPageCenterRegion", 0 }, { "addPointPageCenterRegion", 1 },
            { "addPointPageCenterRegion", 5 }
        },
        {
            { "addPointPageCenterRegion", 1 }, { "addPointPageCenterRegion", 4 },
            { "addPointPageCenterRegion", 5 }
        },
        {
            { "addPointPageCenterRegion", 0 }, { "addPointPageCenterRegion", 1 },
            { "addPointPageCenterRegion", 4 }
        },
        {
            { "addPointPageCenterRegion", 1 }, { "addPointPageCenterRegion", 2 },
            { "addPointPageCenterRegion", 3 }
        },
        {
            { "addPointPageCenterRegion", 0 }, { "addPointPageCenterRegion", 2 },
            { "addPointPageCenterRegion", 3 }, { "addPointPageCenterRegion", 4 }
        },
        {
            { "addPointPageCenterRegion", 1 }, { "addPointPageCenterRegion", 2 },
            { "addPointPageCenterRegion", 4 }
        },
        { "AutoShortCut" }, { "ShortCut" }, { "ContentsWidget" }, { { "Root", 0 } },
        {
            { "addPointPageCenterRegion", 3 }, { "addPointPageCenterRegion", 4 },
            { "addPointPageCenterRegion", 5 }
        },
        { "DifficultyBg" }, { "ViewportBg" }, { "SelectEffect" }, { "SelfUpLeft" }, { "rbook" },
        { "LuckyPlayerActiveLeb" }, { "zoomArea" }, { "defaultColorWidget" },
        { "customColorWidget" }, { "GameTime" }, { "cellBg" }, { "FourthSkillBG" }
    },
    offset = { { x = 106.2, y = -130.4 }, { x = -187.6, y = 104.99 }, { x = -211.6, y = -110 } },
    position = {
        { x = 212, y = -45 }, { x = 104, y = -133 }, { x = -50, y = 150 }, { x = 50, y = -90 },
        { x = -185, y = 41 }, { x = -140, y = 150 }, { x = -50, y = -85 }, { x = 10, y = -98 },
        { x = 177, y = 243 }, { x = 360, y = 193 }, { x = 203, y = -170 }, { x = -437, y = 149 },
        { x = -155, y = 86 }, { x = -160, y = 140 }, { x = 300, y = -80 }, { x = 58, y = -151 },
        { x = -416, y = -151 }, { x = -85, y = 306 }, { x = 225, y = 178 }, { x = -118, y = -97 },
        { x = 0, y = 0 }, { x = 0, y = 80 }, { x = 230, y = 80 }, { x = 0, y = 0, z = 0 },
        { x = -232, y = 202 }, { x = 129, y = 150 }, { x = -160, y = 220 }, { x = -100, y = -80 },
        { x = -326, y = -193 }, { x = -2, y = 2 }, { x = -326, y = -168 }, { x = -360, y = -291 },
        { x = -4, y = 62 }, { x = 404, y = -95 }, { x = -368, y = -125 }, { x = -450, y = 0 },
        { x = -206, y = -3 }, { x = -103, y = 143 }, { x = -57, y = -113 }, { x = -518, y = -126 },
        { x = 152, y = 143 }
    },
    rotation = {
        { x = 0, y = 0, z = 0 }, { x = 180, y = 180, z = 0 }, { x = 0, y = 180, z = 0 },
        { x = 0, y = 0, z = -180 }
    }
}
Table_GuideID = {
    [1] = {
        Explain = "##117405",
        ButtonID = 101,
        text = "##117368",
        position = Table_GuideID_t.position[2],
        rotation = Table_GuideID_t.rotation[2],
        offset = Table_GuideID_t.offset[1],
        press = 1
    },
    [2] = {
        id = 2,
        Explain = "##117372",
        uiID = "Charactor",
        ButtonID = 5,
        press = 1,
        FailJump = 1
    },
    [3] = {
        id = 3,
        Explain = "##117362",
        Preguide = 1,
        optionId = 1,
        uiID = "Charactor",
        ButtonID = 6,
        press = 1
    },
    [4] = {
        id = 4,
        Explain = "##117366",
        Preguide = 471,
        uiID = "Charactor",
        ButtonID = 7,
        press = 1,
        FailJump = 1
    },
    [5] = {
        id = 5,
        Explain = "##117407",
        Preguide = 4,
        uiID = "Charactor",
        ButtonID = 8,
        press = 1,
        FailJump = 1
    },
    [6] = {
        id = 6,
        Explain = "##117362",
        Preguide = 2,
        optionId = 1,
        uiID = "Charactor",
        ButtonID = 12,
        press = 0
    },
    [10] = { id = 10, Explain = "##117369", uiID = "DialogView", ButtonID = 10, press = 1 },
    [11] = {
        id = 11,
        Explain = "##117380",
        Preguide = 10,
        uiID = "HappyShop",
        ButtonID = 11,
        targetID = 12001,
        press = 1,
        ServerEvent = "GuideEvent_SessionShopQueryShopConfigCmd",
        FailJump = 1
    },
    [12] = {
        id = 12,
        Explain = "##117375",
        Preguide = 11,
        optionId = 2,
        uiID = "HappyShop",
        ButtonID = 16,
        text = "##117393",
        position = Table_GuideID_t.position[5],
        rotation = Table_GuideID_t.rotation[1],
        press = 0
    },
    [13] = {
        id = 13,
        Explain = "##117396",
        Preguide = 12,
        uiID = "HappyShop",
        ButtonID = 17,
        press = 1,
        FailJump = 1
    },
    [14] = {
        id = 14,
        Explain = "##117386",
        Preguide = 13,
        uiID = "HappyShop",
        ButtonID = 15,
        press = 1,
        FailJump = 1
    },
    [21] = {
        id = 21,
        Explain = "##1275518",
        Preguide = 40,
        ButtonID = 205,
        press = 1,
        FailJump = 1,
        SpecialID = 0
    },
    [22] = {
        id = 22,
        Explain = "##117367",
        optionId = 3,
        uiID = "SkillView",
        ButtonID = 32,
        press = 0,
        SpecialID = 1,
        IsJump = 1
    },
    [23] = {
        id = 23,
        Explain = "##117391",
        Preguide = 22,
        uiID = "SkillView",
        ButtonID = 30,
        press = 1,
        FailJump = 1
    },
    [24] = {
        id = 24,
        Explain = "##117389",
        Preguide = 23,
        uiID = "SkillView",
        ButtonID = 31,
        press = 1,
        FailJump = 1
    },
    [25] = {
        id = 25,
        Explain = "##117383",
        Preguide = 24,
        uiID = "Charactor",
        ButtonID = 5,
        press = 1,
        FailJump = 1
    },
    [30] = { id = 30, Explain = "##117404", uiID = "PackageView", ButtonID = 103, press = 1 },
    [31] = {
        id = 31,
        Explain = "##117402",
        Preguide = 30,
        uiID = "PackageView",
        ButtonID = 35,
        press = 1,
        FailJump = 1
    },
    [40] = { id = 40, Explain = "##117403", ButtonID = 102, press = 1 },
    [41] = { id = 41, Explain = "##117390", Preguide = 40, ButtonID = 106, press = 1, FailJump = 1 },
    [42] = {
        id = 42,
        Explain = "##117400",
        Preguide = 41,
        uiID = "AdventurePanel",
        ButtonID = 40,
        press = 1,
        FailJump = 1
    },
    [48] = {
        id = 48,
        Explain = "##117377",
        Preguide = 41,
        uiID = "AdventurePanel",
        ButtonID = 41,
        press = 1,
        FailJump = 1
    },
    [50] = { id = 50, Explain = "##117382", uiID = "DialogView", ButtonID = 18, press = 1 },
    [51] = {
        id = 51,
        Explain = "##117406",
        Preguide = 50,
        uiID = "HappyShop",
        ButtonID = 19,
        targetID = 14076,
        press = 1,
        ServerEvent = "GuideEvent_SessionShopQueryShopConfigCmd",
        FailJump = 1
    },
    [52] = {
        id = 52,
        Explain = "##117408",
        Preguide = 51,
        uiID = "HappyShop",
        ButtonID = 17,
        press = 1,
        FailJump = 1
    },
    [55] = {
        id = 55,
        Explain = "##117371",
        Preguide = 492,
        uiID = "PicMakeCell",
        ButtonID = 20,
        press = 1,
        FailJump = 1,
        IsJump = 1
    },
    [56] = {
        id = 56,
        Explain = "##117394",
        uiID = "DialogView",
        ButtonID = 21,
        press = 1,
        FailJump = 1
    },
    [60] = {
        id = 60,
        Explain = "##117395",
        Preguide = 61,
        uiID = "UIViewControllerAdventureSkill",
        ButtonID = 36,
        press = 1
    },
    [61] = { id = 61, Explain = "##117398", uiID = "DialogView", ButtonID = 37, press = 1 },
    [62] = {
        id = 62,
        Explain = "##117397",
        Preguide = 60,
        uiID = "UIViewAdventureSkillDetail",
        ButtonID = 38,
        press = 1,
        FailJump = 1
    },
    [63] = {
        id = 63,
        Explain = "##117392",
        Preguide = 62,
        uiID = "UIViewControllerAdventureSkill",
        ButtonID = 39,
        press = 1,
        FailJump = 1
    },
    [64] = {
        id = 64,
        Explain = "##117387",
        Preguide = 61,
        uiID = "UIViewControllerAdventureSkill",
        ButtonID = 45,
        press = 1
    },
    [65] = { id = 65, Explain = "##117379", ButtonID = 103, press = 1 },
    [66] = {
        id = 66,
        Explain = "##117374",
        Preguide = 65,
        uiID = "PackageView",
        ButtonID = 201,
        press = 1
    },
    [67] = { id = 67, Explain = "##117378", ButtonID = 202, press = 1 },
    [70] = { id = 70, Explain = "##780927", ButtonID = 131, press = 1 },
    [71] = { id = 71, Explain = "##780948", ButtonID = 132, press = 1 },
    [72] = { id = 72, Explain = "##780934", ButtonID = 132, BubbleID = 27, press = 1, FailJump = 1 },
    [73] = {
        id = 73,
        Explain = "##780920",
        ButtonID = 110,
        text = "##789742",
        position = Table_GuideID_t.position[9],
        rotation = Table_GuideID_t.rotation[1],
        offset = Table_GuideID_t.offset[2],
        press = 1,
        FailJump = 1
    },
    [74] = {
        id = 74,
        Explain = "##117403",
        ButtonID = 102,
        text = "##789743",
        position = Table_GuideID_t.position[10],
        rotation = Table_GuideID_t.rotation[1],
        offset = Table_GuideID_t.offset[3],
        press = 1,
        FailJump = 1
    },
    [75] = {
        id = 75,
        Explain = "##780938",
        Preguide = 73,
        uiID = "PhotographPanel",
        ButtonID = 111,
        press = 1,
        FailJump = 1
    },
    [76] = { id = 76, Explain = "##117370", ButtonID = 107, press = 1, FailJump = 1 },
    [77] = {
        id = 77,
        Explain = "##780945",
        ButtonID = 133,
        text = "##781428",
        position = Table_GuideID_t.position[11],
        press = 1,
        FailJump = 0
    },
    [78] = { id = 78, Explain = "##780921", BubbleID = 28, press = 0, guideLockMonster = 10329 },
    [79] = {
        id = 79,
        Explain = "##117405",
        ButtonID = 101,
        text = "##117368",
        position = Table_GuideID_t.position[12],
        rotation = Table_GuideID_t.rotation[2],
        offset = Table_GuideID_t.offset[1],
        press = 1
    },
    [80] = {
        id = 80,
        Explain = "##117372",
        Preguide = 79,
        uiID = "Charactor",
        ButtonID = 5,
        press = 1,
        FailJump = 1
    },
    [81] = {
        id = 81,
        Explain = "##780933",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780937",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[3]
    },
    [82] = {
        id = 82,
        Explain = "##780927",
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [83] = {
        id = 83,
        Explain = "##780906",
        ButtonID = 150,
        text = "##789588",
        position = Table_GuideID_t.position[14],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [84] = {
        id = 84,
        Explain = "##780934",
        ButtonID = 132,
        text = "##784467",
        position = Table_GuideID_t.position[11],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [85] = { id = 85, Explain = "##780936", Preguide = 76, uiID = "", BubbleID = 30, press = 0 },
    [86] = {
        id = 86,
        Explain = "##780933",
        Preguide = 80,
        uiID = "Charactor",
        text = "##832713",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[4]
    },
    [87] = {
        id = 87,
        Explain = "##780933",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780957",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[5]
    },
    [88] = {
        id = 88,
        Explain = "##131197",
        ButtonID = 145,
        text = "##780950",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [89] = {
        id = 89,
        Explain = "##780951",
        Preguide = 80,
        uiID = "Charactor",
        text = "##832715",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[4]
    },
    [90] = {
        id = 90,
        Explain = "##780932",
        Preguide = 80,
        uiID = "Charactor",
        text = "##1242803",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[6]
    },
    [91] = {
        id = 91,
        Explain = "##780935",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780918",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[7]
    },
    [92] = {
        id = 92,
        Explain = "##780952",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780904",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[5]
    },
    [93] = {
        id = 93,
        Explain = "##780923",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780943",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[5]
    },
    [94] = {
        id = 94,
        Explain = "##780941",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780905",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[8]
    },
    [95] = {
        id = 95,
        Explain = "##780949",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780912",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[5]
    },
    [96] = {
        id = 96,
        Explain = "##780940",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780916",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[8]
    },
    [97] = {
        id = 97,
        Explain = "##780913",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780958",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[9]
    },
    [98] = {
        id = 98,
        Explain = "##780929",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780946",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[7]
    },
    [99] = {
        id = 99,
        Explain = "##780960",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780931",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[9]
    },
    [100] = { id = 100, Explain = "##117364", uiID = "", BubbleID = 1, press = 0 },
    [101] = { id = 101, Explain = "##117401", uiID = "", BubbleID = 3, press = 0 },
    [102] = { id = 102, Explain = "##117381", uiID = "", BubbleID = 4, press = 0 },
    [110] = { id = 110, Explain = "##117370", ButtonID = 107, press = 1 },
    [111] = {
        id = 111,
        Explain = "##117388",
        uiID = "",
        BubbleID = 10,
        press = 0,
        RepeatDeltaTime = 60
    },
    [112] = { id = 112, Explain = "##117363", Preguide = 110, uiID = "", BubbleID = 15, press = 0 },
    [113] = { id = 113, Explain = "##117365", Preguide = 110, uiID = "", BubbleID = 17, press = 0 },
    [114] = { id = 114, Explain = "##117373", Preguide = 110, uiID = "", BubbleID = 21, press = 0 },
    [115] = { id = 115, Explain = "##117376", Preguide = 110, uiID = "", BubbleID = 22, press = 0 },
    [116] = { id = 116, Explain = "##117388", Preguide = 110, uiID = "", BubbleID = 24, press = 0 },
    [117] = { id = 117, Explain = "##1234789", Preguide = 76, uiID = "", BubbleID = 25, press = 0 },
    [118] = { id = 118, Explain = "##780919", Preguide = 76, uiID = "", press = 0 },
    [119] = { id = 119, Explain = "##789587", BubbleID = 26, press = 0, guideLockMonster = 62813 },
    [120] = { id = 120, Explain = "##117385", BubbleID = 20, press = 0, guideLockMonster = 10002 },
    [121] = { id = 121, Explain = "##283050", BubbleID = 23, press = 0, guideLockMonster = 10202 },
    [125] = { id = 125, Explain = "##117399", uiID = "", press = 0 },
    [130] = { id = 130, Explain = "##283049", BubbleID = 20, press = 0, guideLockMonster = 53437 },
    [131] = {
        id = 131,
        Explain = "##530345",
        ButtonID = 132,
        text = "##530331",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [132] = {
        id = 132,
        ButtonID = 133,
        text = "##530401",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [133] = {
        id = 133,
        ButtonID = 134,
        text = "##530382",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [134] = {
        id = 134,
        ButtonID = 135,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [135] = {
        id = 135,
        ButtonID = 136,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [136] = {
        id = 136,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [137] = {
        id = 137,
        Explain = "##530419",
        ButtonID = 136,
        text = "##530392",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [138] = {
        id = 138,
        ButtonID = 132,
        text = "##530378",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [139] = {
        id = 139,
        ButtonID = 133,
        text = "##530415",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [140] = {
        id = 140,
        ButtonID = 135,
        text = "##530399",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [141] = {
        id = 141,
        ButtonID = 134,
        text = "##530406",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [142] = {
        id = 142,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [143] = {
        id = 143,
        Explain = "##530341",
        ButtonID = 132,
        text = "##1234790",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [144] = {
        id = 144,
        ButtonID = 133,
        text = "##530412",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [145] = {
        id = 145,
        ButtonID = 134,
        text = "##530393",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [146] = {
        id = 146,
        ButtonID = 135,
        text = "##530370",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [147] = {
        id = 147,
        ButtonID = 136,
        text = "##530406",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [148] = {
        id = 148,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [149] = {
        id = 149,
        Explain = "##530343",
        ButtonID = 141,
        text = "##530411",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [150] = {
        id = 150,
        Explain = "##530377",
        ButtonID = 136,
        text = "##530344",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [151] = {
        id = 151,
        ButtonID = 132,
        text = "##530407",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [152] = {
        id = 152,
        ButtonID = 133,
        text = "##530415",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [153] = {
        id = 153,
        ButtonID = 135,
        text = "##530399",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [154] = {
        id = 154,
        ButtonID = 134,
        text = "##530406",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [155] = {
        id = 155,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [156] = {
        id = 156,
        Explain = "##530354",
        ButtonID = 136,
        text = "##530344",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [157] = {
        id = 157,
        ButtonID = 132,
        text = "##530410",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [158] = {
        id = 158,
        ButtonID = 133,
        text = "##530379",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [159] = {
        id = 159,
        ButtonID = 135,
        text = "##530399",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [160] = {
        id = 160,
        ButtonID = 134,
        text = "##530406",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [161] = {
        id = 161,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [162] = {
        id = 162,
        Explain = "##530388",
        ButtonID = 136,
        text = "##530344",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [163] = {
        id = 163,
        ButtonID = 132,
        text = "##530358",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [164] = {
        id = 164,
        ButtonID = 134,
        text = "##530404",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [165] = {
        id = 165,
        ButtonID = 133,
        text = "##530417",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [166] = {
        id = 166,
        ButtonID = 135,
        text = "##530406",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [167] = {
        id = 167,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [168] = {
        id = 168,
        Explain = "##530409",
        ButtonID = 136,
        text = "##530344",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [169] = {
        id = 169,
        ButtonID = 132,
        text = "##530408",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [170] = {
        id = 170,
        ButtonID = 133,
        text = "##530369",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [171] = {
        id = 171,
        ButtonID = 135,
        text = "##530399",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [172] = {
        id = 172,
        ButtonID = 134,
        text = "##530360",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [173] = {
        id = 173,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [174] = {
        id = 174,
        Explain = "##530342",
        ButtonID = 136,
        text = "##530344",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [175] = {
        id = 175,
        ButtonID = 132,
        text = "##530367",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [176] = {
        id = 176,
        ButtonID = 133,
        text = "##530428",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [177] = {
        id = 177,
        ButtonID = 135,
        text = "##530399",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [178] = {
        id = 178,
        ButtonID = 134,
        text = "##530360",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [179] = {
        id = 179,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [180] = {
        id = 180,
        Explain = "##530381",
        ButtonID = 136,
        text = "##530344",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [181] = {
        id = 181,
        ButtonID = 132,
        text = "##530380",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [182] = {
        id = 182,
        ButtonID = 133,
        text = "##530372",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [183] = {
        id = 183,
        ButtonID = 135,
        text = "##530399",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [184] = {
        id = 184,
        ButtonID = 134,
        text = "##530360",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [185] = {
        id = 185,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [186] = {
        id = 186,
        Explain = "##530365",
        ButtonID = 132,
        text = "##1234790",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [187] = {
        id = 187,
        ButtonID = 133,
        text = "##530375",
        position = Table_GuideID_t.position[11],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [188] = {
        id = 188,
        ButtonID = 134,
        text = "##530393",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [189] = {
        id = 189,
        ButtonID = 135,
        text = "##530399",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [190] = {
        id = 190,
        ButtonID = 136,
        text = "##530344",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [191] = {
        id = 191,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [192] = {
        id = 192,
        Explain = "##530396",
        ButtonID = 132,
        text = "##1234792",
        position = Table_GuideID_t.position[11],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [193] = {
        id = 193,
        ButtonID = 133,
        text = "##530346",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [194] = {
        id = 194,
        ButtonID = 134,
        text = "##530336",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [195] = {
        id = 195,
        ButtonID = 135,
        text = "##776858",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [196] = {
        id = 196,
        ButtonID = 136,
        text = "##530344",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [197] = {
        id = 197,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [198] = {
        id = 198,
        Explain = "##530356",
        ButtonID = 132,
        text = "##530397",
        position = Table_GuideID_t.position[11],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [199] = {
        id = 199,
        ButtonID = 133,
        text = "##530337",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [200] = {
        id = 200,
        ButtonID = 134,
        text = "##530332",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [201] = {
        id = 201,
        ButtonID = 135,
        text = "##530399",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [202] = {
        id = 202,
        ButtonID = 136,
        text = "##530344",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [203] = {
        id = 203,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [204] = {
        id = 204,
        Explain = "##530385",
        ButtonID = 132,
        text = "##530330",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [205] = {
        id = 205,
        ButtonID = 133,
        text = "##530359",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [206] = {
        id = 206,
        ButtonID = 134,
        text = "##530332",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [207] = {
        id = 207,
        ButtonID = 135,
        text = "##530399",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [208] = {
        id = 208,
        ButtonID = 136,
        text = "##530344",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [209] = {
        id = 209,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [210] = {
        id = 210,
        Explain = "##530394",
        ButtonID = 132,
        text = "##530374",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [211] = {
        id = 211,
        ButtonID = 133,
        text = "##807855",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [212] = {
        id = 212,
        ButtonID = 134,
        text = "##530382",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [213] = {
        id = 213,
        ButtonID = 135,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [214] = {
        id = 214,
        ButtonID = 136,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [215] = {
        id = 215,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [216] = {
        id = 216,
        Explain = "##530338",
        ButtonID = 141,
        text = "##530403",
        position = Table_GuideID_t.position[15],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [217] = {
        id = 217,
        Explain = "##530340",
        ButtonID = 132,
        text = "##530349",
        position = Table_GuideID_t.position[11],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [218] = {
        id = 218,
        ButtonID = 133,
        text = "##530425",
        position = Table_GuideID_t.position[11],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [219] = {
        id = 219,
        ButtonID = 134,
        text = "##530382",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [220] = {
        id = 220,
        ButtonID = 135,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [221] = {
        id = 221,
        ButtonID = 136,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [222] = {
        id = 222,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [223] = {
        id = 223,
        Explain = "##530338",
        ButtonID = 141,
        text = "##530386",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [224] = {
        id = 224,
        Explain = "##530361",
        ButtonID = 132,
        text = "##530350",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [225] = {
        id = 225,
        ButtonID = 133,
        text = "##530400",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [226] = {
        id = 226,
        ButtonID = 134,
        text = "##530424",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [227] = {
        id = 227,
        ButtonID = 135,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [228] = {
        id = 228,
        ButtonID = 136,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [229] = {
        id = 229,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [230] = {
        id = 230,
        Explain = "##530362",
        ButtonID = 132,
        text = "##530423",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [231] = {
        id = 231,
        ButtonID = 133,
        text = "##530347",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [232] = {
        id = 232,
        ButtonID = 134,
        text = "##530390",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [233] = {
        id = 233,
        ButtonID = 135,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [234] = {
        id = 234,
        ButtonID = 136,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [235] = {
        id = 235,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [236] = {
        id = 236,
        Explain = "##530405",
        ButtonID = 132,
        text = "##530339",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [237] = {
        id = 237,
        ButtonID = 133,
        text = "##530334",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [238] = {
        id = 238,
        ButtonID = 134,
        text = "##530390",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [239] = {
        id = 239,
        ButtonID = 135,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [240] = {
        id = 240,
        ButtonID = 136,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [241] = {
        id = 241,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [243] = {
        id = 243,
        Explain = "##530418",
        ButtonID = 132,
        text = "##530376",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [244] = {
        id = 244,
        ButtonID = 133,
        text = "##530395",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [245] = {
        id = 245,
        ButtonID = 134,
        text = "##530427",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [246] = {
        id = 246,
        ButtonID = 135,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [247] = {
        id = 247,
        ButtonID = 136,
        text = "##530363",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [248] = {
        id = 248,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [249] = {
        id = 249,
        Explain = "##530366",
        ButtonID = 141,
        text = "##530426",
        position = Table_GuideID_t.position[15],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [250] = {
        id = 250,
        Explain = "##530421",
        ButtonID = 132,
        text = "##530413",
        position = Table_GuideID_t.position[11],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [251] = {
        id = 251,
        ButtonID = 133,
        text = "##530333",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [252] = {
        id = 252,
        ButtonID = 134,
        text = "##530364",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [253] = {
        id = 253,
        ButtonID = 135,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [254] = {
        id = 254,
        ButtonID = 136,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [255] = {
        id = 255,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [256] = {
        id = 256,
        Explain = "##530416",
        ButtonID = 132,
        text = "##530422",
        position = Table_GuideID_t.position[11],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [257] = {
        id = 257,
        ButtonID = 133,
        text = "##530422",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [258] = {
        id = 258,
        ButtonID = 134,
        text = "##530348",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [259] = {
        id = 259,
        ButtonID = 135,
        text = "##530389",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [260] = {
        id = 260,
        ButtonID = 136,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [261] = {
        id = 261,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [262] = {
        id = 262,
        Explain = "##530335",
        ButtonID = 132,
        text = "##832714",
        position = Table_GuideID_t.position[11],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [263] = {
        id = 263,
        ButtonID = 133,
        text = "##832711",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [264] = {
        id = 264,
        ButtonID = 134,
        text = "##530352",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [265] = {
        id = 265,
        ButtonID = 135,
        text = "##530402",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [266] = {
        id = 266,
        ButtonID = 136,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [267] = {
        id = 267,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [268] = {
        id = 268,
        Explain = "##530384",
        ButtonID = 132,
        text = "##530373",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [269] = {
        id = 269,
        ButtonID = 133,
        text = "##530368",
        position = Table_GuideID_t.position[11],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [270] = {
        id = 270,
        ButtonID = 134,
        text = "##530355",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [271] = {
        id = 271,
        ButtonID = 135,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [272] = {
        id = 272,
        ButtonID = 136,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [273] = {
        id = 273,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [274] = {
        id = 274,
        Explain = "##530357",
        ButtonID = 141,
        text = "##530351",
        position = Table_GuideID_t.position[15],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [275] = {
        id = 275,
        Explain = "##1134030",
        ButtonID = 136,
        text = "##530344",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [276] = {
        id = 276,
        ButtonID = 132,
        text = "##1134031",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [277] = {
        id = 277,
        ButtonID = 133,
        text = "##1134032",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [278] = {
        id = 278,
        ButtonID = 135,
        text = "##530399",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [279] = {
        id = 279,
        ButtonID = 134,
        text = "##1134033",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [280] = {
        id = 280,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [281] = {
        id = 281,
        Explain = "##1134034",
        ButtonID = 136,
        text = "##530344",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [282] = {
        id = 282,
        ButtonID = 132,
        text = "##1134035",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [283] = {
        id = 283,
        ButtonID = 133,
        text = "##1134036",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [284] = {
        id = 284,
        ButtonID = 135,
        text = "##530399",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [285] = {
        id = 285,
        ButtonID = 134,
        text = "##1134033",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [286] = {
        id = 286,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [300] = {
        id = 300,
        Explain = "##780925",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780956",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[5]
    },
    [301] = {
        id = 301,
        Explain = "##780930",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780910",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[10]
    },
    [302] = {
        id = 302,
        Explain = "##780954",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780942",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[4]
    },
    [303] = {
        id = 303,
        Explain = "##780953",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780924",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[11]
    },
    [304] = {
        id = 304,
        Explain = "##780962",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780917",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[5]
    },
    [305] = {
        id = 305,
        Explain = "##780908",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780947",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[3]
    },
    [306] = {
        id = 306,
        Explain = "##780908",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780961",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[6]
    },
    [307] = {
        id = 307,
        Explain = "##780911",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780939",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[4]
    },
    [308] = {
        id = 308,
        Explain = "##780909",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780926",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[12]
    },
    [309] = {
        id = 309,
        Explain = "##780922",
        Preguide = 80,
        uiID = "Charactor",
        text = "##780944",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[5]
    },
    [310] = { id = 310, Explain = "", uiID = "SkillView", press = 1, FailJump = 1 },
    [311] = {
        id = 311,
        Explain = "##784468",
        uiID = "SkillView",
        text = "##784468",
        position = Table_GuideID_t.position[16],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[13]
    },
    [312] = {
        id = 312,
        Explain = "##784465",
        Preguide = 311,
        uiID = "SkillView",
        text = "##784465",
        position = Table_GuideID_t.position[17],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[14]
    },
    [313] = {
        id = 313,
        Explain = "##1126116",
        Preguide = 312,
        uiID = "SkillView",
        text = "##1126116",
        position = Table_GuideID_t.position[18],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[15]
    },
    [314] = {
        id = 314,
        Explain = "##146867",
        uiID = "DialogView",
        ButtonID = 160,
        press = 1,
        FailJump = 1
    },
    [315] = {
        id = 315,
        Explain = "##1057316",
        Preguide = 314,
        uiID = "UIMapMapList",
        text = "##1057315",
        position = Table_GuideID_t.position[19],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[16]
    },
    [316] = {
        id = 316,
        Explain = "##1134024",
        ButtonID = 200,
        text = "##1134025",
        position = Table_GuideID_t.position[20],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [317] = {
        id = 317,
        Explain = "##1134026",
        Preguide = 80,
        uiID = "Charactor",
        text = "##1134027",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[12]
    },
    [318] = {
        id = 318,
        Explain = "##1134028",
        Preguide = 80,
        uiID = "Charactor",
        text = "##1134029",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[17]
    },
    [319] = {
        id = 319,
        Explain = "##1193870",
        Preguide = 80,
        uiID = "Charactor",
        text = "##1193871",
        position = Table_GuideID_t.position[13],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[17]
    },
    [320] = { id = 320, Explain = "##1207977", ButtonID = 205, press = 1 },
    [321] = { id = 321, Explain = "##1207978", uiID = "SkillView", ButtonID = 100, press = 1 },
    [322] = {
        id = 322,
        Explain = "##1207979",
        uiID = "SkillView",
        ButtonID = 206,
        text = "##1207980",
        position = Table_GuideID_t.position[4],
        press = 1
    },
    [323] = { id = 323, Explain = "##1207981", ButtonID = 202, press = 1 },
    [324] = {
        id = 324,
        Explain = "##1207982",
        uiID = "DetectiveMainPanel",
        ButtonID = 203,
        position = Table_GuideID_t.position[21],
        rotation = Table_GuideID_t.rotation[4],
        press = 1
    },
    [325] = {
        id = 325,
        Explain = "##1207983",
        uiID = "DetectiveMainPanel",
        ButtonID = 204,
        press = 1
    },
    [326] = {
        id = 326,
        Explain = "##1207979",
        uiID = "SkillView",
        ButtonID = 207,
        text = "##2846381",
        position = Table_GuideID_t.position[4],
        press = 1
    },
    [327] = { id = 327, Explain = "##2846382", ButtonID = 208, press = 1 },
    [328] = {
        id = 328,
        Explain = "##2846383",
        uiID = "SkillView",
        ButtonID = 31,
        press = 1,
        FailJump = 1
    },
    [399] = {
        id = 399,
        Explain = "##1187095",
        ButtonID = 107,
        text = "##1187095",
        position = Table_GuideID_t.position[10],
        rotation = Table_GuideID_t.rotation[1],
        offset = Table_GuideID_t.offset[3],
        press = 1
    },
    [400] = {
        id = 400,
        Explain = "##1123850",
        uiID = "ColorFillingView",
        ButtonID = 300,
        text = "##1134038",
        position = Table_GuideID_t.position[29],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [401] = {
        id = 401,
        Explain = "##1123850",
        Preguide = 400,
        uiID = "ColorFillingView",
        text = "##1134039",
        position = Table_GuideID_t.position[30],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        hollows = Table_GuideID_t.hollows[24]
    },
    [402] = {
        id = 402,
        Explain = "##1123850",
        Preguide = 401,
        uiID = "ColorFillingView",
        ButtonID = 302,
        text = "##1134040",
        position = Table_GuideID_t.position[31],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [403] = {
        id = 403,
        Explain = "##1123850",
        Preguide = 402,
        uiID = "ColorFillingView",
        ButtonID = 312,
        text = "##1123857",
        position = Table_GuideID_t.position[31],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [404] = {
        id = 404,
        Explain = "##1123850",
        Preguide = 403,
        uiID = "ColorFillingView",
        ButtonID = 303,
        text = "##1123859",
        position = Table_GuideID_t.position[32],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [405] = {
        id = 405,
        Explain = "##1123850",
        Preguide = 404,
        uiID = "ColorFillingView",
        ButtonID = 304,
        text = "##1123861",
        position = Table_GuideID_t.position[33],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [406] = {
        id = 406,
        Explain = "##1123850",
        Preguide = 405,
        uiID = "ColorFillingView",
        ButtonID = 305,
        text = "##1123863",
        position = Table_GuideID_t.position[34],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [407] = {
        id = 407,
        Explain = "##1123850",
        Preguide = 406,
        uiID = "ColorFillingView",
        ButtonID = 311,
        text = "##1123865",
        position = Table_GuideID_t.position[35],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [408] = {
        id = 408,
        Explain = "##1123850",
        uiID = "ColorFillingView",
        text = "##1134041",
        position = Table_GuideID_t.position[29],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[25]
    },
    [409] = {
        id = 409,
        Explain = "##1123850",
        uiID = "ColorFillingView",
        text = "##1134042",
        position = Table_GuideID_t.position[29],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[26]
    },
    [410] = {
        id = 410,
        Explain = "##1173096",
        ButtonID = 131,
        text = "##1173097",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [411] = {
        id = 411,
        Explain = "##1173096",
        ButtonID = 136,
        text = "##1173099",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [412] = {
        id = 412,
        Explain = "##1173096",
        ButtonID = 136,
        text = "##1173099",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [413] = {
        id = 413,
        Explain = "##1173096",
        ButtonID = 136,
        text = "##1173099",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [414] = {
        id = 414,
        Explain = "##1173096",
        ButtonID = 136,
        text = "##1173099",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [415] = {
        id = 415,
        Explain = "##1173096",
        ButtonID = 136,
        text = "##1173099",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [416] = {
        id = 416,
        Explain = "##1187097",
        ButtonID = 132,
        text = "##1187098",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [417] = {
        id = 417,
        ButtonID = 133,
        text = "##1207984",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [418] = {
        id = 418,
        ButtonID = 134,
        text = "##1187100",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [419] = {
        id = 419,
        ButtonID = 135,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [420] = {
        id = 420,
        ButtonID = 136,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [421] = {
        id = 421,
        ButtonID = 131,
        text = "##530371",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [422] = {
        id = 422,
        Explain = "##1249620",
        uiID = "SkillView",
        ButtonID = 422,
        text = "##1249621",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 231,
        isLoop = 0,
        moveTime = 1.5
    },
    [423] = {
        id = 423,
        Explain = "##1249622",
        uiID = "SkillView",
        ButtonID = 423,
        text = "##1249623",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 231,
        isLoop = 0,
        moveTime = 1.5
    },
    [424] = {
        id = 424,
        Explain = "##1249624",
        uiID = "SkillView",
        ButtonID = 424,
        text = "##1249625",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 231,
        isLoop = 0,
        moveTime = 1.5
    },
    [425] = {
        id = 425,
        Explain = "##1249626",
        uiID = "SkillView",
        ButtonID = 425,
        text = "##1249627",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 231,
        isLoop = 0,
        moveTime = 1.5
    },
    [426] = {
        id = 426,
        Explain = "##1249628",
        uiID = "SkillView",
        ButtonID = 426,
        text = "##1249629",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 231,
        isLoop = 0,
        moveTime = 1.5
    },
    [427] = {
        id = 427,
        Explain = "##1249630",
        uiID = "SkillView",
        ButtonID = 427,
        text = "##1249631",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 231,
        isLoop = 0,
        moveTime = 1.5
    },
    [428] = {
        id = 428,
        Explain = "##1249632",
        uiID = "SkillView",
        ButtonID = 428,
        text = "##1249621",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 231,
        isLoop = 0,
        moveTime = 1.5
    },
    [429] = {
        id = 429,
        Explain = "##1249634",
        uiID = "SkillView",
        ButtonID = 429,
        text = "##1249635",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 231,
        isLoop = 0,
        moveTime = 1.5
    },
    [430] = {
        id = 430,
        Explain = "##1249636",
        uiID = "SkillView",
        ButtonID = 430,
        text = "##1249637",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 231,
        isLoop = 0,
        moveTime = 1.5
    },
    [431] = {
        id = 431,
        Explain = "##1249638",
        uiID = "SkillView",
        ButtonID = 431,
        text = "##1249639",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 231,
        isLoop = 0,
        moveTime = 1.5
    },
    [432] = {
        id = 432,
        Explain = "##1249640",
        uiID = "SkillView",
        ButtonID = 432,
        text = "##1249641",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 231,
        isLoop = 0,
        moveTime = 1.5
    },
    [433] = {
        id = 433,
        Explain = "##1249642",
        uiID = "SkillView",
        ButtonID = 433,
        text = "##1249643",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 231,
        isLoop = 0,
        moveTime = 1.5
    },
    [434] = {
        id = 434,
        Explain = "##1249620",
        uiID = "SkillView",
        ButtonID = 422,
        text = "##1249645",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 332,
        isLoop = 0,
        moveTime = 1.5
    },
    [435] = {
        id = 435,
        Explain = "##1249622",
        uiID = "SkillView",
        ButtonID = 423,
        text = "##1249647",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 332,
        isLoop = 0,
        moveTime = 1.5
    },
    [436] = {
        id = 436,
        Explain = "##1249624",
        uiID = "SkillView",
        ButtonID = 424,
        text = "##1249649",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 332,
        isLoop = 0,
        moveTime = 1.5
    },
    [437] = {
        id = 437,
        Explain = "##1249626",
        uiID = "SkillView",
        ButtonID = 425,
        text = "##1249651",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 332,
        isLoop = 0,
        moveTime = 1.5
    },
    [438] = {
        id = 438,
        Explain = "##1249628",
        uiID = "SkillView",
        ButtonID = 426,
        text = "##1249653",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 332,
        isLoop = 0,
        moveTime = 1.5
    },
    [439] = {
        id = 439,
        Explain = "##1249630",
        uiID = "SkillView",
        ButtonID = 427,
        text = "##1249655",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 332,
        isLoop = 0,
        moveTime = 1.5
    },
    [440] = {
        id = 440,
        Explain = "##1249632",
        uiID = "SkillView",
        ButtonID = 428,
        text = "##1249645",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 332,
        isLoop = 0,
        moveTime = 1.5
    },
    [441] = {
        id = 441,
        Explain = "##1249634",
        uiID = "SkillView",
        ButtonID = 429,
        text = "##1249659",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 332,
        isLoop = 0,
        moveTime = 1.5
    },
    [442] = {
        id = 442,
        Explain = "##1249636",
        uiID = "SkillView",
        ButtonID = 430,
        text = "##1249661",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 332,
        isLoop = 0,
        moveTime = 1.5
    },
    [443] = {
        id = 443,
        Explain = "##1249638",
        uiID = "SkillView",
        ButtonID = 431,
        text = "##1249663",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 332,
        isLoop = 0,
        moveTime = 1.5
    },
    [444] = {
        id = 444,
        Explain = "##1249640",
        uiID = "SkillView",
        ButtonID = 432,
        text = "##1249665",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 332,
        isLoop = 0,
        moveTime = 1.5
    },
    [445] = {
        id = 445,
        Explain = "##1249642",
        uiID = "SkillView",
        ButtonID = 433,
        text = "##1249667",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 332,
        isLoop = 0,
        moveTime = 1.5
    },
    [446] = {
        id = 446,
        Explain = "##1249668",
        uiID = "SkillView",
        ButtonID = 446,
        text = "##1249669",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 235,
        isLoop = 0,
        moveTime = 1.5
    },
    [447] = {
        id = 447,
        Explain = "##1249670",
        uiID = "SkillView",
        ButtonID = 447,
        text = "##1249671",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 235,
        isLoop = 0,
        moveTime = 1.5
    },
    [448] = {
        id = 448,
        Explain = "##1249672",
        uiID = "SkillView",
        ButtonID = 448,
        text = "##1249673",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 235,
        isLoop = 0,
        moveTime = 1.5
    },
    [450] = {
        id = 450,
        Explain = "##1242804",
        ButtonID = 450,
        position = Table_GuideID_t.position[36],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [451] = {
        id = 451,
        Explain = "##1242805",
        Preguide = 450,
        ButtonID = 451,
        position = Table_GuideID_t.position[37],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [452] = { id = 452, Explain = "##780948", ButtonID = 132, press = 1 },
    [453] = {
        id = 453,
        Explain = "##780906",
        ButtonID = 150,
        text = "##1242806",
        position = Table_GuideID_t.position[14],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [454] = {
        id = 454,
        Explain = "##780934",
        ButtonID = 133,
        text = "##784467",
        position = Table_GuideID_t.position[11],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [455] = {
        id = 455,
        Explain = "##780945",
        ButtonID = 134,
        text = "##781428",
        position = Table_GuideID_t.position[11],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [456] = { id = 456, Explain = "##1242807", ButtonID = 102, press = 1 },
    [457] = {
        id = 457,
        Explain = "##1242808",
        Preguide = 40,
        ButtonID = 457,
        press = 1,
        FailJump = 1
    },
    [458] = {
        id = 458,
        Explain = "##3501012",
        Preguide = 457,
        uiID = "SetView",
        text = "##3501013",
        position = Table_GuideID_t.position[38],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[27],
        IsJump = 1
    },
    [459] = {
        id = 459,
        Explain = "##1242811",
        Preguide = 41,
        uiID = "AdventurePanel",
        ButtonID = 459,
        press = 1,
        FailJump = 1,
        IsJump = 1
    },
    [460] = {
        id = 460,
        Explain = "##1242812",
        Preguide = 459,
        uiID = "AdventurePanel",
        ButtonID = 460,
        EffectPos = Table_GuideID_t.EffectPos[4],
        press = 1,
        FailJump = 0
    },
    [461] = {
        id = 461,
        Explain = "##1242813",
        optionId = 4,
        uiID = "Charactor",
        ButtonID = 461,
        press = 1,
        FailJump = 1
    },
    [462] = {
        id = 462,
        Explain = "##1242814",
        Preguide = 3,
        uiID = "Charactor",
        ButtonID = 462,
        press = 1,
        FailJump = 1
    },
    [463] = {
        id = 463,
        Explain = "##1242815",
        Preguide = 473,
        ButtonID = 463,
        press = 1,
        FailJump = 1
    },
    [464] = {
        id = 464,
        Explain = "##1242816",
        Preguide = 453,
        ButtonID = 464,
        press = 1,
        FailJump = 1
    },
    [465] = {
        id = 465,
        Explain = "##1242817",
        Preguide = 463,
        ButtonID = 465,
        press = 1,
        FailJump = 1
    },
    [466] = {
        id = 466,
        Explain = "##1242818",
        Preguide = 465,
        ButtonID = 466,
        press = 1,
        FailJump = 1
    },
    [467] = {
        id = 467,
        Explain = "##1242819",
        Preguide = 466,
        ButtonID = 467,
        press = 1,
        FailJump = 1
    },
    [468] = {
        id = 468,
        Explain = "##1242820",
        Preguide = 40,
        ButtonID = 468,
        press = 1,
        FailJump = 1
    },
    [469] = { id = 469, Explain = "##1242821", Preguide = 468, press = 1, FailJump = 1 },
    [470] = {
        id = 470,
        Explain = "##117407",
        Preguide = 469,
        uiID = "Charactor",
        ButtonID = 8,
        press = 1,
        FailJump = 1,
        IsJump = 1
    },
    [471] = {
        id = 471,
        Explain = "##1104891",
        Preguide = 462,
        uiID = "Charactor",
        ButtonID = 471,
        text = "##1242822",
        position = Table_GuideID_t.position[39],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        FailJump = 1,
        hollows = Table_GuideID_t.hollows[28]
    },
    [472] = { id = 472, Explain = "##1242823", Preguide = 2, ButtonID = 462, press = 1, IsJump = 1 },
    [473] = {
        id = 473,
        Explain = "##780906",
        ButtonID = 150,
        position = Table_GuideID_t.position[14],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [474] = {
        id = 474,
        Explain = "##1242824",
        ButtonID = 141,
        text = "##1242825",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [475] = { id = 475, Explain = "##1242826", uiID = "Charactor", ButtonID = 475, press = 1 },
    [476] = { id = 476, Explain = "##1242827", ButtonID = 476, press = 1 },
    [477] = {
        id = 477,
        Explain = "##1242828",
        Preguide = 476,
        uiID = "PackageView",
        ButtonID = 477,
        press = 1
    },
    [478] = {
        id = 478,
        Explain = "##1242829",
        uiID = "SkillView",
        ButtonID = 478,
        text = "##1242830",
        position = Table_GuideID_t.position[40],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        IsJump = 1,
        ButtonID2 = 232,
        isLoop = 0,
        moveTime = 1
    },
    [479] = {
        id = 479,
        Explain = "##117389",
        Preguide = 478,
        uiID = "SkillView",
        ButtonID = 31,
        press = 1
    },
    [480] = {
        id = 480,
        Explain = "##1242831",
        uiID = "NewbieTechTreeContainerView",
        ButtonID = 480,
        text = "##1242832",
        position = Table_GuideID_t.position[41],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        IsJump = 1
    },
    [481] = {
        id = 481,
        Explain = "##1242833",
        uiID = "NewbieTechTreeContainerView",
        ButtonID = 481,
        press = 1
    },
    [482] = {
        id = 482,
        Explain = "##1242834",
        uiID = "NewbieTechTreeContainerView",
        ButtonID = 482,
        press = 1
    },
    [483] = {
        id = 483,
        Explain = "##1242835",
        Preguide = 480,
        uiID = "NewbieTechTreeContainerView",
        ButtonID = 483,
        press = 1
    },
    [484] = {
        id = 484,
        Explain = "##1249668",
        uiID = "SkillView",
        ButtonID = 446,
        text = "##1249675",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 335,
        isLoop = 0,
        moveTime = 1
    },
    [485] = {
        id = 485,
        Explain = "##1249670",
        uiID = "SkillView",
        ButtonID = 447,
        text = "##1249677",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 335,
        isLoop = 0,
        moveTime = 1
    },
    [486] = {
        id = 486,
        Explain = "##1249672",
        uiID = "SkillView",
        ButtonID = 448,
        text = "##1249679",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ButtonID2 = 335,
        isLoop = 0,
        moveTime = 1
    },
    [487] = { id = 487, Explain = "##1249680", uiID = "" },
    [488] = {
        id = 488,
        Explain = "##1249681",
        uiID = "NewbieTechTreeContainerView",
        ButtonID = 488,
        EffectPos = Table_GuideID_t.EffectPos[5],
        text = "##1253353",
        position = Table_GuideID_t.position[41],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        EffectAnchor = 5
    },
    [489] = {
        id = 489,
        Explain = "##1249683",
        Preguide = 1014,
        uiID = "PveView",
        ButtonID = 489,
        text = "##1249684",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ServerEvent = "ServiceEvent_FuBenCmdSyncPvePassInfoFubenCmd"
    },
    [490] = {
        id = 490,
        Explain = "##112957",
        Preguide = 65,
        uiID = "PackageView",
        ButtonID = 490,
        press = 1
    },
    [491] = {
        id = 491,
        Explain = "##112579",
        Preguide = 65,
        uiID = "PackageView",
        ButtonID = 491,
        press = 1
    },
    [492] = {
        id = 492,
        Explain = "##1253354",
        uiID = "PicMakeCell",
        ButtonID = 202,
        press = 1,
        FailJump = 1
    },
    [493] = {
        id = 493,
        Explain = "##1253355",
        Preguide = 1014,
        uiID = "PveView",
        ButtonID = 493,
        text = "##1249684",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        ServerEvent = "ServiceEvent_FuBenCmdSyncPvePassInfoFubenCmd"
    },
    [494] = { id = 494, Explain = "##1253356", ButtonID = 494, press = 1 },
    [500] = {
        id = 500,
        Explain = "##1187101",
        ButtonID = 131,
        text = "##1187102",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [501] = {
        id = 501,
        Explain = "##1187103",
        ButtonID = 131,
        text = "##1187104",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [502] = {
        id = 502,
        Explain = "##1275519",
        ButtonID = 102,
        text = "##1187104",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [503] = {
        id = 503,
        Explain = "##1275520",
        ButtonID = 503,
        text = "##1187104",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [504] = {
        id = 504,
        Explain = "##1234793",
        ButtonID = 504,
        text = "##1234794",
        position = Table_GuideID_t.position[20],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [505] = {
        id = 505,
        Explain = "##1234795",
        Preguide = 513,
        uiID = "TechTreeContainerView",
        ButtonID = 505,
        press = 1
    },
    [506] = {
        id = 506,
        Explain = "##1234796",
        Preguide = 505,
        uiID = "TechTreeContainerView",
        ButtonID = 506,
        press = 1
    },
    [507] = {
        id = 507,
        Explain = "##1234797",
        Preguide = 506,
        uiID = "TechTreeContainerView",
        ButtonID = 507,
        press = 1
    },
    [508] = {
        id = 508,
        Explain = "##1234798",
        Preguide = 507,
        uiID = "TechTreeContainerView",
        ButtonID = 508,
        press = 1
    },
    [509] = {
        id = 509,
        Explain = "##1234799",
        Preguide = 510,
        uiID = "LotteryDollView",
        ButtonID = 509,
        press = 1
    },
    [510] = { id = 510, Explain = "##1234800", uiID = "DialogView", ButtonID = 510, press = 1 },
    [511] = {
        id = 511,
        Explain = "##1234801",
        ButtonID = 141,
        text = "##1234802",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [512] = {
        id = 512,
        Explain = "##1234803",
        text = "##1234804",
        position = Table_GuideID_t.position[1],
        rotation = Table_GuideID_t.rotation[1],
        press = 0,
        hollows = Table_GuideID_t.hollows[1]
    },
    [513] = { id = 513, Explain = "##1234805", uiID = "DialogView", ButtonID = 513, press = 1 },
    [514] = {
        id = 514,
        Explain = "##1234806",
        ButtonID = 514,
        EffectPos = Table_GuideID_t.EffectPos[3],
        position = Table_GuideID_t.position[24],
        rotation = Table_GuideID_t.rotation[1],
        press = 0
    },
    [515] = {
        id = 515,
        Explain = "##1234807",
        ButtonID = 515,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [516] = {
        id = 516,
        Explain = "##1234808",
        Preguide = 515,
        uiID = "ChooseServantView",
        text = "##1249685",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 0,
        IsJump = 1
    },
    [517] = {
        id = 517,
        Explain = "##1234810",
        uiID = "SkillView",
        text = "##1234811",
        position = Table_GuideID_t.position[25],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        hollows = Table_GuideID_t.hollows[21]
    },
    [518] = {
        id = 518,
        Explain = "##1234810",
        Preguide = 313,
        uiID = "SkillView",
        text = "##1234811",
        position = Table_GuideID_t.position[25],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        hollows = Table_GuideID_t.hollows[21]
    },
    [519] = {
        id = 519,
        Explain = "##1234808",
        Preguide = 516,
        uiID = "ChooseServantView",
        ButtonID = 519,
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [520] = {
        id = 520,
        Explain = "##1249686",
        uiID = "ServantNewMainView",
        ButtonID = 520,
        EffectPos = Table_GuideID_t.EffectPos[1],
        text = "##1249687",
        press = 1,
        IsJump = 1
    },
    [521] = {
        id = 521,
        Explain = "##1261908",
        uiID = "SkillView",
        ButtonID = 521,
        text = "##1261909",
        position = Table_GuideID_t.position[4],
        press = 1
    },
    [522] = { id = 522, Explain = "##1261910", ButtonID = 522, press = 1 },
    [523] = {
        id = 523,
        Explain = "##1261911",
        Preguide = 522,
        uiID = "WildMvpView",
        ButtonID = 523,
        text = "##1261911",
        position = Table_GuideID_t.position[28],
        rotation = Table_GuideID_t.rotation[1],
        press = 0,
        hollows = Table_GuideID_t.hollows[23],
        IsJump = 1
    },
    [524] = { id = 524, Explain = "##1283321", ButtonID = 524, press = 1 },
    [525] = {
        id = 525,
        Explain = "##1283322",
        uiID = "PrestigeShopView",
        ButtonID = 525,
        press = 1
    },
    [526] = {
        id = 526,
        Explain = "##1283323",
        uiID = "PrestigeShopView",
        ButtonID = 526,
        press = 1
    },
    [527] = {
        id = 527,
        Explain = "##3350923",
        ButtonID = 527,
        text = "##3350924",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [528] = { id = 528, Explain = "##1291319", ButtonID = 528, press = 1 },
    [529] = {
        id = 529,
        Explain = "##1291320",
        uiID = "MountDressingView",
        text = "##1291321",
        position = Table_GuideID_t.position[6],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        hollows = Table_GuideID_t.hollows[2],
        IsJump = 1
    },
    [530] = {
        id = 530,
        Explain = "##1291322",
        uiID = "MountDressingView",
        ButtonID = 530,
        press = 1
    },
    [531] = { id = 531, Explain = "##1299015", ButtonID = 531, press = 1 },
    [532] = {
        id = 532,
        Explain = "##1299016",
        uiID = "EquipQuenchView",
        ButtonID = 532,
        press = 1,
        IsJump = 1
    },
    [533] = { id = 533, Explain = "##1299017", uiID = "EquipQuenchView", ButtonID = 533, press = 1 },
    [534] = { id = 534, Explain = "##1299018", uiID = "EquipQuenchView", ButtonID = 534, press = 1 },
    [535] = {
        id = 535,
        Explain = "##1291323",
        uiID = "MountDressingView",
        ButtonID = 535,
        press = 1
    },
    [536] = {
        id = 536,
        Explain = "##1302402",
        Preguide = 65,
        uiID = "PackageView",
        ButtonID = 536,
        press = 1,
        IsJump = 1
    },
    [537] = {
        id = 537,
        Explain = "##1302403",
        uiID = "PackageView",
        ButtonID = 537,
        EffectPos = Table_GuideID_t.EffectPos[2],
        text = "##1302404",
        position = Table_GuideID_t.position[8],
        rotation = Table_GuideID_t.rotation[3],
        press = 1
    },
    [538] = { id = 538, Explain = "##1302405", uiID = "PackageView", ButtonID = 202, press = 1 },
    [539] = {
        id = 539,
        Explain = "##1302406",
        Preguide = 65,
        uiID = "PackageView",
        ButtonID = 539,
        text = "##1302407",
        position = Table_GuideID_t.position[7],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        IsJump = 1
    },
    [540] = {
        id = 540,
        Explain = "##1302408",
        uiID = "PackageView",
        ButtonID = 540,
        EffectPos = Table_GuideID_t.EffectPos[2],
        text = "##1302409",
        position = Table_GuideID_t.position[8],
        rotation = Table_GuideID_t.rotation[3],
        press = 1
    },
    [541] = { id = 541, Explain = "##1302410", uiID = "PackageView", ButtonID = 202, press = 1 },
    [542] = {
        id = 542,
        Explain = "##2809079",
        Preguide = 42,
        uiID = "AdventurePanel",
        ButtonID = 542,
        text = "##2809080",
        position = Table_GuideID_t.position[27],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        hollows = Table_GuideID_t.hollows[22]
    },
    [543] = {
        id = 543,
        Explain = "##2809081",
        Preguide = 48,
        uiID = "AdventurePanel",
        ButtonID = 543,
        text = "##2809082",
        position = Table_GuideID_t.position[27],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        hollows = Table_GuideID_t.hollows[22]
    },
    [544] = {
        id = 544,
        Explain = "##2809083",
        uiID = "AdventurePanel",
        ButtonID = 544,
        press = 1,
        FailJump = 1
    },
    [545] = { id = 545, Explain = "##3445984", ButtonID = 545, press = 1 },
    [546] = {
        id = 546,
        Explain = "##3445985",
        uiID = "EquipUpgradeView",
        ButtonID = 546,
        press = 1,
        IsJump = 1
    },
    [547] = {
        id = 547,
        Explain = "##3445986",
        uiID = "EquipUpgradeView",
        ButtonID = 547,
        press = 1
    },
    [548] = {
        id = 548,
        Explain = "##3445987",
        uiID = "EquipUpgradeView",
        ButtonID = 548,
        press = 1
    },
    [549] = {
        id = 549,
        Explain = "##3445988",
        uiID = "EquipUpgradeView",
        ButtonID = 549,
        press = 1
    },
    [551] = { id = 551, Explain = "##42635948", ButtonID = 551, press = 1 },
    [552] = { id = 552, Explain = "##44716268", ButtonID = 552, press = 1 },
    [553] = {
        id = 553,
        Explain = "##45910239",
        uiID = "SnowCrownContainerView",
        ButtonID = 553,
        press = 1
    },
    [554] = {
        id = 554,
        Explain = "##45910168",
        uiID = "SnowCrownContainerView",
        ButtonID = 554,
        press = 1
    },
    [555] = {
        id = 555,
        Explain = "##45909919",
        uiID = "SnowCrownContainerView",
        ButtonID = 555,
        press = 1
    },
    [556] = {
        id = 556,
        Explain = "##45909904",
        uiID = "SnowCrownContainerView",
        ButtonID = 556,
        press = 1
    },
    [557] = {
        id = 557,
        Explain = "##45909920",
        uiID = "SnowCrownContainerView",
        ButtonID = 557,
        press = 1
    },
    [558] = {
        id = 558,
        Explain = "##45910240",
        uiID = "SnowCrownContainerView",
        ButtonID = 558,
        press = 1
    },
    [559] = {
        id = 559,
        Explain = "##45910241",
        uiID = "SnowCrownContainerView",
        ButtonID = 559,
        press = 1
    },
    [560] = {
        id = 560,
        Explain = "##3497884",
        uiID = "SnowCrownContainerView",
        ButtonID = 560,
        press = 1
    },
    [561] = {
        id = 561,
        Explain = "##45910242",
        uiID = "SnowCrownContainerView",
        ButtonID = 561,
        press = 1
    },
    [562] = {
        id = 562,
        Explain = "##45909907",
        uiID = "SnowCrownContainerView",
        ButtonID = 562,
        press = 1
    },
    [563] = { id = 563, Explain = "##45909900", uiID = "PackageView", ButtonID = 563, press = 1 },
    [564] = { id = 564, Explain = "##45909901", uiID = "PackageView", ButtonID = 564, press = 1 },
    [565] = {
        id = 565,
        Explain = "##45909911",
        uiID = "SnowCrownContainerView",
        ButtonID = 565,
        press = 1
    },
    [566] = {
        id = 566,
        Explain = "##45910169",
        uiID = "SnowCrownContainerView",
        ButtonID = 566,
        press = 1
    },
    [567] = { id = 567, Explain = "##45909905", uiID = "SnowModePopup", ButtonID = 567, press = 1 },
    [568] = { id = 568, Explain = "##45910170", uiID = "SnowModePopup", ButtonID = 568, press = 1 },
    [569] = { id = 569, Explain = "##45910171", ButtonID = 569, press = 1 },
    [570] = { id = 570, Explain = "##45908278", ButtonID = 570, press = 1 },
    [571] = { id = 571, Explain = "##45938968", ButtonID = 571, press = 1 },
    [572] = { id = 572, Explain = "##45938969", ButtonID = 572, press = 1 },
    [574] = {
        id = 574,
        Explain = "##45938971",
        uiID = "SnakeCoasterEntranceView",
        ButtonID = 574,
        press = 1
    },
    [1001] = { id = 1001, Explain = "##1242836", ButtonID = 103, press = 1, SpecialID = 5501 },
    [1002] = {
        id = 1002,
        Explain = "##1242837",
        uiID = "DialogView",
        ButtonID = 1002,
        press = 1,
        SpecialID = 7,
        IsJump = 1
    },
    [1003] = {
        id = 1003,
        Explain = "##1242838",
        Preguide = 1002,
        uiID = "EquipStrengthView",
        ButtonID = 1003,
        press = 1
    },
    [1004] = {
        id = 1004,
        Explain = "##1242840",
        Preguide = 1003,
        uiID = "EquipStrengthView",
        ButtonID = 1004,
        press = 1
    },
    [1005] = {
        id = 1005,
        Explain = "##1242841",
        Preguide = 1039,
        uiID = "Bag",
        ButtonID = 1005,
        text = "##1242839",
        position = Table_GuideID_t.position[26],
        rotation = Table_GuideID_t.rotation[3],
        press = 1
    },
    [1006] = { id = 1006, Explain = "##1242843", ButtonID = 102, press = 1 },
    [1007] = { id = 1007, Explain = "##1242844", Preguide = 1006, ButtonID = 1007, press = 1 },
    [1008] = { id = 1008, Explain = "##1242845", Preguide = 1006, ButtonID = 205, press = 1 },
    [1009] = {
        id = 1009,
        Explain = "##1242846",
        Preguide = 1008,
        uiID = "SkillView",
        ButtonID = 1009,
        press = 1,
        IsJump = 1
    },
    [1010] = {
        id = 1010,
        Explain = "##1242847",
        Preguide = 1009,
        uiID = "SkillView",
        text = "##2809084",
        position = Table_GuideID_t.position[21],
        rotation = Table_GuideID_t.rotation[1],
        press = 0,
        hollows = Table_GuideID_t.hollows[29]
    },
    [1011] = {
        id = 1011,
        Explain = "##1242849",
        Preguide = 1001,
        uiID = "PackageView",
        ButtonID = 1011,
        press = 1,
        IsJump = 1
    },
    [1012] = {
        id = 1012,
        Explain = "##1242850",
        Preguide = 1011,
        uiID = "PackageView",
        ButtonID = 202,
        press = 1
    },
    [1013] = {
        id = 1013,
        Explain = "##1242851",
        Preguide = 1012,
        uiID = "AstrolabeView",
        text = "##1242852",
        position = Table_GuideID_t.position[21],
        rotation = Table_GuideID_t.rotation[1],
        press = 0,
        hollows = Table_GuideID_t.hollows[20],
        IsJump = 1
    },
    [1014] = { id = 1014, Explain = "##1242853", Preguide = 1006, ButtonID = 1014, press = 1 },
    [1015] = {
        id = 1015,
        Explain = "##1242854",
        Preguide = 1014,
        uiID = "PveView",
        ButtonID = 1015,
        press = 1,
        SpecialID = 5,
        IsJump = 1
    },
    [1016] = {
        id = 1016,
        Explain = "##1242855",
        Preguide = 1015,
        uiID = "PveView",
        text = "##1242856",
        position = Table_GuideID_t.position[23],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        hollows = Table_GuideID_t.hollows[18]
    },
    [1017] = {
        id = 1017,
        Explain = "##1242857",
        Preguide = 1014,
        uiID = "PveView",
        ButtonID = 1017,
        press = 1,
        SpecialID = 3,
        IsJump = 1
    },
    [1018] = {
        id = 1018,
        Explain = "##1242858",
        Preguide = 1014,
        uiID = "PveView",
        ButtonID = 1018,
        press = 1,
        SpecialID = 4,
        IsJump = 1
    },
    [1019] = {
        id = 1019,
        Explain = "##1242859",
        Preguide = 1018,
        uiID = "PveView",
        text = "##1242860",
        position = Table_GuideID_t.position[23],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        hollows = Table_GuideID_t.hollows[18]
    },
    [1020] = {
        id = 1020,
        Explain = "##1242857",
        Preguide = 1014,
        uiID = "PveView",
        ButtonID = 1020,
        press = 1,
        SpecialID = 7,
        IsJump = 1
    },
    [1021] = {
        id = 1021,
        Explain = "##1242862",
        Preguide = 1014,
        uiID = "PveView",
        ButtonID = 1021,
        press = 1,
        SpecialID = 6,
        IsJump = 1
    },
    [1022] = {
        id = 1022,
        Explain = "##1242863",
        Preguide = 1014,
        uiID = "PveView",
        ButtonID = 1022,
        press = 1,
        SpecialID = 14,
        IsJump = 1
    },
    [1023] = {
        id = 1023,
        Explain = "##1242864",
        Preguide = 1022,
        uiID = "PveView",
        text = "##1242860",
        position = Table_GuideID_t.position[23],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        hollows = Table_GuideID_t.hollows[18]
    },
    [1024] = {
        id = 1024,
        Explain = "##1242866",
        Preguide = 1014,
        uiID = "PveView",
        ButtonID = 1024,
        press = 1,
        SpecialID = 15,
        IsJump = 1
    },
    [1025] = {
        id = 1025,
        Explain = "##1242867",
        Preguide = 1024,
        uiID = "PveView",
        text = "##1242860",
        position = Table_GuideID_t.position[23],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        hollows = Table_GuideID_t.hollows[18]
    },
    [1026] = {
        id = 1026,
        Explain = "##1242869",
        Preguide = 1014,
        uiID = "PveView",
        ButtonID = 1026,
        press = 1,
        SpecialID = 8,
        IsJump = 1
    },
    [1027] = {
        id = 1027,
        Explain = "##1242870",
        Preguide = 1026,
        uiID = "PveView",
        text = "##1242860",
        position = Table_GuideID_t.position[23],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        hollows = Table_GuideID_t.hollows[18]
    },
    [1028] = {
        id = 1028,
        Explain = "##1242872",
        Preguide = 1022,
        uiID = "PveView",
        ButtonID = 1028,
        press = 1
    },
    [1029] = {
        id = 1029,
        Explain = "##1242873",
        Preguide = 1014,
        uiID = "PveView",
        ButtonID = 1029,
        press = 1,
        SpecialID = 16,
        IsJump = 1
    },
    [1030] = {
        id = 1030,
        Explain = "##1242874",
        Preguide = 1029,
        uiID = "PveView",
        ButtonID = 1028,
        press = 1
    },
    [1031] = {
        id = 1031,
        Explain = "##1242875",
        Preguide = 1038,
        uiID = "PackageView",
        ButtonID = 1031,
        press = 1,
        SpecialID = 5670
    },
    [1032] = {
        id = 1032,
        Explain = "##1242876",
        Preguide = 1031,
        uiID = "PackageView",
        ButtonID = 202,
        press = 1
    },
    [1033] = {
        id = 1033,
        Explain = "##1242877",
        Preguide = 1032,
        uiID = "GemContainerView",
        text = "##1242878",
        position = Table_GuideID_t.position[21],
        rotation = Table_GuideID_t.rotation[1],
        press = 0,
        hollows = Table_GuideID_t.hollows[19]
    },
    [1034] = {
        id = 1034,
        Explain = "##1242872",
        Preguide = 1024,
        uiID = "PveView",
        ButtonID = 1028,
        press = 1
    },
    [1035] = {
        id = 1035,
        Explain = "##1242880",
        Preguide = 1014,
        uiID = "PveView",
        ButtonID = 1035,
        press = 1,
        SpecialID = 1,
        IsJump = 1
    },
    [1036] = {
        id = 1036,
        Explain = "##1242881",
        Preguide = 1035,
        uiID = "PveView",
        text = "##1242860",
        position = Table_GuideID_t.position[23],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        hollows = Table_GuideID_t.hollows[18]
    },
    [1037] = {
        id = 1037,
        Explain = "##1242840",
        Preguide = 1005,
        uiID = "Bag",
        ButtonID = 1004,
        press = 1
    },
    [1038] = { id = 1038, Explain = "##1242836", ButtonID = 103, press = 1, SpecialID = 5670 },
    [1039] = {
        id = 1039,
        Explain = "##1242837",
        Preguide = 1001,
        uiID = "PackageView",
        ButtonID = 35,
        press = 1,
        SpecialID = 5,
        IsJump = 1
    },
    [1040] = {
        id = 1040,
        Explain = "##3350925",
        Preguide = 1014,
        uiID = "PveView",
        ButtonID = 1040,
        press = 1,
        SpecialID = 30,
        IsJump = 1
    },
    [1041] = {
        id = 1041,
        Explain = "##3350926",
        Preguide = 1040,
        uiID = "PveView",
        text = "##1242860",
        position = Table_GuideID_t.position[22],
        rotation = Table_GuideID_t.rotation[1],
        press = 1,
        hollows = Table_GuideID_t.hollows[18]
    },
    [1100] = {
        id = 1100,
        Explain = "##1248450",
        ButtonID = 132,
        text = "##1248451",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [1101] = {
        id = 1101,
        Explain = "##1248452",
        ButtonID = 134,
        text = "##1248453",
        position = Table_GuideID_t.position[3],
        rotation = Table_GuideID_t.rotation[1],
        press = 1
    },
    [1102] = { id = 1102, Explain = "##45938972", uiID = "DialogView", ButtonID = 10, press = 1 },
    [1103] = {
        id = 1103,
        Explain = "##45938973",
        Preguide = 1102,
        uiID = "HappyShop",
        ButtonID = 1103,
        press = 1,
        ServerEvent = "GuideEvent_SessionShopQueryShopConfigCmd"
    },
    [1104] = {
        id = 1104,
        Explain = "##45938974",
        Preguide = 1103,
        uiID = "HappyShop",
        ButtonID = 1104,
        press = 1
    },
    [1105] = {
        id = 1105,
        Explain = "##45938975",
        Preguide = 1104,
        uiID = "HappyShop",
        ButtonID = 1105,
        press = 1
    },
    [1106] = {
        id = 1106,
        Explain = "##45938976",
        Preguide = 65,
        uiID = "PackageView",
        ButtonID = 1106,
        press = 1
    },
    [1107] = { id = 1107, Explain = "##45938977", uiID = "PackageView", ButtonID = 1107, press = 1 },
    [1108] = {
        id = 1108,
        Explain = "##45938978",
        Preguide = 1106,
        uiID = "PackageView",
        ButtonID = 202,
        press = 1
    }
}
local cell_mt = {
    __index = {
        EffectPos = _EmptyTable,
        Explain = "##530387",
        ServerEvent = "",
        hollows = _EmptyTable,
        id = 1,
        offset = _EmptyTable,
        position = _EmptyTable,
        rotation = _EmptyTable,
        text = "",
        uiID = "MainView"
    }
}
for _, d in pairs(Table_GuideID) do
    setmetatable(d, cell_mt)
end
