-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_251.txt

local Enviroment_251 = {
    global = {
        sunDir = { -0.999343574047089, -0.0134521638974547, 0.0336372591555119, 0 },
        sunColor = { 1, 0.668856024742126, 0.462264180183411, 1 }
    },
    lighting = {
        ambientMode = 0,
        ambientLight = { 1, 1, 1, 1 },
        ambientIntensity = 0,
        defaultReflectionMode = 0,
        defaultReflectionResolution = 0,
        reflectionBounces = 1,
        reflectionIntensity = 0
    },
    fog = {
        fog = true,
        fogColor = { 0.228419959545136, 0.331051826477051, 0.810000002384186, 1 },
        fogMode = 1,
        fogStartDistance = 5,
        fogEndDistance = 160,
        globalFogTuner = 0,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = -30,
        heightFogEnd = 200,
        scatteringDensity = 0.620000004768372,
        scatteringFalloff = 1,
        scatteringExponent = 17.2000007629395,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 0.492434680461884, 0.353773593902588, 0.707547187805176, 1 },
        nearFogDistance = 100,
        farFogColor = { 0.228419959545136, 0.331051826477051, 0.810000002384186, 1 },
        farFogDistance = 220,
        enableLocalHeightFog = 0,
        localHeightFogStart = 0,
        localHeightFogEnd = 1,
        localHeightFogColor = { 0, 0, 0, 0 }
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.495999991893768 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/sky_comodo_001_d",
        tint = { 1, 1, 1, 1 },
        rotation = 135,
        exposure = 1,
        finite = true,
        sunsize = 0,
        applyFog = false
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
return Enviroment_251
