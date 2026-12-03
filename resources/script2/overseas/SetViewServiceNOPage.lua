-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Overseas/SetViewServiceNOPage.txt

SetViewServiceNOPage = class("SetViewServiceNOPage", SetViewServiceWWPage)

function SetViewServiceNOPage:OpenServiceTermsURL()
    Application.OpenURL("https://classic.ragnaroketernallove.com/en/terms-of-service")
end

function SetViewServiceNOPage:OpenPrivacyPolicyURL()
    Application.OpenURL("https://classic.ragnaroketernallove.com/en/privacy-policy")
end
