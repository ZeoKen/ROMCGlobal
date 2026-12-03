-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Scene/Scene_ac03.txt

local Scene_ac03 = {
    PVE = {
        bps = {
            {
                ID = 1,
                position = { 0.139993667602539, 0.279999732971191, 10.8500061035156 },
                range = 0
            }
        }
    },
    Raids = {
        [115] = {
            bps = {
                {
                    ID = 0,
                    position = { 70.3499984741211, -11.7200012207031, -31.6599884033203 },
                    range = 0
                }
            }
        },
        [3000000] = {
            bps = {
                {
                    ID = 0,
                    position = { 0.139991760253906, 0.279999732971191, 10.8500061035156 },
                    range = 0
                }
            },
            nps = {
                {
                    uniqueID = 1000,
                    ID = 1100005,
                    position = { -0.0677242279052734, 0.380702018737793, -9.05398559570313 }
                },
                {
                    uniqueID = 1001,
                    ID = 1100006,
                    position = { 0.132272720336914, 0.380702018737793, -1.67399597167969 }
                },
                {
                    uniqueID = 1002,
                    ID = 1100007,
                    position = { 7.65227317810059, 0.380702018737793, 3.7860107421875 }
                },
                {
                    uniqueID = 1003,
                    ID = 1100011,
                    position = { -6.38772583007813, 0.380702018737793, 1.23600769042969 }
                }
            }
        },
        [139] = {
            bps = {
                {
                    ID = 0,
                    position = { 0.139991760253906, 0.279999732971191, 10.8500061035156 },
                    range = 0
                }
            }
        }
    },
    MapInfo = { [0] = { MinPos = { x = -29.5, y = -31.8999996185303 }, Size = { x = 60, y = 60 } } }
}
return Scene_ac03
