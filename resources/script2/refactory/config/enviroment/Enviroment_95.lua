-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_95.txt

local Enviroment_95 = {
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
        fogColor = { 0.374999910593033, 0.299999982118607, 0.75, 1 },
        fogMode = 1,
        fogStartDistance = 10,
        fogEndDistance = 200,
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
        nearFogDistance = 150,
        farFogColor = { 0.374999910593033, 0.299999982118607, 0.75, 1 },
        farFogDistance = 260,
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
        applyFog = true
    },
    bloom = { index = 0 }
}
return Enviroment_95
