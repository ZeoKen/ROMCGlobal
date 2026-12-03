-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Scene/Scene_room_lhz4.txt

local Scene_room_lhz4 = {
    PVE = {
        bps = {
            {
                ID = 1,
                position = { -14.1599998474121, -1.78999996185303, -13.3100004196167 },
                range = 0
            }
        },
        eps = {
            {
                ID = 1,
                commonEffectID = 16,
                position = { -16.2859992980957, -1.78999996185303, -15.7700004577637 },
                nextSceneID = 76,
                nextSceneBornPointID = 3,
                type = 0,
                range = 1.29999995231628
            },
            {
                ID = 2,
                commonEffectID = 16,
                position = { -11.0100002288818, -1.78999996185303, -15.8879995346069 },
                nextSceneID = 76,
                nextSceneBornPointID = 3,
                type = 0,
                range = 1.29999995231628
            }
        }
    },
    Raids = {
        [50045] = {
            bps = {
                {
                    ID = 1,
                    position = { -14.0800018310547, -1.9099999666214, -4.47000217437744 },
                    range = 0
                }
            },
            eps = {
                {
                    ID = 1,
                    commonEffectID = 16,
                    position = { -12.2199993133545, -2, -15.5400009155273 },
                    nextSceneID = 0,
                    nextSceneBornPointID = 4,
                    type = 0,
                    range = 1
                }
            },
            nps = {
                {
                    uniqueID = 1,
                    ID = 0,
                    position = { -9.9640007019043, 4.44000005722046, -0.219000816345215 }
                }
            }
        },
        [1000105] = {
            bps = {
                {
                    ID = 1,
                    position = { -14.2200002670288, -1.9099999666214, -13.3800039291382 },
                    range = 0
                }
            },
            nps = {
                {
                    uniqueID = 803346,
                    ID = 803346,
                    position = { -12.9200000762939, -1.97000002861023, -12.6600036621094 }
                },
                {
                    uniqueID = 803345,
                    ID = 803345,
                    position = { -11.8799991607666, -1.97000002861023, -13.370002746582 }
                },
                {
                    uniqueID = 803340,
                    ID = 803340,
                    position = { -10.7699995040894, -1.97000002861023, -12.8400030136108 }
                },
                {
                    uniqueID = 1,
                    ID = 803346,
                    position = { -12.1400012969971, -1.97000002861023, -8.43000316619873 }
                },
                {
                    uniqueID = 2,
                    ID = 803345,
                    position = { -11.9499998092651, -1.97000002861023, -6.95000171661377 }
                },
                {
                    uniqueID = 3,
                    ID = 803340,
                    position = { -14.7300004959106, -1.97000002861023, -7.87000274658203 }
                },
                {
                    uniqueID = 803359,
                    ID = 803359,
                    position = { -13.6400012969971, -1.97000002861023, -8.06000328063965 }
                },
                {
                    uniqueID = 803364,
                    ID = 803364,
                    position = { -13.6330013275146, -1.97000002861023, -6.01000308990479 }
                },
                {
                    uniqueID = 5,
                    ID = 803359,
                    position = { -13.6400051116943, -1.97000002861023, -8.06000518798828 }
                }
            }
        },
        [1000005] = {
            bps = {
                {
                    ID = 1,
                    position = { -14.0800018310547, -1.9099999666214, -4.47000217437744 },
                    range = 0
                }
            },
            eps = {
                {
                    ID = 1,
                    commonEffectID = 16,
                    position = { -12.2199993133545, -2, -15.5400009155273 },
                    nextSceneID = 0,
                    nextSceneBornPointID = 4,
                    type = 0,
                    range = 1
                }
            },
            nps = {
                {
                    uniqueID = 1,
                    ID = 0,
                    position = { -9.9640007019043, 4.44000005722046, -0.219000816345215 }
                }
            }
        }
    },
    MapInfo = {
        [0] = {
            MinPos = { x = -27.0393753051758, y = -19.1540756225586 },
            Size = { x = 25, y = 25 }
        }
    }
}
return Scene_room_lhz4
