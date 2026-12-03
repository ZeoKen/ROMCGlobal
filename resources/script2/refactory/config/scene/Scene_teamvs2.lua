-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Scene/Scene_teamvs2.txt

local Scene_teamvs2 = {
    Public = {
        rps = {
            { position = { 28, -24.1499996185303, -26.2999992370605 }, type = 1, size = { 45, 45 } },
            {
                position = { -0.600000023841858, -25.1999988555908, -64.3999938964844 },
                type = 1,
                size = { 45, 60 }
            },
            { position = { 10, -25.3999996185303, 37.2999992370605 }, type = 1, size = { 45, 60 } },
            {
                position = { -44.5, -25.3999996185303, -2.20000076293945 },
                type = 1,
                size = { 45, 60 }
            }
        }
    },
    Raids = {
        [7030] = {
            bps = {
                {
                    ID = 1,
                    position = { -0.00000762939453125, -22.1599998474121, 55.4200057983398 },
                    range = 0
                },
                { ID = 2, position = { -0.189992398023605, -22, -56.7300071716309 }, range = 0 },
                { ID = 3, position = { -41.1400032043457, -25.5, 0.0499954223632813 }, range = 0 },
                { ID = 4, position = { 41.0100021362305, -25.5, 0.000003814697265625 }, range = 0 }
            },
            eps = {
                {
                    ID = 1,
                    commonEffectID = 16,
                    exitType = 0,
                    position = { -47.0500030517578, -25.5, 0.00999641418457031 },
                    nextSceneID = 0,
                    nextSceneBornPointID = 4,
                    type = 0,
                    range = 1
                },
                {
                    ID = 2,
                    commonEffectID = 16,
                    exitType = 0,
                    position = { 47.0000076293945, -25.5, 0.00000762939453125 },
                    nextSceneID = 0,
                    nextSceneBornPointID = 3,
                    type = 0,
                    range = 1
                }
            },
            nps = {
                { uniqueID = 1, ID = 0, position = { 0.239999994635582, -22, 11.3699998855591 } },
                { uniqueID = 2, ID = 0, position = { 11.5500001907349, -22, 0.239999994635582 } },
                { uniqueID = 3, ID = 0, position = { -0.150000005960464, -22, -11.5 } },
                { uniqueID = 4, ID = 0, position = { -11.4700002670288, -22, -0.349999994039536 } },
                { uniqueID = 5, ID = 9341, position = { 4.5, -25.4699993133545, 35.2700004577637 } },
                {
                    uniqueID = 6,
                    ID = 9341,
                    position = { 4.5, -25.4699993133545, -36.7900009155273 }
                },
                {
                    uniqueID = 7,
                    ID = 9308,
                    position = { -0.0500000007450581, -26.7399997711182, 26.4099998474121 }
                },
                {
                    uniqueID = 8,
                    ID = 9308,
                    position = { 0.0399999991059303, -26.8600006103516, -26.4699993133545 }
                },
                { uniqueID = 9, ID = 0, position = { 29.5100002288818, -25.5, 0 } },
                { uniqueID = 10, ID = 0, position = { -29.4099998474121, -25.5, 0 } },
                {
                    uniqueID = 11,
                    ID = 9341,
                    position = { -4.30000019073486, -25.4699993133545, 35.2599983215332 }
                },
                {
                    uniqueID = 12,
                    ID = 9341,
                    position = { -4.28999996185303, -25.4699993133545, -36.7900009155273 }
                }
            }
        }
    },
    MapInfo = { [0] = { MinPos = { x = -85, y = -85 }, Size = { x = 170, y = 170 } } }
}
return Scene_teamvs2
