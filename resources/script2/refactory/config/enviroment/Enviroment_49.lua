-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_49.txt

local Enviroment_49 = {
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
        fogColor = { 0.277745574712753, 0.225747585296631, 0.537735819816589, 0 },
        fogMode = 1,
        fogStartDistance = 45,
        fogEndDistance = 160
    },
    flare = { flareFadeSpeed = 3, flareStrength = 0.529999971389771 },
    skybox = {
        type = 3,
        atmoshpereThickness = 2.35999989509583,
        skyTint = { 1, 1, 1, 0 },
        ground = { 1, 1, 1, 0 },
        exposure = 2.14000010490417,
        cubemap = "Enviroment/skystars/new_sky_2_a",
        cubemapRotation = 243,
        cubemapTint = { 1, 1, 1, 1 }
    },
    lightmap = {
        mode = 1,
        color = { 0.470496594905853, 0.503664255142212, 0.915094316005707, 1 },
        duration = 3
    },
    bloom = { index = 1 }
}
return Enviroment_49
