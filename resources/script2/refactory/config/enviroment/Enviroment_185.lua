-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_185.txt

local Enviroment_185 = {
    global = {
        sunDir = { 0.469846308231354, -0.866025447845459, -0.171010136604309, 0 },
        sunColor = { 0.952830195426941, 0.897899746894836, 0.710128128528595, 1 }
    },
    lighting = {
        ambientMode = 0,
        ambientLight = { 0.943396210670471, 0.964764773845673, 1, 1 },
        ambientIntensity = 1,
        defaultReflectionMode = 0,
        defaultReflectionResolution = 0,
        reflectionBounces = 1,
        reflectionIntensity = 0
    },
    fog = {
        fog = true,
        fogColor = { 0.699999988079071, 0.927847981452942, 1, 1 },
        fogMode = 1,
        fogStartDistance = 30,
        fogEndDistance = 140,
        globalFogTuner = 0,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = -5,
        heightFogEnd = 60,
        scatteringDensity = 1,
        scatteringFalloff = 4,
        scatteringExponent = 12.5,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 0.36445352435112, 0.755773842334747, 0.99056601524353, 1 },
        nearFogDistance = 90,
        farFogColor = { 0.699999988079071, 0.927847981452942, 1, 1 },
        farFogDistance = 160,
        enableLocalHeightFog = 0,
        localHeightFogStart = 0,
        localHeightFogEnd = 1,
        localHeightFogColor = { 0, 0, 0, 0 }
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.495999991893768 },
    customskybox = {
        texPath = "Assets/Art/scene/enviroment/sky/surface_pronteraneo_L_sky",
        tint = { 1, 1, 1, 1 },
        rotation = 130,
        exposure = 1,
        finite = true,
        sunsize = 0,
        applyFog = false
    },
    bloom = {
        index = 0,
        version = 1,
        threshold = 0.600000023841858,
        intensity = 0.75,
        bExposure = false,
        scatter = 0.899999976158142,
        clamp = 0,
        highQualityFiltering = false,
        dirtIntensity = 0
    }
}
return Enviroment_185
