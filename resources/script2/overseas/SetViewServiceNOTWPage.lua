-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Overseas/SetViewServiceNOTWPage.txt

SetViewServiceNOTWPage = class("SetViewServiceNOTWPage", SetViewServiceWWPage)

function SetViewServiceNOTWPage:OpenServiceTermsURL()
    Application.OpenURL("https://classic.ragnaroketernallove.com/zh/terms-of-service")
end

function SetViewServiceNOTWPage:OpenPrivacyPolicyURL()
    Application.OpenURL("https://classic.ragnaroketernallove.com/zh/privacy-policy")
end
