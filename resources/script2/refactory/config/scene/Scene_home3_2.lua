-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Scene/Scene_home3_2.txt

local Scene_home3_2 = {
    PVE = {
        bps = { { ID = 1, position = { -1.90699994564056, 0, -3.73600006103516 }, range = 0 } },
        eps = {
            {
                ID = 1,
                commonEffectID = 16,
                position = { -2.49000000953674, 0, 1.55999994277954 },
                nextSceneID = 62,
                nextSceneBornPointID = 2,
                type = 0,
                range = 1.29999995231628
            }
        }
    },
    Raids = {
        [3009] = {
            bps = { { ID = 1, position = { 3.40000009536743, 0, 0 }, range = 0 } },
            eps = {
                {
                    ID = 1,
                    commonEffectID = 16,
                    position = { 3.49000000953674, 0, 3.96000003814697 },
                    nextSceneID = 1,
                    nextSceneBornPointID = 1,
                    type = 0,
                    range = 1.29999995231628
                }
            }
        }
    }
}
return Scene_home3_2
