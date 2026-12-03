-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_114.txt

local Enviroment_114 = {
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
        fogColor = { 0.184364169836044, 0.500382006168365, 0.808823525905609, 0 },
        fogMode = 1,
        fogStartDistance = 30,
        fogEndDistance = 200
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0 },
    skybox = {
        type = 3,
        atmoshpereThickness = 0.5,
        skyTint = { 0.121107287704945, 0.358477622270584, 0.823529422283173, 0 },
        ground = { 0, 0.116632878780365, 0.676470577716827, 0 },
        exposure = 0.200000002980232,
        cubemap = "Enviroment/skystars/new_sky_2",
        cubemapAlpha = "Enviroment/skystars/new_sky_2_a",
        cubemapRotation = 319,
        cubemapTint = { 0.647058844566345, 0.912373185157776, 1, 1 }
    },
    bloom = { index = 0 }
}
return Enviroment_114
