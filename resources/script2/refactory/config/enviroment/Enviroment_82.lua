-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_82.txt

local Enviroment_82 = {
    global = {
        sunDir = { -0.611351013183594, -0.194970771670341, 0.766965687274933, 0 },
        sunColor = { 1, 0.57635635137558, 0.321568608283997, 1 }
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
        fogColor = { 0.330644488334656, 0.314702719449997, 0.641509413719177, 1 },
        fogMode = 1,
        fogStartDistance = 10,
        fogEndDistance = 260,
        globalFogTuner = 0,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = -30,
        heightFogEnd = 220,
        scatteringDensity = 1.20000004768372,
        scatteringFalloff = 4,
        scatteringExponent = 14.1999998092651,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 0.510415136814117, 0.316393733024597, 0.745283007621765, 1 },
        nearFogDistance = 140,
        farFogColor = { 0.330644488334656, 0.314702719449997, 0.641509413719177, 1 },
        farFogDistance = 260,
        enableLocalHeightFog = 0,
        localHeightFogStart = 0,
        localHeightFogEnd = 1,
        localHeightFogColor = { 0, 0, 0, 0 }
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.495999991893768 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/sky_comodo_001_d",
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
        intensity = 1.20000004768372,
        bExposure = false,
        scatter = 0.899999976158142,
        clamp = 0,
        highQualityFiltering = false,
        dirtIntensity = 0
    }
}
return Enviroment_82
