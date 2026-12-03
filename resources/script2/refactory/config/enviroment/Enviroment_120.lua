-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_120.txt

local Enviroment_120 = {
    lighting = {
        ambientMode = 0,
        ambientLight = { 1, 1, 1, 1 },
        ambientIntensity = 1,
        defaultReflectionMode = 0,
        defaultReflectionResolution = 0,
        reflectionBounces = 1,
        reflectionIntensity = 0
    },
    fog = { fog = false },
    flare = { flareFadeSpeed = 1, flareStrength = 0.574999988079071 },
    skybox = {
        type = 3,
        atmoshpereThickness = 0.649999976158142,
        skyTint = { 0.106779836118221, 0.522028207778931, 0.58088231086731, 0 },
        ground = { 0.313311010599136, 0.507248640060425, 0.698529422283173, 0 },
        exposure = 4,
        cubemap = "Enviroment/skyclouds/sky_moon_lake_01",
        cubemapRotation = 243,
        cubemapTint = { 1, 1, 1, 1 }
    },
    bloom = { index = 1 }
}
return Enviroment_120
