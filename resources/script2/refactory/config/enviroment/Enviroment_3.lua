-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_3.txt

local Enviroment_3 = {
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
        fogColor = { 0.216262951493263, 0.686448693275452, 0.919117629528046, 0 },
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
        skyTint = { 0.106779836118221, 0.522028207778931, 0.58088231086731, 0 },
        ground = { 0.115376271307468, 0.515323519706726, 0.713235259056091, 0 },
        exposure = 4,
        cubemap = "Enviroment/skycloud/new_sky_1",
        cubemapRotation = 243,
        cubemapTint = { 1, 1, 1, 1 }
    },
    bloom = { index = 0 }
}
return Enviroment_3
