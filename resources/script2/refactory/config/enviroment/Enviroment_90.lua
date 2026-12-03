-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_90.txt

local Enviroment_90 = {
    global = {
        sunDir = { 0.825980365276337, -0.494738817214966, 0.270166575908661, 0 },
        sunColor = { 0.992156863212585, 0.932852625846863, 0.635294139385223, 1 }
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
        fogColor = { 0.65717339515686, 0.953705430030823, 0.981132090091705, 0.796078443527222 },
        fogMode = 1,
        fogStartDistance = 30,
        fogEndDistance = 230,
        globalFogTuner = 0,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = -30,
        heightFogEnd = 400,
        scatteringDensity = 1.39999997615814,
        scatteringFalloff = 4,
        scatteringExponent = 16.2000007629395,
        heightFogMinOpacity = 0.5,
        radiusFogFactor = 1,
        nearFogColor = { 0.933962285518646, 0.866863429546356, 0.6432004570961, 1 },
        nearFogDistance = 140,
        farFogColor = { 0.65717339515686, 0.953705430030823, 0.981132090091705, 0.796078443527222 },
        farFogDistance = 230,
        enableLocalHeightFog = 0,
        localHeightFogStart = 0,
        localHeightFogEnd = 1,
        localHeightFogColor = { 0, 0, 0, 0 }
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.495999991893768 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/sky_dis_iz_dis_002_d",
        tint = { 1, 1, 1, 1 },
        rotation = 145,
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
return Enviroment_90
