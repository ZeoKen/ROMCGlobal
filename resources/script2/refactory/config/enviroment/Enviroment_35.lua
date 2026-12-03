-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_35.txt

local Enviroment_35 = {
    global = {
        sunDir = { 0.100957334041595, -0.984807848930359, -0.141284614801407, 0 },
        sunColor = { 0.679245293140411, 0.505562782287598, 0.448558211326599, 1 }
    },
    fog = {
        fog = true,
        fogColor = { 0.396226406097412, 0.427507400512695, 0.792452812194824, 0 },
        fogMode = 1,
        fogStartDistance = 10,
        fogEndDistance = 120,
        globalFogTuner = 0.100000001490116,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = -20,
        heightFogEnd = 300,
        scatteringDensity = 0,
        scatteringFalloff = 1,
        scatteringExponent = 0,
        heightFogMinOpacity = 0,
        radiusFogFactor = 0,
        nearFogColor = { 0.367883175611496, 0.332846730947495, 0.600000023841858, 1 },
        nearFogDistance = 0,
        farFogColor = { 0.396226406097412, 0.427507400512695, 0.792452812194824, 0 },
        farFogDistance = 100,
        enableLocalHeightFog = 1,
        localHeightFogStart = -5,
        localHeightFogEnd = 0,
        localHeightFogColor = { 0.34901961684227, 0.0784313753247261, 0.25111249089241, 0 }
    },
    flare = { flareFadeSpeed = 0, flareStrength = 0 },
    customskybox = {
        texPath = "",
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
return Enviroment_35
