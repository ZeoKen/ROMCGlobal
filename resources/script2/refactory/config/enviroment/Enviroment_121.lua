-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_121.txt

local Enviroment_121 = {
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
        fogColor = { 0.570754706859589, 0.846487760543823, 1, 1 },
        fogMode = 1,
        fogStartDistance = 70,
        fogEndDistance = 400
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.46900001168251 },
    skybox = {
        type = 1,
        cubemap = "Enviroment/skyclouds/sky_moon_lake",
        cubemapRotation = 133,
        cubemapTint = { 1, 1, 1, 1 },
        exposure = 0.610000014305115
    },
    bloom = { index = 1 }
}
return Enviroment_121
