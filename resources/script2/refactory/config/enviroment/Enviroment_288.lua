-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_288.txt

local Enviroment_288 = {
    global = { sunDir = { 0, 0, 1, 0 }, sunColor = { 1, 1, 1, 1 } },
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
        fogColor = { 0.51397293806076, 0.840978443622589, 0.99056601524353, 1 },
        fogMode = 1,
        fogStartDistance = 0,
        fogEndDistance = 100,
        globalFogTuner = 0.150000005960464,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = 0,
        heightFogEnd = 260,
        scatteringDensity = 0,
        scatteringFalloff = 1,
        scatteringExponent = 0,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 0.820754706859589, 0.985769093036652, 1, 1 },
        nearFogDistance = 70,
        farFogColor = { 0.51397293806076, 0.840978443622589, 0.99056601524353, 1 },
        farFogDistance = 100,
        enableLocalHeightFog = 0,
        localHeightFogStart = 0,
        localHeightFogEnd = 1,
        localHeightFogColor = { 0, 0, 0, 0 }
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/sky_dis_iz_dis_003_d",
        tint = { 1, 1, 1, 1 },
        rotation = 50,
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
return Enviroment_288
