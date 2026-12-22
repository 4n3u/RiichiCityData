local CardPoolBase = require "UIView/Draw/CardPoolBase"
local M = class(CardPoolBase)

local draw_config = {
    [1] = {
        btn = "center_btn_model_1",
        name = "DRAW_AWAKENED_PREVIEW",
        go = "canvasGroup1",
        tag_name = nil,
        voice = "5002",
        skin = 0,
        role = 10035,
        aim = "RuYueLiShaRoot_base1"
    },
    [2] = {
        btn = "center_btn_model_2",
        name = "ROLE_Kisaragi_Awakened_tab",
        go = "canvasGroup2",
        tag_name = "AWAKEN",
        voice = "5003",
        skin = 1003501,
        role = 10035,
        aim = "RuYueLiShaRoot_base2"
    },
    [3] = {
        btn = "center_btn_model_3",
        name = "DRAW_DEFAULT_PREVIEW",
        go = "canvasGroup3",
        tag_name = "ROLE_Kisaragi_Awakened",
        voice = "5002_limbo",
        skin = 1003502,
        role = 10035,
        aim = "RuYueLiShaRoot_base3"
    }
}

function M:Init()
    self.cur_show_type = 1
    self.bef_go = nil
    self:RefreshDisplay()
end

function M:SetActive(flag)
    self.super.SetActive(self,flag)
    if flag then
        self:RefreshDisplay()
    end

end

function M:InitEvent()
    self.super.InitEvent(self)
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.changeBtn, self.OnClickChange)
end

function M:OnMyTriggerRole(go,idx,roleId,skinId,sound_id)
    
    local cur_time = Time.realtimeSinceStartup
    local aim = nil
    local find_way = skinId == 0 and roleId or skinId
    for k,v in pairs(self.trigger_info or {}) do
        if k == find_way then
            aim = v
        else
            v.play_end_time = 0
        end
    end

    if aim then
        if cur_time < aim.play_end_time then
            return
        end
    end
    SoundManager.StopAudioByType(SoundType.Voice)
    local len =  SoundManager.PlayWithRole(roleId,skinId,0, sound_id, SoundType.Voice)
    aim = {
        len = len,
        play_end_time = cur_time + len, 
    }
    self.trigger_info[find_way] = aim
end

function M:OnClickChange()
    self.cur_show_type = self.cur_show_type + 1
    if self.cur_show_type > 3 then
        self.cur_show_type = 1
    end
    local cfg = draw_config[self.cur_show_type]
    local voice = cfg.voice
    local skin = cfg.skin
    local role = cfg.role
    self:OnMyTriggerRole(nil,self.cur_show_type,role,skin,voice)
    self:RefreshDisplay()
end

function M:RefreshDisplay()
    local cfg = draw_config[self.cur_show_type]
    if cfg == nil then
        return
    end
    local elemsBinder = self.elemsBinder
    local aim_name = cfg.aim
    elemsBinder.changeName.text = i18NStr[cfg.name]
    elemsBinder.changeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RuYueLiSha",cfg.btn)
    if self.bef_go then
        self.bef_go:SetActive(false)
    end

    if cfg.tag_name then
        elemsBinder.tag:SetActive(true)
        elemsBinder.tagName.text = i18NStr[cfg.tag_name]
    else
        elemsBinder.tag:SetActive(false)
    end

    local is_play_ald = csharp.PlayerPrefs.GetInt(self.config.cache_key,0)
    if is_play_ald ~= 0 then
        FunctionUtil.SetKeepAnimatorStateOnDisable(elemsBinder.rootAnim,true)
        elemsBinder.rootAnim:Play("")
        elemsBinder.rootAnim:Play(aim_name)
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local elemsBinder = self.elemsBinder
    local cfg = draw_config[self.cur_show_type]
    if cfg then
        elemsBinder.changeName.text = i18NStr[cfg.name]
        if cfg.tag_name then
            elemsBinder.tag:SetActive(true)
            elemsBinder.tagName.text = i18NStr[cfg.tag_name]
        else
            elemsBinder.tag:SetActive(false)
        end
    end
end

return M