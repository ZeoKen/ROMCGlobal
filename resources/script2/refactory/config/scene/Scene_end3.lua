-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Scene/Scene_end3.txt

local Scene_end3 = {
    PVE = {
        bps = {
            {
                ID = 1,
                position = { -18.980001449585, 1.12999999523163, -35.7699966430664 },
                range = 0
            }
        }
    },
    Raids = {
        [1003585] = {
            bps = {
                {
                    ID = 1,
                    position = { -18.9799995422363, 1.13999998569489, -35.7900009155273 },
                    range = 0
                }
            }
        },
        [10010] = {
            bps = {
                {
                    ID = 1,
                    position = { -18.9799995422363, 1.13999998569489, -35.7900009155273 },
                    range = 0
                }
            },
            eps = {
                {
                    ID = 1,
                    commonEffectID = 16,
                    exitType = 0,
                    position = { -4.53000020980835, 1.02999997138977, 52.1699981689453 },
                    nextSceneID = 16,
                    nextSceneBornPointID = 101,
                    type = 0,
                    range = 1
                }
            }
        }
    },
    MapInfo = {
        [1] = {
            MinPos = { x = -159.100006103516, y = -97.1999969482422 },
            Size = { x = 280, y = 280 }
        }
    }
}
return Scene_end3
