-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_94.txt

local Enviroment_94 = {
    global = {
        sunDir = { -0.168681100010872, -0.760583221912384, -0.626944899559021, 0 },
        sunColor = { 0.358490586280823, 0.848271071910858, 1, 1 }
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
        fogColor = { 0.400498390197754, 0.787554025650024, 0.849056601524353, 1.20000004768372 },
        fogMode = 1,
        fogStartDistance = 20,
        fogEndDistance = 110,
        globalFogTuner = 0.100000001490116,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = -30,
        heightFogEnd = 130,
        scatteringDensity = 4,
        scatteringFalloff = 4,
        scatteringExponent = 40,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 0.905660390853882, 0.747782766819, 0.469918102025986, 1 },
        nearFogDistance = 70,
        farFogColor = { 0.400498390197754, 0.787554025650024, 0.849056601524353, 1.20000004768372 },
        farFogDistance = 120,
        enableLocalHeightFog = 0,
        localHeightFogStart = 0,
        localHeightFogEnd = 1,
        localHeightFogColor = { 0, 0, 0, 0 }
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.495999991893768 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/sky_szsj_001_d",
        tint = { 1, 1, 1, 1 },
        rotation = 162,
        exposure = 1,
        finite = true,
        sunsize = 0,
        applyFog = true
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
return Enviroment_94
