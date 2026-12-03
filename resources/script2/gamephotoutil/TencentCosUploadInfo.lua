-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/GamePhotoUtil/TencentCosUploadInfo.txt

TencentCosUploadInfo = {}
local authorizationFields = {
    "url", "key", "q-sign-algorithm", "q-ak", "q-key-time", "q-signature"
}
local authorizationFieldSet = {}
for index = 1, #authorizationFields do
    authorizationFieldSet[ authorizationFields[index] ] = true
end
local formFields = { "key", "policy", "q-sign-algorithm", "q-ak", "q-key-time", "q-signature" }
local approvedBuckets = { ["ro-test-1306372278"] = true, ["ro-xdcdn-1306372278"] = true }
local approvedRegion = "ap-shanghai"

local function IsCOSAuthorization(value)
    if type(value) ~= "string" then
        return false
    end
    local text = "&" .. value
    for index = 1, #authorizationFields do
        if string.find(text, "&" .. authorizationFields[index] .. "=", 1, true) then
            return true
        end
    end
    return false
end

function TencentCosUploadInfo.IsCOSUpload(params)
    if type(params) ~= "table" then
        return false
    end
    for index = 1, #params do
        local parameter = params[index]
        if not (type(parameter) ~= "table" or type(parameter.key) ~= "string") then
            if parameter.key == "authorization" and IsCOSAuthorization(parameter.value) then
                return true
            end
            if parameter.key == "provider" and parameter.value == "cos" then
                return true
            end
            if string.sub(parameter.key, 1, 7) == "q-sign-"
                or parameter.key == "q-signature"
                or parameter.key == "q-ak"
                or parameter.key == "q-key-time"
                or string.sub(parameter.key, 1, 6) == "x-cos-" then
                return true
            end
        end
    end
    return false
end

local function ParseAuthorization(authorization)
    local values = {}
    for segment in string.gmatch(authorization .. "&", "([^&]*)&") do
        local name, value = string.match(segment, "^([^=]+)=(.*)$")
        if not name or value == "" then
            return nil, "Invalid COS authorization"
        end
        if not authorizationFieldSet[name] then
            return nil, "Unsupported COS authorization field"
        end
        if values[name] ~= nil then
            return nil, "Duplicate COS authorization field"
        end
        values[name] = value
    end
    for index = 1, #authorizationFields do
        if not values[ authorizationFields[index] ] then
            return nil, "Missing COS signed form field"
        end
    end
    return values
end

function TencentCosUploadInfo.GetFormUploadInfo(params, isCosEnabled)
    if isCosEnabled ~= true then
        return nil, nil, "COS uploads are disabled for this environment"
    end
    if type(params) ~= "table" or #params == 0 then
        return nil, nil, "Missing COS upload parameters"
    end
    local policy, authorization = nil
    for index = 1, #params do
        local parameter = params[index]
        if type(parameter) ~= "table"
            or type(parameter.key) ~= "string"
            or type(parameter.value) ~= "string"
            or parameter.key == ""
            or parameter.value == ""
            or string.find(parameter.key, "[%c]")
            or string.find(parameter.value, "[%c]") then
            return nil, nil, "Invalid COS upload parameter"
        end
        if parameter.key == "policy" then
            if policy ~= nil then
                return nil, nil, "Duplicate COS upload parameter"
            end
            policy = parameter.value
        else
            if parameter.key ~= "authorization" then
                return nil, nil, "Unsupported COS upload parameter"
            end
            if authorization ~= nil then
                return nil, nil, "Duplicate COS upload parameter"
            end
            authorization = parameter.value
        end
    end
    if not policy or not authorization then
        return nil, nil, "Missing COS upload parameters"
    end
    local values, parseError = ParseAuthorization(authorization)
    if not values then
        return nil, nil, parseError
    end
    values.policy = policy
    local bucket, region = string.match(values.url,
        "^https://([a-z0-9][a-z0-9%-]*)%.cos%.([a-z0-9][a-z0-9%-]*)%.myqcloud%.com/$")
    if not bucket then
        return nil, nil, "Invalid COS upload endpoint"
    end
    if not approvedBuckets[bucket] or region ~= approvedRegion then
        return nil, nil, "Unapproved COS bucket or region"
    end
    if values["q-sign-algorithm"] ~= "sha1"
        or not string.match(values["q-signature"], "^[0-9a-f]+$")
        or #values["q-signature"] ~= 40 then
        return nil, nil, "Invalid COS form signature"
    end
    local startTime, endTime = string.match(values["q-key-time"], "^(%d+);(%d+)$")
    if not startTime or not endTime or tonumber(endTime) <= tonumber(startTime) then
        return nil, nil, "Invalid COS signature window"
    end
    local deviceTime = os.time()
    if deviceTime < tonumber(startTime) or tonumber(endTime) < deviceTime then
        local serverTimeMs = ServerTime and ServerTime.CurServerTime and ServerTime.CurServerTime()
        local serverTime = serverTimeMs and math.floor(serverTimeMs / 1000)
        LogUtility.Warning(string.format("COS signature window not covering device time: start=%s end=%s device=%s server=%s",
            startTime, endTime, tostring(deviceTime), tostring(serverTime)))
    end
    local policyBody, policyPadding = string.match(values.policy, "^([%w+/]*)(=*)$")
    if #values.policy % 4 ~= 0 or not policyBody or 2 < #policyPadding then
        return nil, nil, "Invalid COS upload policy"
    end
    if #policyPadding == 1 and #policyBody % 4 ~= 3 then
        return nil, nil, "Invalid COS upload policy"
    end
    if #policyPadding == 2 and #policyBody % 4 ~= 2 then
        return nil, nil, "Invalid COS upload policy"
    end
    if #policyPadding == 0 and #policyBody % 4 ~= 0 then
        return nil, nil, "Invalid COS upload policy"
    end
    if string.sub(values.key, 1, 1) == "/" or string.find(values.key, "://", 1, true) then
        return nil, nil, "Invalid COS object key"
    end
    for segment in string.gmatch(values.key, "[^/]+") do
        if segment == "." or segment == ".." then
            return nil, nil, "Invalid COS object key"
        end
    end
    local fields = {}
    for index = 1, #formFields do
        fields[#fields + 1] = formFields[index]
        fields[#fields + 1] = values[ formFields[index] ]
    end
    return values.url, fields
end
