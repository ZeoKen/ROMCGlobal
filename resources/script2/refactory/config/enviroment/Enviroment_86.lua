-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_86.txt

local Enviroment_86 = {
    global = {
        sunDir = { -0.810422837734222, -0.561970710754395, -0.165541678667068, 0 },
        sunColor = { 1, 0.95695024728775, 0.669811308383942, 1 }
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
        fogColor = { 0.588732600212097, 0.9044588804245, 0.99056601524353, 1 },
        fogMode = 1,
        fogStartDistance = 15,
        fogEndDistance = 90,
        globalFogTuner = 0.25,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = 0,
        heightFogEnd = 110,
        scatteringDensity = 1.75999999046326,
        scatteringFalloff = 1,
        scatteringExponent = 6.19999980926514,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 1, 0.925979733467102, 0.679245293140411, 1 },
        nearFogDistance = 60,
        farFogColor = { 0.588732600212097, 0.9044588804245, 0.99056601524353, 1 },
        farFogDistance = 70,
        enableLocalHeightFog = 0,
        localHeightFogStart = 0,
        localHeightFogEnd = 1,
        localHeightFogColor = { 0, 0, 0, 0 }
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/sky_dis_iz_dis_002_d",
        tint = { 1, 1, 1, 1 },
        rotation = 337,
        exposure = 1,
        finite = true,
        sunsize = 0,
        applyFog = true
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
return Enviroment_86
