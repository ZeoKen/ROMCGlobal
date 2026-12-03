-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_81.txt

local Enviroment_81 = {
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
        fogColor = { 0.290850847959518, 0.457794189453125, 0.811320781707764, 1 },
        fogMode = 1,
        fogStartDistance = 25,
        fogEndDistance = 550,
        globalFogTuner = 0.0219999998807907,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = -30,
        heightFogEnd = 220
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.495999991893768 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/pronteraneo_n_sky",
        tint = { 1, 1, 1, 1 },
        rotation = 0,
        exposure = 1.41999995708466,
        finite = true
    },
    lightmap = {
        mode = 1,
        color = { 0.436276197433472, 0.569356620311737, 0.811320722103119, 1 },
        duration = 3
    }
}
return Enviroment_81
