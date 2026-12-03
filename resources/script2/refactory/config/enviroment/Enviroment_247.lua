-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_247.txt

local Enviroment_247 = {
    global = {
        sunDir = { 0.119043037295341, -0.251099944114685, -0.960613012313843, 0 },
        sunColor = { 0.924528300762177, 0.85829097032547, 0.383766442537308, 1 }
    },
    fog = {
        fog = true,
        fogColor = { 0.159238085150719, 0.879999995231628, 0.691428542137146, 1 },
        fogMode = 1,
        fogStartDistance = 10,
        fogEndDistance = 120,
        globalFogTuner = 0,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = 0,
        heightFogEnd = 350,
        scatteringDensity = 0.140000000596046,
        scatteringFalloff = 4,
        scatteringExponent = 21.3999996185303,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 0.115700013935566, 0.50520271062851, 0.649999976158142, 1 },
        nearFogDistance = 30,
        farFogColor = { 0.159238085150719, 0.879999995231628, 0.691428542137146, 1 },
        farFogDistance = 160,
        enableLocalHeightFog = 1,
        localHeightFogStart = -8,
        localHeightFogEnd = -0.75,
        localHeightFogColor = { 0, 0.924778699874878, 1, 1 }
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.495999991893768 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/sky_Guild_baseneo_d",
        tint = { 1, 1, 1, 1 },
        rotation = 124,
        exposure = 2.20000004768372,
        finite = true,
        sunsize = 0,
        applyFog = true
    },
    bloom = {
        index = 0,
        version = 1,
        threshold = 0.75,
        intensity = 1.20000004768372,
        bExposure = false,
        scatter = 0.899999976158142,
        clamp = 0,
        highQualityFiltering = false,
        dirtIntensity = 0
    }
}
return Enviroment_247
