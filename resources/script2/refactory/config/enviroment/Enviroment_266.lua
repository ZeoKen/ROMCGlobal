-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_266.txt

local Enviroment_266 = {
    global = {
        sunDir = { 0.327253878116608, -0.922470331192017, -0.204824760556221, 0 },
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
        fogColor = { 0.363919526338577, 0.571982979774475, 0.820754706859589, 1 },
        fogMode = 1,
        fogStartDistance = 8,
        fogEndDistance = 130,
        globalFogTuner = 0,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = -20,
        heightFogEnd = 220,
        scatteringDensity = 0,
        scatteringFalloff = 4,
        scatteringExponent = 0,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 0.509077966213226, 0.573231637477875, 0.830188691616058, 1 },
        nearFogDistance = 8,
        farFogColor = { 0.363919526338577, 0.571982979774475, 0.820754706859589, 1 },
        farFogDistance = 80,
        enableLocalHeightFog = 0,
        localHeightFogStart = 0,
        localHeightFogEnd = 1,
        localHeightFogColor = { 0, 0, 0, 0 }
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.495999991893768 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/surface_pronteraneo_n_sky",
        tint = { 1, 1, 1, 1 },
        rotation = 130,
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
return Enviroment_266
