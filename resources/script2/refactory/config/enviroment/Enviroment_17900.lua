-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_17900.txt

local Enviroment_17900 = {
    global = {
        sunDir = { -0.677809953689575, -0.706366240978241, -0.204011723399162, 0 },
        sunColor = { 1, 1, 1, 1 }
    },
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
        fogColor = { 0.206924170255661, 0.40071365237236, 0.707547187805176, 1 },
        fogMode = 1,
        fogStartDistance = 10,
        fogEndDistance = 60,
        globalFogTuner = 0.0500000007450581,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = -100,
        heightFogEnd = 260,
        scatteringDensity = 0,
        scatteringFalloff = 4,
        scatteringExponent = 0,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 0.24608401954174, 0.254946231842041, 0.745283007621765, 1 },
        nearFogDistance = 40,
        farFogColor = { 0.206924170255661, 0.40071365237236, 0.707547187805176, 1 },
        farFogDistance = 140,
        enableLocalHeightFog = 0,
        localHeightFogStart = 0,
        localHeightFogEnd = 1,
        localHeightFogColor = { 0, 0, 0, 0 }
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.495999991893768 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/sky_teampve6_e",
        tint = { 0.171235308051109, 0.536230444908142, 0.698113203048706, 1 },
        rotation = 130,
        exposure = 1,
        finite = true,
        sunsize = 0,
        applyFog = true
    },
    bloom = {
        index = 1,
        version = 1,
        threshold = 0.600000023841858,
        intensity = 1.20000004768372,
        bExposure = false,
        scatter = 0.899999976158142,
        clamp = 0,
        highQualityFiltering = false,
        dirtIntensity = 0
    }
}
return Enviroment_17900
