-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Scene/Scene_upgrade_p12__ct.txt

local Scene_upgrade_p12__ct = {
    PVE = {
        bps = {
            {
                ID = 1,
                position = { -28.6599998474121, -0.0199999995529652, -33.3600006103516 },
                range = 0
            }
        },
        eps = {
            {
                ID = 1,
                commonEffectID = 16,
                position = { -29.3199996948242, 0.00999999977648258, 17.6100006103516 },
                nextSceneID = 1,
                nextSceneBornPointID = 1,
                type = 0,
                range = 1
            }
        }
    },
    Raids = {
        [68014] = {
            bps = {
                {
                    ID = 1,
                    position = { -37.2599983215332, 0.0299999993294477, 20.5599994659424 },
                    range = 0
                }
            },
            nps = {
                {
                    uniqueID = 1,
                    ID = 801224,
                    position = { -39.0800018310547, 0.109999895095825, 21.1399993896484 }
                },
                {
                    uniqueID = 2,
                    ID = 801184,
                    position = { -38.1279983520508, 0.109999895095825, 21.1469993591309 }
                }
            }
        },
        [68013] = {
            bps = {
                {
                    ID = 1,
                    position = { -19.8099994659424, 0.0299999993294477, -12.960000038147 },
                    range = 0
                }
            },
            nps = {
                {
                    uniqueID = 1,
                    ID = 801212,
                    position = { -21.7900009155273, 0.109999895095825, -12.0500001907349 }
                },
                {
                    uniqueID = 2,
                    ID = 801205,
                    position = { -22.9799995422363, 0.109999999403954, -12.8699998855591 }
                },
                {
                    uniqueID = 3,
                    ID = 801173,
                    position = { -21.8799991607666, 0.0900000035762787, -13.2200002670288 }
                },
                {
                    uniqueID = 4,
                    ID = 801175,
                    position = { -20.75, 0.109999895095825, -12.960000038147 }
                },
                {
                    uniqueID = 6,
                    ID = 801174,
                    position = { -19.8999996185303, 0.109999895095825, -13.9499998092651 }
                },
                {
                    uniqueID = 7,
                    ID = 801207,
                    position = { -21.1700000762939, 0.109999895095825, -14.2200002670288 }
                },
                {
                    uniqueID = 8,
                    ID = 801176,
                    position = { -23.0699996948242, 0.109999895095825, -14.2600002288818 }
                },
                {
                    uniqueID = 5,
                    ID = 801206,
                    position = { -24.0599994659424, 0.109999895095825, -13.75 }
                }
            }
        }
    },
    MapInfo = {
        [0] = {
            MinPos = { x = -68.7386016845703, y = -45.3021087646484 },
            Size = { x = 75, y = 75 }
        }
    }
}
return Scene_upgrade_p12__ct
