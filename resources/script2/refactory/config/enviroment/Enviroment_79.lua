-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_79.txt

local Enviroment_79 = {
    lighting = {
        ambientMode = 0,
        ambientLight = { 1, 1, 1, 1 },
        ambientIntensity = 1,
        defaultReflectionMode = 0,
        defaultReflectionResolution = 0,
        reflectionBounces = 1,
        reflectionIntensity = 0
    },
    fog = {
        fog = true,
        fogColor = { 0.669811308383942, 0.760220110416412, 1, 1 },
        fogMode = 1,
        fogStartDistance = 30,
        fogEndDistance = 330,
        globalFogTuner = 0,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = 150,
        heightFogEnd = 700
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0 },
    skybox = {
        type = 3,
        atmoshpereThickness = 0.550000011920929,
        skyTint = { 0.0803666785359383, 0.174011901021004, 0.405660390853882, 0 },
        ground = { 0.220274150371552, 0.463910669088364, 0.707547187805176, 0 },
        exposure = 0.400000005960464,
        cubemap = "Enviroment/skyclouds/sky_eclage_day",
        cubemapRotation = 260,
        cubemapTint = { 1, 1, 1, 1 }
    },
    lightmap = { mode = 0, color = { 1, 1, 1, 1 }, duration = 3 },
    bloom = { index = 0 }
}
return Enviroment_79
