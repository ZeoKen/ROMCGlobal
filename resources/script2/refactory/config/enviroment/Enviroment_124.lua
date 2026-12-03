-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_124.txt

local Enviroment_124 = {
    global = {
        sunDir = { -0.335996478796005, -0.87868195772171, 0.339152693748474, 0 },
        sunColor = { 0.583125710487366, 0.812114477157593, 0.858490586280823, 1 }
    },
    fog = {
        fog = true,
        fogColor = { 0.622641503810883, 0.865229070186615, 1, 1 },
        fogMode = 1,
        fogStartDistance = 5,
        fogEndDistance = 200,
        globalFogTuner = 0,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = 0,
        heightFogEnd = 200,
        scatteringDensity = 0,
        scatteringFalloff = 4,
        scatteringExponent = 0,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 0.298504799604416, 0.619014799594879, 0.811320781707764, 1 },
        nearFogDistance = 50,
        farFogColor = { 0.622641503810883, 0.865229070186615, 1, 1 },
        farFogDistance = 150,
        enableLocalHeightFog = 0,
        localHeightFogStart = 0,
        localHeightFogEnd = 1,
        localHeightFogColor = { 0.274118900299072, 0.464990794658661, 0.518867909908295, 0 }
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.495999991893768 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/sky_pldl_002_d",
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
        intensity = 0.300000011920929,
        bExposure = false,
        scatter = 0.899999976158142,
        clamp = 0,
        highQualityFiltering = false,
        dirtIntensity = 0
    }
}
return Enviroment_124
