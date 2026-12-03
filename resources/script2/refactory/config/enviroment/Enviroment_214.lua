-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_214.txt

local Enviroment_214 = {
    global = {
        sunDir = { -0.751887559890747, -0.2079117000103, 0.625649929046631, 0 },
        sunColor = { 0.486274540424347, 0.662745118141174, 0.81960791349411, 1 }
    },
    fog = {
        fog = true,
        fogColor = { 0.0901960805058479, 0.223529428243637, 0.423529446125031, 1 },
        fogMode = 1,
        fogStartDistance = 0,
        fogEndDistance = 50,
        globalFogTuner = 0,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = 0,
        heightFogEnd = 312,
        scatteringDensity = 0,
        scatteringFalloff = 4,
        scatteringExponent = 0,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 0.0823529437184334, 0.156862750649452, 0.274509817361832, 1 },
        nearFogDistance = 20,
        farFogColor = { 0.0901960805058479, 0.223529428243637, 0.423529446125031, 1 },
        farFogDistance = 60,
        enableLocalHeightFog = 1,
        localHeightFogStart = -5,
        localHeightFogEnd = 0.5,
        localHeightFogColor = { 0.22641509771347, 0.0961196199059486, 0.148978531360626, 0 }
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.495999991893768 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/surface_pronteraneo_znq_sky",
        tint = { 0.52549022436142, 0.615686297416687, 0.764705955982208, 1 },
        rotation = 124,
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
return Enviroment_214
