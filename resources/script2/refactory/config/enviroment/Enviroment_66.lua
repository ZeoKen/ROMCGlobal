-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_66.txt

local Enviroment_66 = {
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
        fogColor = { 0.484969735145569, 0.741535902023315, 0.955882370471954, 1 },
        fogMode = 1,
        fogStartDistance = 40,
        fogEndDistance = 180
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.574999988079071 },
    skybox = {
        type = 3,
        sunColor = { 0.838235259056091, 0.675944149494171, 0.326665222644806, 1 },
        sunIntensity = 1,
        sunBounceIntensity = 1,
        sunRotation = { 28.000207901001, 51.2700004577637, 0.0000338436075253412 },
        sunFlare = "Enviroment/50mmZoom",
        sunSize = 0,
        atmoshpereThickness = 0.660000026226044,
        skyTint = { 0.106779836118221, 0.522028207778931, 0.58088231086731, 0 },
        ground = { 0.313311010599136, 0.507248640060425, 0.698529422283173, 0 },
        exposure = 4,
        cubemap = "Enviroment/skyclouds/sky_luoyang_day",
        cubemapRotation = 243,
        cubemapTint = { 1, 1, 1, 1 }
    },
    bloom = { index = 0 }
}
return Enviroment_66
