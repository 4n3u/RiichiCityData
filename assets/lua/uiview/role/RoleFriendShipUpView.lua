--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/6/28 10:20:39
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local AutoMsgBox = require "UIView/Common/AutoMsgBox"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.friendShipUpBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.friendShipUP)
    self.friendShipUPLvBinder = {};
    for k,v in pairs(self.friendShipUpBinder.lvList) do
        self.friendShipUPLvBinder[k] = CommonHelper.GetUIElemBinder(v)
    end
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.autoMsgBox = AutoMsgBox.new(self.uiElemsBinder.msgBg,self,240)
end

function M:OnShow(param)
    self.param = param
    self.isEyeBtnShow = true
    self.timerTable = TimerTable.new()
    local parent_trans = self.friendShipUpBinder.roleImg.transform.parent
    local rect = parent_trans:GetComponent("RectTransform")
    rect.anchoredPosition = Vector3:Set(418,0,0)
    self.returnClickHandler = param.returnClickHandler
    self.isPlayTween = true
    self.timerTable:Append(function ( ... )
        self.isPlayTween = false
    end,4.5,1);
    self:ShowFriendShipUpView(param.role_info,param.skin_id,param.model,param.lv,param.sound_id,param.isOath)
    self.uiElemsBinder.eyeBtn:SetActive(param.lv > 1 and not param.isOath)
    self:RefershGrowUpBtn()

end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.friendShipUpBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.friendShipUpBinder.takePhoto, self.OnClickTakePhoto)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.roleGrowBtn.gameObject, self.OnClickRoleGrowBtn)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closeAlert,self.OnCloseChargingTips)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mask,self.OnClosePanel)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.eyeBtn, self.OnClickEyeBtn)
    Event.AddSelfListener(self, InternalEvt.chargingRewardTips, self.OnShowChargingTips)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

--显示好感度提升
function M:ShowFriendShipUpView(role_info,skin_id,model,lv,sound_id,isOath)
    self.uiElemsBinder.friendShipUP:SetActive(true)
    local skin_id = skin_id and skin_id or 0
    local model = model and model or 0
    if sound_id == nil then
        sound_id = self:GetRolePlaySound(lv)
    end
    self.role_info = role_info
    self.friendShipUpBinder.roleImg.gameObject:SetActive(true)
    UIHelper.LoadRoleImg(self.role_info.roleID, skin_id,model, self.uiResLoaderCmptCache, self.friendShipUpBinder.roleImg, EnumDefine.ShowRolePanel.Role)
    local role_cfg = Configuration.role_config[self.role_info.roleID]
    self.isDisable = role_cfg.isOpenArchives == 0
    self.friendShipUpBinder.roleName.text = self.playerModel:GetRoleRealName(self.role_info, skin_id)
    self.friendShipUpBinder.roleCV.text = string.format("CV: %s", i18NStr["role_cv_name_" .. role_cfg.id])
    self.cur_up_level = lv;
    local showHeartNum,heartSoundStr
    if isOath then
        self.friendShipUpBinder.titleImg.sprite = LocalizationUtil.GetLanSprite("chess_pic_pledge", "RoleNewCharging", self.uiResLoaderCmptCache)
        showHeartNum = 2
        heartSoundStr = "role_charging_oathheartfill"
    else
        self.friendShipUpBinder.titleImg.sprite = LocalizationUtil.GetLanSprite("chess_pic_intimacy_promote", "RoleNewCharging", self.uiResLoaderCmptCache)
        showHeartNum = 5
        heartSoundStr = "role_charging_up"
    end
    self.friendShipUpBinder.titleImg:SetNativeSize()
    SoundManager.Play("role_charging_scene", SoundType.UI)
    self.timerTable:Append(function ( ... )
        SoundManager.Play(heartSoundStr, SoundType.UIBg)
    end,1,1);
    for i=1,5 do
        local binder = self.friendShipUPLvBinder[i]
        binder.heartGo:SetActive(i <= showHeartNum)
    end
    for k,v in pairs(self.friendShipUPLvBinder) do
        if isOath then
            v.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewCharging", "chess_develop_pledge_1")
            v.fillImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewCharging", "chess_develop_pledge_0")
        else
            v.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewCharging", "chess_develop_intimacy_1")
            v.fillImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewCharging", "chess_develop_intimacy_0")
        end
        v.fill:SetActive(false)
        v.lv.color = Color.New(255/255, 111/255, 148/255)
        if k > lv then

        else
            if self.cur_up_level == k then
                self.timerTable:Append(function ( ... )
                    v.fill:SetActive(true)
                    v.fillAnimator:Play("Lv_UP-Fill",0,0)
                    v.lv.color = Color.New(255/255, 255/255, 255/255)
                    SoundManager.Play("role_charging_heartfill", SoundType.UI)
                end,1.8,1);
                if lv > 1 and not isOath then
                    self.timerTable:Append(function ( ... )
                        local play_sound_t = self:OnPlayRoleSound(self.role_info.roleID,skin_id,model,sound_id,nil,nil,self.friendShipUpBinder)
                    end,2.4,1);
                end
            else
                v.fill:SetActive(true)
                v.lv.color = Color.New(255/255, 255/255, 255/255)
            end
        end
        v.lv.text = "Lv."..k
    end
end

function M:OnPlayRoleSound(roleID,skin_id,model, sound_id, on_play_end,isPre,binder)
    local uiElemsBinder = binder;--self.friendShipUpBinder
    SoundManager.StopAudioByType(SoundType.RoleAuto)
    local len = SoundManager.PlayWithRole(roleID,skin_id,model, sound_id, SoundType.RoleAuto,isPre)
    if len ~= nil then
        uiElemsBinder.chatMsgRoot:SetActive(true)
        local msg_content = i18NStr["sound_content_" .. sound_id]
        if msg_content == nil then
            --需要根据角色区分
            local str = CommonHelper.GetSoundContentName(roleID,skin_id,model,sound_id)
            msg_content = i18NStr[str]
        end
        if len < 2 then
            len = 2
        end
        if msg_content ~= nil then
            self.autoMsgBox:SetContent(msg_content)
        else
            self.autoMsgBox:SetContent("")
        end
        --[[if self.play_sound_timer ~= nil then
            self.play_sound_timer:Stop()
        end
        self.play_sound_timer = self.timerTable:Append(function()
            self.play_sound_timer = nil
            uiElemsBinder.chatMsgRoot:SetActive(false)
            if on_play_end ~= nil then
                on_play_end()
            end
        end, len, 1)]]
    end

    return len
end

function M:OnClickEyeBtn()
    if self.isEyeBtnShow then
        self.isEyeBtnShow = false
    else
        self.isEyeBtnShow = true
    end
    self:RefershEyeBtn()
end


function M:RefershEyeBtn()
    self.friendShipUpBinder.chatMsgRoot:SetActive(self.isEyeBtnShow)
    self.uiElemsBinder.msgBg:SetActive(self.isEyeBtnShow)
    self.uiElemsBinder.eyeBtnAnimator:Play(self.isEyeBtnShow and "eyeBtn_Show" or "eyeBtn_Hide",0,0)
end


function M:OnCloseChargingTips( ... )
    self:OnClosePanel()
end

function M:OnClosePanel()
    if self.play_sound_timer then
        self.play_sound_timer:Stop()
        self.play_sound_timer = nil
    end
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.returnClickHandler then
        self.returnClickHandler()
        self.returnClickHandler = nil
    end
    self:Close()
end

function M:RefershGrowUpBtn()
    if self.param.isMatchUp then
        self.uiElemsBinder.roleGrowBtn.gameObject:SetActive(true)
        local role_info = self.param.role_info
        local cur_level,need_exp,remain_exp = self.playerModel:GetFeelLvData(role_info.cultivateStatus,role_info.FeelValue or role_info.feelValue,role_info.oathValue)
        if role_info.cultivateStatus <= EnumDefine.CultivateStatus.AbleCultivate then
            self.uiElemsBinder.roleGrowBtn.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNew", "chess_icon_bred_0")
            self.uiElemsBinder.roleGrowLv.text = "Lv."..cur_level
        elseif role_info.cultivateStatus <= EnumDefine.CultivateStatus.AbleAwaken then
            self.uiElemsBinder.roleGrowBtn.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNew", "chess_icon_bred_1")
            self.uiElemsBinder.roleGrowLv.text = ""
        elseif role_info.cultivateStatus <= EnumDefine.CultivateStatus.FinishedOath then
            self.uiElemsBinder.roleGrowBtn.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNew", "chess_icon_bred_2")
            self.uiElemsBinder.roleGrowLv.text = "Lv."..cur_level
        end
        self.playerModel:getRoleInfo(role_info.roleID)
    else
        self.uiElemsBinder.roleGrowBtn.gameObject:SetActive(false)
    end
end

function M:OnClickRoleGrowBtn()
    UIHelper.ShowView(UIViewDef.RoleCharging,self.param.role_info.roleID,self.param.skin_id,self.param.model)
    self:OnClosePanel()
end

function M:OnClickTakePhoto( ... )
    CommonHelper.CaptureScreenshot()
end

function M:OnClickClose( ... )
    if self.isPlayTween then
        return
    end
    self.uiElemsBinder.friendShipUP:SetActive(false)
    SoundManager.StopAudioByType(SoundType.RoleAuto)
    local type = self.role_info.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken and 3 or 1
    self:OnShowChargingTips(type)
end

function M:GetRolePlaySound(cur_level)
    local is_play_sound = false
    local up_level_sound = false
    local sound_id = 0
    local charging_config = Configuration.charging_config
    --优先播放等级解锁音效
    if cur_level ~= nil then
        local cur_cfg_item = charging_config[cur_level]
        if cur_cfg_item.sound ~= nil and cur_cfg_item.sound ~= "" then
            sound_id = cur_cfg_item.sound
            is_play_sound = true
            up_level_sound = true
        end
    end
    return sound_id
end

function M:OnShowChargingTips(_type)
    if _type ~= 3 and self.cur_up_level ~= nil and self.cur_up_level <= 1 and _type == 1 then
        self:OnClosePanel()
        return
    end
    self.uiElemsBinder.unlockAlert:SetActive(true)
    if _type == 1 then
        local config = Configuration.charging_config[self.cur_up_level]
        local desc = "";
        if self.isDisable then
            desc = desc..(i18NStr[config.reward_list[1]] or "")
        else
            for k,v in pairs(config.reward_list) do
                desc = desc..i18NStr[v].."\n"
            end
        end
        self.uiElemsBinder.alertDesc.text = desc
    elseif _type == 3 then
        if self.cur_up_level == 1 then
            self.uiElemsBinder.alertDesc.text = i18NStr.CHARACTER_BOND_REWARDS_AVATAR
        elseif self.cur_up_level == 2 then
            self.uiElemsBinder.alertDesc.text =  i18NStr.CHARACTER_BOND_REWARDS_TITLE
        end
    else
        if self.isDisable then
            self.uiElemsBinder.alertDesc.text = i18NStr.CHARACTER_BOND_REWARDS_WAKE
        else
            self.uiElemsBinder.alertDesc.text = i18NStr.CHARACTER_BOND_REWARDS_WAKE_ARCHIVE
        end
    end
    SoundManager.Play("role_charging_unlocktips", SoundType.UI)
end

return M
