-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_76.txt

local Enviroment_76 = {
    global = {
        sunDir = { 0.656555235385895, -0.668041467666626, 0.350222408771515, 0 },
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
        fogColor = { 0.638216435909271, 0.875060498714447, 0.952830195426941, 1 },
        fogMode = 1,
        fogStartDistance = 10,
        fogEndDistance = 220,
        globalFogTuner = 0.100000001490116,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = 30,
        heightFogEnd = 240,
        scatteringDensity = 0,
        scatteringFalloff = 1,
        scatteringExponent = 4,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 0.678431391716003, 1, 0.935178399085999, 1 },
        nearFogDistance = 60,
        farFogColor = { 0.638216435909271, 0.875060498714447, 0.952830195426941, 1 },
        farFogDistance = 180,
        enableLocalHeightFog = 0,
        localHeightFogStart = 0,
        localHeightFogEnd = 1,
        localHeightFogColor = { 0, 0, 0, 0 }
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/sky_dis_iz_dis_002_d",
        tint = { 1, 1, 1, 1 },
        rotation = 325,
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
return Enviroment_76
