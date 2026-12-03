-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_125.txt

local Enviroment_125 = {
    lighting = {
        ambientMode = 0,
        ambientLight = { 0.331612676382065, 0.584298014640808, 0.867924511432648, 1 },
        ambientIntensity = 1,
        defaultReflectionMode = 0,
        defaultReflectionResolution = 0,
        reflectionBounces = 1,
        reflectionIntensity = 0
    },
    fog = {
        fog = true,
        fogColor = { 0.201406180858612, 0.376335710287094, 0.584905624389648, 0 },
        fogMode = 1,
        fogStartDistance = 60,
        fogEndDistance = 400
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
    bloom = { index = 0 }
}
return Enviroment_125
