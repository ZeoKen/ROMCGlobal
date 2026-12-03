-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_51.txt

local Enviroment_51 = {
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
        fogColor = { 0.442496240139008, 0.252703279256821, 0.838235259056091, 1 },
        fogMode = 1,
        fogStartDistance = 30,
        fogEndDistance = 130
    },
    flare = { flareFadeSpeed = 1, flareStrength = 0 },
    skybox = {
        type = 3,
        atmoshpereThickness = 0.5,
        skyTint = { 0.753565192222595, 0.168955445289612, 0.919117629528046, 0 },
        ground = { 0.0472534671425819, 0.0733414217829704, 0.338235318660736, 0 },
        exposure = 2.4300000667572,
        cubemap = "Enviroment/skyclouds/sky_niflhem_tiankonghe_b",
        cubemapRotation = 306,
        cubemapTint = { 1, 1, 1, 0.503000020980835 }
    },
    lightmap = {
        mode = 1,
        color = { 0.601220667362213, 0.446244210004807, 0.867924511432648, 1 },
        duration = 3
    },
    bloom = { index = 1 }
}
return Enviroment_51
