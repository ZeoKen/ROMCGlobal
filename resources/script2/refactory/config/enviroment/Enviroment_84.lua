-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_84.txt

local Enviroment_84 = {
    global = {
        sunDir = { -0.737770318984985, -0.0149363726377487, 0.674886584281921, 0 },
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
        fogColor = { 0.27171590924263, 0.340949892997742, 0.669811308383942, 1 },
        fogMode = 1,
        fogStartDistance = 10,
        fogEndDistance = 300,
        globalFogTuner = 0,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = -30,
        heightFogEnd = 200,
        scatteringDensity = 1.20000004768372,
        scatteringFalloff = 1,
        scatteringExponent = 17.2000007629395,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 0.531994163990021, 0.337254911661148, 0.69803923368454, 1 },
        nearFogDistance = 120,
        farFogColor = { 0.27171590924263, 0.340949892997742, 0.669811308383942, 1 },
        farFogDistance = 300,
        enableLocalHeightFog = 0,
        localHeightFogStart = 0,
        localHeightFogEnd = 1,
        localHeightFogColor = { 0, 0, 0, 0 }
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.495999991893768 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/sky_comodo_001_d",
        tint = { 1, 1, 1, 1 },
        rotation = 127.099998474121,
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
return Enviroment_84
