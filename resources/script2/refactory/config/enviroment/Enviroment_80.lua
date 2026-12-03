-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_80.txt

local Enviroment_80 = {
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
        fogColor = { 0.481132090091705, 0.855870068073273, 1, 1 },
        fogMode = 1,
        fogStartDistance = 20,
        fogEndDistance = 400,
        globalFogTuner = 0.0199999995529652,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = 50,
        heightFogEnd = 220
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/pronteraneo_d_sky",
        tint = { 1, 1, 1, 1 },
        rotation = 0,
        exposure = 1,
        finite = true
    },
    lightmap = { mode = 0, color = { 1, 1, 1, 1 }, duration = 3 }
}
return Enviroment_80
