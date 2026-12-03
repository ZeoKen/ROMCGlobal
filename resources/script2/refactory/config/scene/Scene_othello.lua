-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Scene/Scene_othello.txt

local Scene_othello = {
    Public = {
        rps = {
            {
                position = { -6.51601600646973, 14.556640625, -47.5015640258789 },
                type = 1,
                size = { 20, 20 }
            },
            {
                position = { 20.9839839935303, 14.556640625, 6.79843711853027 },
                type = 1,
                size = { 20, 20 }
            },
            {
                position = { 38.9839859008789, 14.556640625, -42.0015640258789 },
                type = 1,
                size = { 35, 45 }
            },
            {
                position = { -5.21601581573486, 14.556640625, -13.8015623092651 },
                type = 1,
                size = { 25, 45 }
            }
        }
    },
    PVE = {
        bps = {
            { ID = 1, position = { -40.0699996948242, 0, -45.0599937438965 }, range = 0 },
            { ID = 2, position = { -33.2999992370605, 0, -41.1999969482422 }, range = 0 }
        },
        eps = {
            {
                ID = 1,
                commonEffectID = 16,
                exitType = 0,
                position = { -32.6199989318848, 0, -40.6399917602539 },
                nextSceneID = 91,
                nextSceneBornPointID = 3,
                type = 0,
                range = 1.29999995231628
            }
        }
    },
    Raids = {
        [1072] = {
            bps = {
                { ID = 1, position = { 5.25, 1.29999995231628, 53.6800003051758 }, range = 0 },
                { ID = 2, position = { 4.5, 1.62999999523163, -65.4899978637695 }, range = 0 }
            },
            nps = {
                {
                    uniqueID = 1,
                    ID = 9341,
                    position = { 4.82000017166138, 1.63999998569489, -55.25 }
                },
                {
                    uniqueID = 2,
                    ID = 9341,
                    position = { 4.51999998092651, 1.39999997615814, 44.1100006103516 }
                },
                { uniqueID = 3, ID = 9361, position = { 4, -1.5, -33.6100006103516 } },
                {
                    uniqueID = 4,
                    ID = 9362,
                    position = { -9.11999988555908, -1.5, -20.3999996185303 }
                },
                {
                    uniqueID = 5,
                    ID = 9363,
                    position = { -22.3500003814697, -1.5, -7.09999990463257 }
                },
                {
                    uniqueID = 6,
                    ID = 9364,
                    position = { -9.05000019073486, -1.5, 6.05000019073486 }
                },
                { uniqueID = 7, ID = 9365, position = { 4.1100001335144, -1.5, 19.2800006866455 } },
                { uniqueID = 8, ID = 9366, position = { 17.3999996185303, -1.5, 5.94000005722046 } },
                {
                    uniqueID = 9,
                    ID = 9367,
                    position = { 30.5200004577637, -1.5, -7.17999982833862 }
                },
                {
                    uniqueID = 10,
                    ID = 9368,
                    position = { 17.3299999237061, -1.5, -20.3999996185303 }
                },
                {
                    uniqueID = 11,
                    ID = 9369,
                    position = { 4.1399998664856, 0.100000001490116, -7.21999979019165 }
                }
            }
        }
    },
    MapInfo = {
        [0] = {
            MinPos = { x = -68.4000015258789, y = -76.8000030517578 },
            Size = { x = 145, y = 145 }
        }
    }
}
return Scene_othello
