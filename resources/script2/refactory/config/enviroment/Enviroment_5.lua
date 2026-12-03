-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_5.txt

local Enviroment_5 = {
    lighting = {
        ambientMode = 0,
        ambientLight = { 0.286115914583206, 0.583860456943512, 0.926470577716827, 1 },
        ambientIntensity = 1,
        defaultReflectionMode = 0,
        defaultReflectionResolution = 0,
        reflectionBounces = 1,
        reflectionIntensity = 0
    },
    fog = {
        fog = true,
        fogColor = { 0.177119359374046, 0.381826788187027, 0.617647051811218, 0 },
        fogMode = 1,
        fogStartDistance = 40,
        fogEndDistance = 160
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0 },
    skybox = {
        type = 3,
        atmoshpereThickness = 0.5,
        skyTint = { 0.102941155433655, 0.331845670938492, 1, 0 },
        ground = { 0, 0.116632878780365, 0.676470577716827, 0 },
        exposure = 0.25,
        cubemap = "Enviroment/skystars/new_sky_2",
        cubemapAlpha = "Enviroment/skystars/new_sky_2_a",
        cubemapRotation = 319,
        cubemapTint = { 0.816531419754028, 0.801470577716827, 1, 1 }
    },
    bloom = { index = 1 }
}
return Enviroment_5
