-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Scene/Scene_upgrade_p10.txt

local Scene_upgrade_p10 = {
    PVE = {
        bps = {
            {
                ID = 1,
                position = { 0.0299986600875854, 3.45000076293945, -4.52998352050781 },
                range = 0
            },
            {
                ID = 2,
                position = { 0.0300062894821167, 3.45000076293945, -4.52996826171875 },
                range = 0
            }
        },
        nps = {
            {
                uniqueID = 808363,
                ID = 808363,
                position = { 0.389999270439148, 2.90999984741211, -14.7799835205078 }
            },
            {
                uniqueID = 816349,
                ID = 816349,
                position = { 0.389999270439148, 2.90999984741211, -14.7799530029297 }
            }
        }
    },
    Raids = {
        [1003189] = {
            bps = {
                {
                    ID = 2,
                    position = { 0.0300062894821167, 3.45000076293945, -4.52996826171875 },
                    range = 0
                }
            },
            nps = {
                {
                    uniqueID = 816349,
                    ID = 816349,
                    position = { 0.389999270439148, 2.90999984741211, -14.7799530029297 }
                }
            }
        },
        [1000347] = {
            bps = {
                {
                    ID = 1,
                    position = { 0.0299986600875854, 3.45000076293945, -4.52998352050781 },
                    range = 0
                }
            },
            nps = {
                {
                    uniqueID = 808363,
                    ID = 808363,
                    position = { 0.389999270439148, 2.90999984741211, -14.7799835205078 }
                }
            }
        }
    },
    MapInfo = {
        [0] = { MinPos = { x = -4.19000005722046, y = -7.89000034332275 }, Size = { x = 8, y = 8 } }
    }
}
return Scene_upgrade_p10
