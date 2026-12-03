-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Overseas/SetViewServiceNOENPage.txt

SetViewServiceNOENPage = class("SetViewServiceNOENPage", SetViewServiceWWPage)

function SetViewServiceNOENPage:OpenServiceTermsURL()
    Application.OpenURL("https://classicglobal.ragnaroketernallove.com/en/terms-of-service")
end

function SetViewServiceNOENPage:OpenPrivacyPolicyURL()
    Application.OpenURL("https://classicglobal.ragnaroketernallove.com/en/privacy-policy")
end
