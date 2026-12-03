-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Scene/Scene_sc_jymg_001.txt

local Scene_sc_jymg_001 = {
    PVE = {
        bps = { { ID = 1, position = { 0, 0, -30.1499996185303 }, range = 0, dir = 1 } },
        eps = {
            {
                ID = 1,
                commonEffectID = 16,
                exitType = 0,
                position = { 0, 0, -35.2600021362305 },
                nextSceneID = 1,
                nextSceneBornPointID = 1,
                type = 0,
                range = 1
            }
        },
        nps = {
            {
                uniqueID = 815360,
                ID = 815360,
                position = { 0, 1, 8.63000011444092 },
                dir = 180,
                xdir = 360
            },
            {
                uniqueID = 815437,
                ID = 815437,
                position = { -4.46000003814697, 1, 7.8600001335144 },
                dir = 180,
                xdir = 360
            },
            {
                uniqueID = 815438,
                ID = 815438,
                position = { 4.1399998664856, 1, 7.8600001335144 },
                dir = 180,
                xdir = 360
            },
            {
                uniqueID = 815454,
                ID = 815454,
                position = { -16.0480003356934, 4.28999996185303, -14.8039999008179 },
                dir = 60.0000038146973,
                xdir = 360
            },
            {
                uniqueID = 813764,
                ID = 813764,
                position = { 16.1919994354248, 4.28999996185303, -14.6590003967285 },
                dir = 325.750732421875,
                xdir = 360,
                waitaction = "functional_action"
            }
        }
    },
    MapInfo = { [0] = { MinPos = { x = -32.5, y = -39.5999984741211 }, Size = { x = 65, y = 65 } } }
}
return Scene_sc_jymg_001
