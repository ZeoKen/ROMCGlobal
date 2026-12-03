-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_130.txt

local Enviroment_130 = {
    global = {
        sunDir = { -0.672781884670258, -0.494738817214966, 0.550089240074158, 0 },
        sunColor = { 0.348433613777161, 0.579490303993225, 0.849056601524353, 1 }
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
        fogColor = { 0.209149181842804, 0.708649158477783, 0.886792421340942, 1 },
        fogMode = 1,
        fogStartDistance = 1,
        fogEndDistance = 80,
        globalFogTuner = 0,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = -120,
        heightFogEnd = 180,
        scatteringDensity = 0.959999978542328,
        scatteringFalloff = 4,
        scatteringExponent = 16.2000007629395,
        heightFogMinOpacity = 0.367000013589859,
        radiusFogFactor = 1,
        nearFogColor = { 0.547169804573059, 0.78309577703476, 1, 1 },
        nearFogDistance = 0,
        farFogColor = { 0.209149181842804, 0.708649158477783, 0.886792421340942, 1 },
        farFogDistance = 20,
        enableLocalHeightFog = 0,
        localHeightFogStart = 0,
        localHeightFogEnd = 1,
        localHeightFogColor = { 0, 0, 0, 0 }
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.495999991893768 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/skybox_room_dis",
        tint = { 1, 1, 1, 1 },
        rotation = 42,
        exposure = 1,
        finite = true,
        sunsize = 0,
        applyFog = false
    }
}
return Enviroment_130
