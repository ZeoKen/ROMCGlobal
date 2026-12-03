-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_208.txt

local Enviroment_208 = {
    global = {
        sunDir = { -0.631855368614197, -0.342020153999329, -0.695543706417084, 0 },
        sunColor = { 1, 0.820754706859589, 0.907718181610107, 1 }
    },
    fog = {
        fog = true,
        fogColor = { 0.990000009536743, 0.791999995708466, 0.841499984264374, 1 },
        fogMode = 1,
        fogStartDistance = 10,
        fogEndDistance = 100,
        globalFogTuner = 0.0500000007450581,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = -20,
        heightFogEnd = 100,
        scatteringDensity = 0.930000007152557,
        scatteringFalloff = 4,
        scatteringExponent = 8,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 0.952830195426941, 0.489590704441071, 0.0629227310419083, 1 },
        nearFogDistance = 20,
        farFogColor = { 0.990000009536743, 0.791999995708466, 0.841499984264374, 1 },
        farFogDistance = 160,
        enableLocalHeightFog = 0,
        localHeightFogStart = 0,
        localHeightFogEnd = 1,
        localHeightFogColor = { 0, 0, 0, 0 }
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.495999991893768 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/sky_teamvs2_001_d",
        tint = { 1, 1, 1, 1 },
        rotation = 0,
        exposure = 1,
        finite = true,
        sunsize = 0,
        applyFog = true
    }
}
return Enviroment_208
