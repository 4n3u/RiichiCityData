--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/20 11:33:21
    Comment: 角色觉醒展示展示界面
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local AutoMsgBox = require "UIView/Common/AutoMsgBox"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.autoMsgBox = AutoMsgBox.new(self.uiElemsBinder.msgBg,self,250)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.call_back = nil
end

---model 形态，某些皮肤才有意义，比如吸血鬼
function M:OnShow(role_id,remark,skin_id,model,call_back)

    GameHelper.PauseHallBGM()
    SoundManager.Play("role_charging_awakeAnimator", SoundType.UIBg)
    self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    local role_cfg = Configuration.role_config[role_id]
    if role_cfg == nil then
        logError("role_cfg is nil role_id %s", role_id)
        return
    end
    self.role_cfg = role_cfg
    self.role_id = role_id
    self.skin_id = skin_id
    self.model = model
    self.call_back = call_back

    ---@type UnityEngine.Animator
    local stage1RootAnimator = uiElemsBinder.stage1RootAnimator
    stage1RootAnimator.runtimeAnimatorController = skin_id == 1004102 and uiElemsBinder.stage1RootExController or uiElemsBinder.stage1RootController

    UIHelper.LoadRoleImg(role_id, skin_id,model,self.uiResLoaderCmptCache, uiElemsBinder.awakeRoleImg, EnumDefine.ShowRolePanel.ShowRole)
    if skin_id == 1002403 then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local set_skin_id = playerModel:GetRecentlyWearSkin(EnumDefine.SpecialRole.LongGirl)
        UIHelper.LoadRoleImg(role_id, set_skin_id,0,self.uiResLoaderCmptCache, uiElemsBinder.preRoleImg, EnumDefine.ShowRolePanel.ShowRole)
   
    elseif skin_id == 1003502 then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local set_skin_id = playerModel:GetRecentlyWearSkin(EnumDefine.SpecialRole.RuYueLiSha)
        UIHelper.LoadRoleImg(role_id, set_skin_id,0,self.uiResLoaderCmptCache, uiElemsBinder.preRoleImg, EnumDefine.ShowRolePanel.ShowRole)
   
    elseif skin_id == 1001602  then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local set_skin_id = playerModel:GetRecentlyWearSkin(EnumDefine.SpecialRole.EnomiyaMio)
        UIHelper.LoadRoleImg(role_id, set_skin_id,0,self.uiResLoaderCmptCache, uiElemsBinder.preRoleImg, EnumDefine.ShowRolePanel.ShowRole)
    elseif skin_id == 1004102  then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local set_skin_id = playerModel:GetRecentlyWearSkin(EnumDefine.SpecialRole.Gemini)
        UIHelper.LoadRoleImg(role_id, set_skin_id,0,self.uiResLoaderCmptCache, uiElemsBinder.preRoleImg, EnumDefine.ShowRolePanel.ShowRole)
    elseif role_id == 10012 then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local set_skin_id = playerModel:GetRecentlyWearSkin(EnumDefine.SpecialRole.AURORA)
        UIHelper.LoadRoleImg(role_id, set_skin_id,0,self.uiResLoaderCmptCache, uiElemsBinder.preRoleImg, EnumDefine.ShowRolePanel.ShowRole)
    elseif skin_id == 1004802 then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local set_skin_id = playerModel:GetRecentlyWearSkin(EnumDefine.SpecialRole.WeiLe)
        UIHelper.LoadRoleImg(role_id, set_skin_id,0,self.uiResLoaderCmptCache, uiElemsBinder.preRoleImg, EnumDefine.ShowRolePanel.ShowRole)
    elseif skin_id == 1006602 then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local set_skin_id = playerModel:GetRecentlyWearSkin(EnumDefine.SpecialRole.LuoQiYa)
        UIHelper.LoadRoleImg(role_id, set_skin_id,0,self.uiResLoaderCmptCache, uiElemsBinder.preRoleImg, EnumDefine.ShowRolePanel.ShowRole)
    elseif skin_id == 1005702 then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local set_skin_id = playerModel:GetRecentlyWearSkin(EnumDefine.SpecialRole.MiXiao)
        UIHelper.LoadRoleImg(role_id, set_skin_id,0,self.uiResLoaderCmptCache, uiElemsBinder.preRoleImg, EnumDefine.ShowRolePanel.ShowRole)
    elseif skin_id == 2001402 then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local set_skin_id = playerModel:GetRecentlyWearSkin(EnumDefine.SpecialRole.Kaisi)
        UIHelper.LoadRoleImg(role_id, set_skin_id,0,self.uiResLoaderCmptCache, uiElemsBinder.preRoleImg, EnumDefine.ShowRolePanel.ShowRole)

    else
        UIHelper.LoadRoleImg(role_id, 0,0,self.uiResLoaderCmptCache, uiElemsBinder.preRoleImg, EnumDefine.ShowRolePanel.ShowRole)
    end

    local roleInfo = {}
    roleInfo.remark = remark
    roleInfo.roleID = self.role_id
    roleInfo.recentSkinId = skin_id
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local roleName = playerModel:GetRoleRealName(roleInfo)
    local achievementModel = GameModules.ModelMgr:GetModel(EModelType.AchievementModel)
    --梅妮亞 有个字体没有 妮 字
    if role_cfg.id == 10011 then
        uiElemsBinder.roleName2.text = roleName
        uiElemsBinder.roleName2.gameObject:SetActive(true)
        uiElemsBinder.roleName.gameObject:SetActive(false)
    else
        uiElemsBinder.roleName2.gameObject:SetActive(false)
        uiElemsBinder.roleName.gameObject:SetActive(true)
        uiElemsBinder.roleName.text = roleName
    end
    uiElemsBinder.cVName.text = string.format("CV: %s", i18NStr["role_cv_name_" .. role_cfg.id])

    self:SetRoleData()
    self.isAllowClose = false
    
    self.timerTable:Append(function ( ... )
        self.isAllowClose = true
        playerModel:SetAchCanPop(true)
        achievementModel:TryPopAchNotice()
    end,11,1)

    --有区别（后面再优化了）
    local awake_spr = "chess_pic_wake"

    if role_id == EnumDefine.SpecialRole.LongGirl then
        if skin_id == 1002403 then
            awake_spr = "chess_slogan_yuzo"
        end
    end

    if role_id == EnumDefine.SpecialRole.RuYueLiSha then
        if skin_id == 1003502 then
            awake_spr = "chess_slogan_ruyue"
        end
    end

    if role_id == EnumDefine.SpecialRole.EnomiyaMio then
        if skin_id == 1001602 then
            awake_spr = "chess_slogan_ts"
        end
    end

    if role_id == EnumDefine.SpecialRole.Gemini then
        if skin_id == 1004102 then
            awake_spr = "chess_slogan_yhyb"
        end
    end

    if role_id == EnumDefine.SpecialRole.AURORA then
        awake_spr = "chess_slogan_xy"
    end

    if role_id == EnumDefine.SpecialRole.WeiLe then
        if skin_id == 1004802 then
            awake_spr = "weile_lock"
        end
    end

    if role_id == EnumDefine.SpecialRole.LuoQiYa then
        if skin_id == 1006602 then
            awake_spr = "luoqiya_juexing"
        end
    end

    if role_id == EnumDefine.SpecialRole.MiXiao then
        if skin_id == 1005702 then
            awake_spr = "mixiao_juexing"
        end
    end

    if role_id == EnumDefine.SpecialRole.Kaisi then
        if skin_id == 2001402 then
            awake_spr = "kaisi_juexing"
        end
    end

    self.uiElemsBinder.wakeImg.sprite = LocalizationUtil.GetLanSprite(awake_spr, "RoleNewCharging", self.uiResLoaderCmptCache)
    self.uiElemsBinder.wakeImg:SetNativeSize()
    self.isEyeBtnShow = true
end

function M:SetRoleData()
    local uiElemsBinder = self.uiElemsBinder
    --获得播放5001 觉醒播放5014
    
    local soundId = 5014
    local aim_skin_id = self.skin_id
    if self.role_id == EnumDefine.SpecialRole.LongGirl then
        soundId = 5001
        if self.skin_id ~= 1002403 then
            aim_skin_id = 1002401
        else
            aim_skin_id = 1002403
        end 
    end

    if self.role_id == EnumDefine.SpecialRole.RuYueLiSha then
        if self.skin_id == 1003502 then
            soundId = 5001
        end
    end

    if self.role_id == EnumDefine.SpecialRole.Gemini then
        if self.skin_id == 1004102 then
            soundId = 5001
        end
    end

    if self.role_id == EnumDefine.SpecialRole.WeiLe then
        if self.skin_id == 1004802 then
            soundId = 5001
        end
    end

    if self.role_id == EnumDefine.SpecialRole.LuoQiYa then
        if self.skin_id == 1006602 then
            soundId = 5001
        end
    end

    if self.role_id == EnumDefine.SpecialRole.MiXiao then
        if self.skin_id == 1005702 then
            soundId = 5001
        end
    end

    if self.role_id == EnumDefine.SpecialRole.Kaisi then
        if self.skin_id == 2001402 then
            soundId = 5001
        end
    end

    self.timerTable:Append(function()
        SoundManager.PlayWithRole(self.role_id,aim_skin_id,self.model, soundId, SoundType.Voice)
        local key = CommonHelper.GetSoundContentName(self.role_id,aim_skin_id,self.model,soundId)
        local msg_content = i18NStr[key]
        if msg_content ~= nil then
            uiElemsBinder.msgBg:SetActive(true)
            self.autoMsgBox:SetContent(msg_content)
        else
            self.autoMsgBox:SetContent("")
        end
    end,5.3,1)

    if DeviceManager.IsSupperSavePhone() then
        uiElemsBinder.screenshotBtn.gameObject:SetActive(true)
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.eyeBtn, self.OnClickEyeBtn)

    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.screenshotBtn, self.OnClickScreenShot)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    GameHelper.ContinueHallBGM()
    SoundManager.StopAudioByType(SoundType.Voice)
    Event.Brocast(InternalEvt.chargingRewardTips)
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    playerModel:SetAchCanPop(true)
    if self.call_back then
        self.call_back()
    end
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
    self.uiElemsBinder.msgBg:SetActive(self.isEyeBtnShow)
    self.uiElemsBinder.eyeBtnAnimator:Play(self.isEyeBtnShow and "eyeBtn_Show" or "eyeBtn_Hide",0,0)
end

function M:OnClickClose()
    if self.isAllowClose then
        self:Close()
    end
end

function M:OnClickScreenShot()
    CommonHelper.CaptureScreenshot()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
