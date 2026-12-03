-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_41.txt

local Enviroment_41 = {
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
        fogColor = { 0.368728399276733, 0.597178101539612, 0.911764681339264, 0 },
        fogMode = 1,
        fogStartDistance = 30,
        fogEndDistance = 120
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.574999988079071 },
    skybox = {
        type = 3,
        sunColor = { 1, 0.951014220714569, 0.845588207244873, 1 },
        sunIntensity = 1.21000003814697,
        sunBounceIntensity = 1,
        sunRotation = { 35, 180.000122070313, 0 },
        sunFlare = "Enviroment/50mmZoom",
        sunSize = 0.0299999993294477,
        atmoshpereThickness = 0.600000023841858,
        skyTint = { 0.153276383876801, 0.522377908229828, 0.595588207244873, 0 },
        ground = { 0.00264922389760613, 0.182705000042915, 0.360294103622437, 0 },
        exposure = 2.04999995231628,
        cubemap = "Enviroment/skystars/new_sky_2",
        cubemapAlpha = "Enviroment/skystars/new_sky_2_a",
        cubemapRotation = 226,
        cubemapTint = { 1, 1, 1, 0.602999985218048 }
    },
    bloom = { index = 0 }
}
return Enviroment_41
