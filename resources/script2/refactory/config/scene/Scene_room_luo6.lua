-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Scene/Scene_room_luo6.txt

local Scene_room_luo6 = {
    PVE = {
        bps = {
            {
                ID = 1,
                position = { 0.0099980914965272, -7.68299961090088, -41.3099975585938 },
                range = 0
            }
        },
        eps = {
            {
                ID = 1,
                commonEffectID = 16,
                position = { 0.000626444758381695, -7.6803674697876, -43.0674591064453 },
                nextSceneID = 99,
                nextSceneBornPointID = 2,
                type = 0,
                range = 1.29999995231628
            }
        }
    },
    Raids = {
        [1000301] = {
            bps = {
                {
                    ID = 1,
                    position = { 0.00999999977648258, 0.800000011920929, 2.41000008583069 },
                    range = 0
                }
            },
            eps = {
                {
                    ID = 1,
                    commonEffectID = 16,
                    position = { 0.000637471675872803, 1.74963212013245, 29.5925178527832 },
                    nextSceneID = 1,
                    nextSceneBornPointID = 1,
                    type = 0,
                    range = 1.29999995231628
                }
            }
        }
    },
    MapInfo = {
        [0] = { MinPos = { x = -40, y = -47.1199989318848 }, Size = { x = 80, y = 80 } },
        [0] = { MinPos = { x = -40, y = -47.1199989318848 }, Size = { x = 80, y = 80 } }
    }
}
return Scene_room_luo6
