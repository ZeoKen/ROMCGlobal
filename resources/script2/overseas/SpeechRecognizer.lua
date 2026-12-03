-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Overseas/SpeechRecognizer.txt

autoImport("MicrophoneManipulate")

function FindFunctionTable(ud, k)
    local t = ud
    repeat
        local fun = rawget(t, k)
        if fun then
            return t
        end
        t = rawget(t, "__parent")
    until t == nil
    return nil
end

function RedefineExternalSpeech(t)
    local mett = getmetatable(t)

    local function InitRecognizer(name)

    end

    local ft = FindFunctionTable(mett, "InitRecognizer")
    rawset(ft, "InitRecognizer", InitRecognizer)

    local function StartRecognizer()
        if MicrophoneManipulate.CanSpeech() then
            UIManagerProxy.Instance.microphoneManipulate:StartRecord()
            return
        else
            return
        end
    end

    ft = FindFunctionTable(mett, "StartRecognizer")
    rawset(ft, "StartRecognizer", StartRecognizer)

    local function StopRecognizer()
        if MicrophoneManipulate.CanSpeech() then
            UIManagerProxy.Instance.microphoneManipulate:StopRecord()
            return
        else
            return
        end
    end

    ft = FindFunctionTable(mett, "StopRecognizer")
    rawset(ft, "StopRecognizer", StopRecognizer)
end

function RedefineSpeechRecognizer(t)
    if MicrophoneManipulate.CanSpeech() then
        local mett = getmetatable(t)

        local function GetAudio(self, url, action)
            if url == nil or action == nil then
                return
            end
            local urlAbsolute = "file://" .. FileDirectoryHandler.GetAbsolutePath(url)
            self:CallGetWWW(urlAbsolute,
                function(www)
                    if www == nil then
                        return
                    end
                    if www.error ~= nil and 0 < #www.error then
                        Debug.Log(www.error)
                    end
                    local clip = UIManagerProxy.Instance.microphoneManipulate:GetRecord(www.bytes)
                    action(clip)
                end)
        end

        local ft = FindFunctionTable(mett, "GetAudio")
        rawset(ft, "GetAudio", GetAudio)
        return
    else
        return
    end
end
