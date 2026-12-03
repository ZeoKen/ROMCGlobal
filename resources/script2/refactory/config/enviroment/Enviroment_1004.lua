-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_1004.txt

local Enviroment_1004 = {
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
        fogColor = { 0.61118870973587, 0.471075087785721, 0.745283007621765, 1 },
        fogMode = 1,
        fogStartDistance = 15,
        fogEndDistance = 260,
        globalFogTuner = 0,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = 20,
        heightFogEnd = 120
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/sky_exp_mountain_huanghun",
        tint = { 1, 1, 1, 1 },
        rotation = 0,
        exposure = 1,
        finite = true,
        sunsize = 0
    },
    lightmap = { mode = 0, color = { 1, 1, 1, 1 }, duration = 3 }
}
return Enviroment_1004
