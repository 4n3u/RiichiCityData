
local M = class()
local TimerTable = require "Common/TimerTable"

function M:ctor(go,config,uiResLoaderCmptCache,parent)
    self.parent = parent
    self.config = config
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.trans_parent = go.transform.parent
    self.go = go
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.timerTable = TimerTable.new()
    self.count_down_timer = nil
    self.role_eles = {}
    self.can_ctrl = false
    self.is_playing_in_top = false
    self.trigger_info = {}
    LocalizationUtil.UpdateFont(self.go,self.elemsBinder)
end

--- virtual start ---
function M:Init()
end

function M:OnInitEvent()
end

function M:UnInitEvent()

end

function M:OnEnable()
end

function M:OnDisable()
end

function M:AimationDone()
end
--- virtual end ---

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    for k,v in pairs(elemsBinder.roles or {}) do
        local ele = CommonHelper.GetUIElemBinder(v)
        local role_id = self.config.roles[k]
        table.insert(self.role_eles,ele)
        UITools.RemoveSelfClickHandle(self,ele.watchBtn)
        UITools.AddSelfClickHandle(self,ele.watchBtn,self.OnClickWatch,role_id)
    end

    --点击角色
    for idx, go in pairs(elemsBinder.triggers or {}) do
        log("XXXX----->>>>")
        local voice = self.config.triggers[idx]
        local role_id = self.config.roles[idx]
        UITools.AddSelfClickHandle(self,go,self.OnTriggerRole,idx,role_id,voice)
    end
    --点击角色
    for idx, go in pairs(elemsBinder.triggers2 or {}) do
        log("XXXX----->>>>")
        local voice = self.config.triggers[idx]
        local role_id = self.config.roles[idx]
        UITools.AddSelfClickHandle(self,go,self.OnTriggerRole,idx,role_id,voice)
    end

    self:OnInitEvent()
end

function M:SetActive(flag)
    if flag then
        GameHelper.PlayPoolDefaultBGM()
    else
        local elemsBinder = self.elemsBinder
        if elemsBinder.rootAnim then
            elemsBinder.rootAnim:Update(9)
        end
    end
    self.go:SetActive(flag)
    if flag then
        self:OnEnable()
    else
        self:OnDisable()
    end
end

function M:GetCustomBgm()
    local bgm = self.config.bgm
    if bgm and bgm ~= "" then
        return bgm
    end
    return nil
end

function M:SetCanCtrl(can_ctrl)
    self.can_ctrl = can_ctrl
end

function M:PlayAnimation()
    local elemsBinder = self.elemsBinder
    if elemsBinder.rootAnim then
        local cfg = self.config
        local anim_name = cfg.display_animation
        elemsBinder.rootAnim:Play(anim_name)
        if cfg.display_audio and cfg.display_audio ~= "" then
            SoundManager.Play("bupomixiao_video_bgm",SoundType.UIBg)
        end
        csharp.PlayerPrefs.SetInt(cfg.cache_key,1)
        if cfg.in_top == 1 then
            local free_root = self.parent:GetFreeContainer()
            self.go.transform.parent = free_root
            self.is_playing_in_top = true
            if elemsBinder.bg then
                elemsBinder.bg.raycastTarget = true
            end
            self:StopCountDownTimer()
            self.count_down_timer = self.timerTable:Append(function ()
                local origin_root = self.parent:GetOriginContainer()
                self.go.transform.parent = origin_root
                if elemsBinder.bg then
                    elemsBinder.bg.raycastTarget = false
                end
                self.is_playing_in_top = false
                self:AimationDone()
            end,cfg.animation_time,1)
        end
    end
end

function M:GetIsPlayingInTop()
    return self.is_playing_in_top
end

function M:OnClickWatch(go,role_id)
    self.parent:OnClickWatch(go,role_id,0)
end

function M:UnTriggerRole()
    self.trigger_info = {}
    SoundManager.StopAudioByType(SoundType.Voice)
end

function M:OnTriggerRole(go,idx,roleId,sound_id)

    log("XXXX---2 role is is %s",roleId)
    local cur_time = Time.realtimeSinceStartup
    local aim = nil
    for k,v in pairs(self.trigger_info or {}) do
        if k == roleId then
            aim = v
        else
            v.play_end_time = 0
        end
    end

    log("aim is %s",TableUtil.ToString(aim))

    if aim then
        if cur_time < aim.play_end_time then
            return
        end
    end
    log("aim is 2 %s",TableUtil.ToString(aim))

    SoundManager.StopAudioByType(SoundType.Voice)
    local len =  SoundManager.PlayWithRole(roleId,0,0, sound_id, SoundType.Voice)
    aim = {
        len = len,
        play_end_time = cur_time + len, 
    }
    self.trigger_info[roleId] = aim
end

function M:GetCfg()
    return self.config
end

function M:StopCountDownTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:Close()
    self:UnInitEvent();
end

function M:Destroy()
    self:StopCountDownTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    SoundManager.StopAudioByType(SoundType.Voice)
end

function M:UpdateLanguage()
    for k,ele in ipairs(self.role_eles or {}) do
        local role_id =self.config.roles[k]
        local isEnglish = LocalizationUtil.GetLanguage() == LanguageType.English
        local isKorean = LocalizationUtil.GetLanguage() == LanguageType.Korean
        local str = (isEnglish or isKorean) and "CV: %s" or "CV：%s"
        ele.cvName.text = string.format(str,i18NStr["role_cv_name_"..role_id])
        ele.roleName.text = i18NStr["role_name_"..role_id]
    end
    LocalizationUtil.UpdateUILanguage(self.elemsBinder)
end

return M