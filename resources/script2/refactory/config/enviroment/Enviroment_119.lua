-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_119.txt

local Enviroment_119 = {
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
        fogColor = { 0.478314071893692, 0.201124548912048, 0.882352948188782, 1 },
        fogMode = 1,
        fogStartDistance = 50,
        fogEndDistance = 240
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.230000004172325 },
    skybox = {
        type = 3,
        atmoshpereThickness = 0.300000011920929,
        skyTint = { 0.742647051811218, 0, 0.568509101867676, 0 },
        ground = { 0.198529422283173, 0.270385593175888, 1, 0 },
        exposure = 1.10000002384186,
        cubemap = "Enviroment/skystars/new_sky_2",
        cubemapAlpha = "Enviroment/skystars/new_sky_2_a",
        cubemapRotation = 360,
        cubemapTint = { 1, 1, 1, 1 }
    },
    lightmap = {
        mode = 1,
        color = { 0.667099475860596, 0.525453925132751, 0.905660390853882, 1 },
        duration = 3
    },
    bloom = { index = 1 }
}
return Enviroment_119
