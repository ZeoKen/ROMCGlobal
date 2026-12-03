-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_173.txt

local Enviroment_173 = {
    global = { sunDir = { 0, 0, 1, 0 }, sunColor = { 1, 1, 1, 1 } },
    lighting = {
        ambientMode = 0,
        ambientLight = { 1, 1, 1, 1 },
        ambientIntensity = 0,
        defaultReflectionMode = 0,
        defaultReflectionResolution = 0,
        reflectionBounces = 1,
        reflectionIntensity = 0
    },
    fog = {
        fog = true,
        fogColor = { 0.483901768922806, 0.670588254928589, 0.363458842039108, 1 },
        fogMode = 1,
        fogStartDistance = 5,
        fogEndDistance = 95,
        globalFogTuner = 0.100000001490116,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = 10,
        heightFogEnd = 150,
        scatteringDensity = 0,
        scatteringFalloff = 1,
        scatteringExponent = 4,
        heightFogMinOpacity = 0,
        radiusFogFactor = 1,
        nearFogColor = { 0.0983176678419113, 0.537254929542542, 0.319570600986481, 1 },
        nearFogDistance = 10,
        farFogColor = { 0.483901768922806, 0.670588254928589, 0.363458842039108, 1 },
        farFogDistance = 130,
        enableLocalHeightFog = 0,
        localHeightFogStart = 20,
        localHeightFogEnd = 5,
        localHeightFogColor = { 0.222362190485001, 0.27358490228653, 0.218093618750572, 1 }
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0 },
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
return Enviroment_173
