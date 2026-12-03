-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Config/Enviroment/Enviroment_45.txt

local Enviroment_45 = {
    lighting = {
        ambientMode = 0,
        ambientLight = { 1, 0.627451002597809, 0.627451002597809, 1 },
        ambientIntensity = 1,
        defaultReflectionMode = 0,
        defaultReflectionResolution = 0,
        reflectionBounces = 1,
        reflectionIntensity = 0
    },
    fog = {
        fog = true,
        fogColor = { 0.403921574354172, 0.172549024224281, 0.172549024224281, 1 },
        fogMode = 1,
        fogStartDistance = 20,
        fogEndDistance = 60
    },
    skybox = {
        type = 3,
        atmoshpereThickness = 3,
        skyTint = { 0.102941155433655, 0.888640999794006, 1, 0 },
        ground = { 0, 0.116632878780365, 0.676470577716827, 0 },
        exposure = 2,
        cubemap = "Enviroment/skycloud/new_sky_1",
        cubemapRotation = 319,
        cubemapTint = { 0.816531419754028, 0.801470577716827, 1, 1 }
    },
    bloom = { index = 0 }
}
return Enviroment_45
