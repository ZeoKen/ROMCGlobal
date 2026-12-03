-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Util/json/rpcserver.txt

module("json.rpcserver")

function serve(luaClass, packReturn)
    cgilua.contentheader("text", "plain")
    require("cgilua")
    require("json")
    local postData = ""
    if not cgilua.servervariable("CONTENT_LENGTH") then
        cgilua.put("Please access JSON Request using HTTP POST Request")
        return 0
    end
    postData = cgi[1]
    local jsonRequest = json.decode(postData)
    local jsonResponse = {}
    jsonResponse.id = jsonRequest.id
    local method = luaClass[jsonRequest.method]
    if method then
        local callResult = { pcall(method, unpack(jsonRequest.params)) }
        if callResult[1] then
            table.remove(callResult, 1)
            if not packReturn or not (1 < table.getn(callResult)) then
                jsonResponse.result = unpack(callResult)
            else
                jsonResponse.result = callResult
            end
        else
            jsonResponse.error = callResult[2]
        end
    else
        jsonResponse.error = "Method " .. jsonRequest.method .. " does not exist at this server."
    end
    cgilua.contentheader("text", "plain")
    cgilua.put(json.encode(jsonResponse))
end
