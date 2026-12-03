-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_85.txt

local Enviroment_85 = {
    global = {
        sunDir = { -0.535117208957672, -0.087155744433403, 0.840269863605499, 0 },
        sunColor = { 1, 0.576470613479614, 0.321568638086319, 1 }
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
        fogColor = { 0.389907360076904, 0.374866485595703, 0.735849022865295, 1 },
        fogMode = 1,
        fogStartDistance = 10,
        fogEndDistance = 160,
        globalFogTuner = 0,
        heightFogMode = 1,
        heightFogCutoff = 0.00000999999974737875,
        heightFogStart = -30,
        heightFogEnd = 260,
        scatteringDensity = 0.720000028610229,
        scatteringFalloff = 1,
        scatteringExponent = 10.1999998092651,
        heightFogMinOpacity = 0.104999996721745,
        radiusFogFactor = 1,
        nearFogColor = { 0.391476005315781, 0.376913487911224, 0.72641509771347, 1 },
        nearFogDistance = 140,
        farFogColor = { 0.389907360076904, 0.374866485595703, 0.735849022865295, 1 },
        farFogDistance = 160
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0.495999991893768 },
    customskybox = {
        texPath = "Enviroment/CustomSkyboxes/sky_comodo_001_d",
        tint = { 1, 1, 1, 1 },
        rotation = 165,
        exposure = 1,
        finite = true,
        sunsize = 0
    },
    bloom = { index = 1 }
}
return Enviroment_85
