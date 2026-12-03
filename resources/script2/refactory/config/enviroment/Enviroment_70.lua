-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_70.txt

local Enviroment_70 = {
    lighting = {
        ambientMode = 0,
        ambientLight = { 1, 1, 1, 1 },
        ambientIntensity = 0,
        defaultReflectionMode = 0,
        defaultReflectionResolution = 0,
        reflectionBounces = 1,
        reflectionIntensity = 0
    },
    fog = {
        fog = true,
        fogColor = { 0.26274511218071, 0.309803932905197, 0.784313797950745, 1 },
        fogMode = 1,
        fogStartDistance = 40,
        fogEndDistance = 500,
        globalFogTuner = 0,
        heightFogMode = 0
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0 },
    skybox = {
        type = 3,
        atmoshpereThickness = 0.560000002384186,
        skyTint = { 0.761663258075714, 0.308823525905609, 1, 0 },
        ground = { 0.341043740510941, 0.166414365172386, 0.595588207244873, 0 },
        exposure = 0.439999997615814,
        cubemap = "Enviroment/skyclouds/sky_eclage_night",
        cubemapRotation = 210,
        cubemapTint = { 0.736591696739197, 0.831938326358795, 0.963235318660736, 1 }
    },
    bloom = { index = 0 }
}
return Enviroment_70
