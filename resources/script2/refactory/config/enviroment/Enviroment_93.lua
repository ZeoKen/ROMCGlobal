-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_93.txt

local Enviroment_93 = {
    global = {
        sunDir = { -0.633264780044556, -0.438371121883392, -0.637814104557037, 0 },
        sunColor = { 0.213688164949417, 0.773660778999329, 0.924528300762177, 1 }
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
        fogColor = { 0.0778746977448463, 0.228061079978943, 0.330188691616058, 1 },
        fogMode = 1,
        fogStartDistance = 15,
        fogEndDistance = 140,
        globalFogTuner = 0,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = -30,
        heightFogEnd = 200,
        scatteringDensity = 0.980000019073486,
        scatteringFalloff = 4,
        scatteringExponent = 4,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 0.199537202715874, 0.212894394993782, 0.358490586280823, 1 },
        nearFogDistance = 30,
        farFogColor = { 0.0778746977448463, 0.228061079978943, 0.330188691616058, 1 },
        farFogDistance = 100,
        enableLocalHeightFog = 0,
        localHeightFogStart = 0,
        localHeightFogEnd = 1,
        localHeightFogColor = { 0, 0, 0, 0 }
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.495999991893768 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/skybox_room_dis",
        tint = { 1, 1, 1, 1 },
        rotation = 44,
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
return Enviroment_93
