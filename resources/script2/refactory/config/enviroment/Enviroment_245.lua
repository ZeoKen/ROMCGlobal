-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_245.txt

local Enviroment_245 = {
    global = {
        sunDir = { -0.446137189865112, -0.462735801935196, 0.766052961349487, 0 },
        sunColor = { 1, 0.959416151046753, 0.820754706859589, 1 }
    },
    fog = {
        fog = true,
        fogColor = { 0.594339609146118, 0.940867245197296, 1, 1 },
        fogMode = 1,
        fogStartDistance = 30,
        fogEndDistance = 220,
        globalFogTuner = -0.119999997317791,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = -100,
        heightFogEnd = 180,
        scatteringDensity = 2.39000010490417,
        scatteringFalloff = 4,
        scatteringExponent = 40,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 1, 0.937161147594452, 0.424528300762177, 1 },
        nearFogDistance = 0,
        farFogColor = { 0.594339609146118, 0.940867245197296, 1, 1 },
        farFogDistance = 100,
        enableLocalHeightFog = 0,
        localHeightFogStart = 0,
        localHeightFogEnd = 1,
        localHeightFogColor = { 0, 0, 0, 0 }
    },
    volumes = {},
    flare = { flareFadeSpeed = 1, flareStrength = 0.495999991893768 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/sky_sc_aebtzc_01",
        tint = { 1, 1, 1, 1 },
        rotation = 360,
        exposure = 0.949999988079071,
        finite = true,
        sunsize = 0,
        applyFog = false
    },
    bloom = {
        index = 0,
        version = 1,
        threshold = 0.759999990463257,
        intensity = 0.600000023841858,
        bExposure = false,
        scatter = 0.899999976158142,
        clamp = 0,
        highQualityFiltering = false,
        dirtIntensity = 0
    }
}
return Enviroment_245
