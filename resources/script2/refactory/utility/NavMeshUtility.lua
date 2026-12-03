-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Utility/NavMeshUtility.txt

NavMeshUtility = class("NavMeshUtility")
local NavMesh_DefaultSampleRange = 1
local NavMesh_DefaultRacastDistance = 100

function NavMeshUtility.Sample(p, range)
    local newP = p:Clone()
    return NavMeshUtility.SelfSample(newP, range)
end

function NavMeshUtility.SelfSample(p, range)
    return NavMeshUtility.Better_Sample(p, p, range)
end

function NavMeshUtility.Better_Sample(p, newP, range)
    local ret = false
    if nil == range then
        range = NavMesh_DefaultSampleRange
    end
    local SamplePositionWithRange, SamplePositionWithRange2, SamplePositionWithRange3, SamplePositionWithRange4 = NavMeshUtils.SamplePositionWithRange(p,
        range)
    newP[3] = SamplePositionWithRange4
    newP[2] = SamplePositionWithRange3
    newP[1] = SamplePositionWithRange2
    ret = SamplePositionWithRange
    return ret, newP
end

function NavMeshUtility.RaycastDirection(p, dir, distance)
    local newP = p:Clone()
    return NavMeshUtility.SelfRaycastDirection(newP, dir, distance)
end

function NavMeshUtility.SelfRaycastDirection(p, dir, distance)
    return NavMeshUtility.Better_RaycastDirection(p, p, dir, distance)
end

function NavMeshUtility.Better_RaycastDirection(p, newP, dir, distance)
    local ret = false
    if nil == distance then
        distance = NavMesh_DefaultRacastDistance
    end
    local RaycastDirection, RaycastDirection2, RaycastDirection3, RaycastDirection4 = NavMeshUtils.RaycastDirection(p,
        dir, distance)
    newP[3] = RaycastDirection4
    newP[2] = RaycastDirection3
    newP[1] = RaycastDirection2
    ret = RaycastDirection
    return ret, newP
end

function NavMeshUtility.SampleDirection(p, dir)
    local newP = p:Clone()
    return NavMeshUtility.SelfSampleDirection(newP, dir)
end

function NavMeshUtility.SelfSampleDirection(p, dir)
    return NavMeshUtility.Better_SampleDirection(p, p, dir)
end

function NavMeshUtility.Better_SampleDirection(p, newP, dir)
    local ret = false
    local SampleDirection, SampleDirection2, SampleDirection3, SampleDirection4 = NavMeshUtils.SampleDirection(p,
        dir)
    newP[3] = SampleDirection4
    newP[2] = SampleDirection3
    newP[1] = SampleDirection2
    ret = SampleDirection
    return ret, newP
end
