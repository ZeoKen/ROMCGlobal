-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Adventure/AchievementSocialCell.txt

local baseCell = autoImport("BaseCell")
AchievementSocialCell = class("AchievementSocialCell", baseCell)

function AchievementSocialCell:Init()
    self:initView()
end

function AchievementSocialCell:initView()
    self.content = self.gameObject:GetComponent(UILabel)
end

function AchievementSocialCell:SetData(data)
    local text = ""
    if data.id ~= AdventureAchievementPage.SocialIDPair.max_team or not (0 < #data.value) then
        if data.id ~= AdventureAchievementPage.SocialIDPair.max_hand or not (0 < #data.value) then
            if data.id ~= AdventureAchievementPage.SocialIDPair.max_wheel or not (0 < #data.value) then
                if data.id ~= AdventureAchievementPage.SocialIDPair.max_chat
                    or not (0 < #data.value) then
                    if data.id ~= AdventureAchievementPage.SocialIDPair.max_music
                        or not (0 < #data.value) then
                        if data.id ~= AdventureAchievementPage.SocialIDPair.max_save
                            or not (0 < #data.value) then
                            if data.id == AdventureAchievementPage.SocialIDPair.max_besave
                                and 0 < #data.value then
                                text = string.format(ZhString.AdventureAchievePage_Max_besave,
                                    data.value[1])
                            end
                        else
                            text = string.format(ZhString.AdventureAchievePage_Max_save,
                                data.value[1])
                        end
                    else
                        text = string.format(ZhString.AdventureAchievePage_Max_music, data.value[1])
                    end
                else
                    text = string.format(ZhString.AdventureAchievePage_Max_chat, data.value[1])
                end
            else
                text = string.format(ZhString.AdventureAchievePage_Max_wheel, data.value[1])
            end
        else
            text = string.format(ZhString.AdventureAchievePage_Max_hand, data.value[1])
        end
    else
        for i = 1, #data.value do
            local single = data.value[i]
            if text == "" then
                text = single
            else
                text = text .. "、" .. single
            end
        end
        text = string.format(ZhString.AdventureAchievePage_Max_team, text)
    end
    self.content.text = text
end
