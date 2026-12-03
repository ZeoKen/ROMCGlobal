-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Scene/Scene_room_prt_1F.txt

local Scene_room_prt_1F = {
    Public = {
        rps = {
            { position = { -7.34000015258789, 0, -13.2600002288818 }, type = 1, size = { 38, 90 } }
        }
    },
    PVE = {
        bps = {
            {
                ID = 1,
                position = { -7.40000343322754, 0.119631767272949, -33.9299964904785 },
                range = 0
            },
            {
                ID = 2,
                position = { -20.3899993896484, 3.65963172912598, -19.709997177124 },
                range = 0
            },
            {
                ID = 3,
                position = { -7.12999868392944, 0.119631767272949, 7.77000045776367 },
                range = 0
            },
            {
                ID = 4,
                position = { -7.36999750137329, 3.64000010490417, 18.2199974060059 },
                range = 0
            },
            {
                ID = 5,
                position = { -20.2199974060059, 3.75263214111328, 3.65000152587891 },
                range = 0
            },
            {
                ID = 6,
                position = { 6.8399977684021, 3.75263214111328, -18.6100006103516 },
                range = 0
            }
        },
        eps = {
            {
                ID = 1,
                commonEffectID = 16,
                position = { -7.39937496185303, 0.119631767272949, -38.9674530029297 },
                nextSceneID = 1,
                nextSceneBornPointID = 10,
                type = 0,
                range = 1.29999995231628
            },
            {
                ID = 2,
                commonEffectID = 16,
                position = { -24.1493701934814, 3.65963172912598, -16.2574520111084 },
                nextSceneID = 1016,
                nextSceneBornPointID = 1,
                type = 0,
                range = 1.29999995231628
            },
            {
                ID = 3,
                commonEffectID = 16,
                position = { -7.12936925888062, 0.119631767272949, 12.3525419235229 },
                nextSceneID = 42,
                nextSceneBornPointID = 2,
                type = 0,
                range = 1.29999995231628
            },
            {
                ID = 5,
                commonEffectID = 16,
                position = { -24.0493698120117, 3.75263214111328, 3.65254592895508 },
                nextSceneID = 1020,
                nextSceneBornPointID = 1,
                type = 0,
                range = 1.29999995231628
            },
            {
                ID = 6,
                commonEffectID = 16,
                position = { 10.2806253433228, 3.75263214111328, -16.3174591064453 },
                nextSceneID = 36,
                nextSceneBornPointID = 1,
                type = 0,
                range = 1.29999995231628
            }
        },
        nps = {
            {
                uniqueID = 4627,
                ID = 4627,
                position = { -18.1205387115479, 0.21829891204834, -34.5402069091797 }
            }
        }
    },
    Raids = {
        [64827] = {
            bps = {
                {
                    ID = 1,
                    position = { -6.77000045776367, 0.200000047683716, 6.56999778747559 },
                    range = 0
                }
            },
            nps = {
                {
                    uniqueID = 1,
                    ID = 806017,
                    position = { -7.43999862670898, 0.100000143051147, 9.96000099182129 }
                },
                {
                    uniqueID = 2,
                    ID = 806033,
                    position = { -5.54000091552734, 0.0800001621246338, 8.83999824523926 }
                }
            }
        }
    },
    MapInfo = {
        [0] = {
            MinPos = { x = -47.1199989318848, y = -52.2999992370605 },
            Size = { x = 80, y = 80 }
        }
    }
}
return Scene_room_prt_1F
