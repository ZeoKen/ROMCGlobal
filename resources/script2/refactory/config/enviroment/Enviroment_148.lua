-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_148.txt

local Enviroment_148 = {
    global = {
        sunDir = { 0.364100158214569, -0.779615819454193, -0.509539604187012, 0 },
        sunColor = { 0.352941185235977, 0.625708699226379, 0.878431379795074, 1 }
    },
    fog = {
        fog = true,
        fogColor = { 0.288091838359833, 0.783018887042999, 0.721920847892761, 1 },
        fogMode = 1,
        fogStartDistance = 5,
        fogEndDistance = 60,
        globalFogTuner = -0.0199999995529652,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = -30,
        heightFogEnd = 500,
        scatteringDensity = 0,
        scatteringFalloff = 1,
        scatteringExponent = 0,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 0.0978995934128761, 0.356040567159653, 0.518867909908295, 1 },
        nearFogDistance = 100,
        farFogColor = { 0.288091838359833, 0.783018887042999, 0.721920847892761, 1 },
        farFogDistance = 260,
        enableLocalHeightFog = 1,
        localHeightFogStart = -40,
        localHeightFogEnd = -5,
        localHeightFogColor = { 0.102082587778568, 0.16019794344902, 0.349056601524353, 1 }
    },
    flare = { flareFadeSpeed = 0, flareStrength = 0 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/sky_pldl_004_d",
        tint = { 1, 1, 1, 1 },
        rotation = 0,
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
return Enviroment_148
