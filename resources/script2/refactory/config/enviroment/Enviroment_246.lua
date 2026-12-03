-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_246.txt

local Enviroment_246 = {
    global = {
        sunDir = { 0.918865621089935, -0.391690135002136, -0.047592781484127, 0 },
        sunColor = { 0.981132090091705, 0.929316878318787, 0.453542232513428, 1 }
    },
    fog = {
        fog = true,
        fogColor = { 0.185268551111221, 0.754000008106232, 0.611817121505737, 1 },
        fogMode = 1,
        fogStartDistance = 10,
        fogEndDistance = 160,
        globalFogTuner = 0,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = -30,
        heightFogEnd = 1200,
        scatteringDensity = 0.300000011920929,
        scatteringFalloff = 1,
        scatteringExponent = 6,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 0, 0.46484375, 0.5, 1 },
        nearFogDistance = 120,
        farFogColor = { 0.185268551111221, 0.754000008106232, 0.611817121505737, 1 },
        farFogDistance = 260,
        enableLocalHeightFog = 1,
        localHeightFogStart = -9.5,
        localHeightFogEnd = -1.20000004768372,
        localHeightFogColor = { 0.165530696511269, 0.803000032901764, 0.792434215545654, 1 }
    },
    flare = { flareFadeSpeed = 0, flareStrength = 0 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/sky_Guild_baseneo2_d",
        tint = { 0.971698105335236, 0.82800430059433, 0.412513345479965, 1 },
        rotation = 264,
        exposure = 2.5,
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
return Enviroment_246
