-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Scene/Scene_room_nif1.txt

local Scene_room_nif1 = {
    Public = {
        rps = {
            {
                position = { 2.36753606796265, 5.17613935470581, -11.6542682647705 },
                type = 0,
                range = 15
            }
        }
    },
    PVE = {
        bps = {
            {
                ID = 1,
                position = { 1.54299998283386, 6.17199993133545, -2.45000004768372 },
                range = 0,
                dir = 0
            },
            {
                ID = 2,
                position = { 1.79900002479553, 0.898999989032745, -23.7360000610352 },
                range = 0,
                dir = 0
            }
        },
        eps = {
            {
                ID = 1,
                commonEffectID = 16,
                exitType = 0,
                position = { 1.46899998188019, 0.824999988079071, -26.375 },
                nextSceneID = 70,
                nextSceneBornPointID = 3,
                type = 0,
                range = 1
            }
        },
        nps = {
            {
                uniqueID = 8356,
                ID = 8356,
                position = { -0.984001874923706, 0.975000023841858, -12.9239988327026 }
            },
            {
                uniqueID = 0,
                ID = 8357,
                position = { 2.99999785423279, 1.64400005340576, -12.5539989471436 }
            },
            {
                uniqueID = 0,
                ID = 8357,
                position = { -0.395001888275146, 1.64400005340576, -14.3039989471436 }
            },
            {
                uniqueID = 0,
                ID = 8357,
                position = { 2.40499782562256, 1.64400005340576, -13.1979999542236 }
            },
            {
                uniqueID = 0,
                ID = 8357,
                position = { 0.439998060464859, 1.64400005340576, -14.2089996337891 }
            },
            {
                uniqueID = 0,
                ID = 8357,
                position = { 1.25899791717529, 1.64400005340576, -13.8849992752075 }
            },
            {
                uniqueID = 6665,
                ID = 6665,
                position = { -6.08000135421753, 0.949999988079071, -22.7399978637695 }
            }
        }
    },
    Raids = {
        [1003953] = {
            bps = {
                {
                    ID = 1,
                    position = { 1.79900002479553, 0.898999989032745, -23.7360000610352 },
                    range = 0,
                    dir = 0
                }
            },
            nps = {
                {
                    uniqueID = 6665,
                    ID = 6665,
                    position = { -6.01000022888184, 1.22000002861023, -22.7099990844727 }
                }
            }
        }
    },
    MapInfo = {
        [0] = {
            MinPos = { x = -17.2257232666016, y = -32.0413856506348 },
            Size = { x = 35, y = 35 }
        }
    }
}
return Scene_room_nif1
