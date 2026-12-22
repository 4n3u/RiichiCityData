--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local SpineInteractive = require "UIView/Common/SpineInteractive"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class SkinUnLockViewBinder
---@field friendShipUP UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field eyeBtnAnimator UnityEngine.Animator
---@field mask UnityEngine.GameObject
---@field skipBtn UnityEngine.GameObject
---@field descIcon UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type SkinUnLockViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.prefabLoader = PrefabLoader.new()
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.spineInteractive = SpineInteractive.new(self)
    self.delegetFun = {
        [1] = function()
            self:AnimatorBack()
        end
    }
    self.delayTimerTable = TimerTable.new()
end

function M:AnimatorBack()
    self:InitRoleImgRes(true)
    local Complete = self.roleSpineSkeleton.AnimationState.Complete
    Complete = Complete - self.delegetFun[1]
end

function M:OnShow(role_id,skin_id,model)
    --中断bgm
    GameHelper.PauseHallBGM()
    self.roleID = role_id
    self.skinID = skin_id or 0
    self.model = model or 0
    local skinCfg = Configuration.role_skin_config[skin_id]
    if skinCfg and skinCfg.skin_level and skinCfg.skin_level > 1 then
        --如果是UR皮肤先播放必杀技
        --CommonHelper.ShowSkillPreview(role_id,skin_id,model,nil,true)
        local resName = CommonHelper.GetSpineResName(role_id,skin_id,model)
        if CommonHelper.CheckRoleSpineExist(resName) then--如果存在spine资源才显示

            if skin_id == 1005005 then
                local bg_prfab = self.prefabLoader:Load(EResType.NormalSpine, "back_1005005")
                local bgRoot = FunctionUtil.newObject(bg_prfab, self.uiElemsBinder.uRSkinGetAniRoot)
                local bgEle = CommonHelper.GetUIElemBinder(bgRoot)
                bgEle.skeleton.AnimationState:SetAnimation(0,"RUCHANG",false)
            end

            local role_prfab = self.prefabLoader:Load(EResType.Spine, resName)
            self.roleGo = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.uRSkinGetAniRoot)
            local roleSpineBinder = CommonHelper.GetUIElemBinder(self.roleGo)
            self.roleSpineSkeleton = roleSpineBinder.skeleton
            if skin_id == 1002206 then
                self.roleSpineSkeleton.AnimationState:SetAnimation(0,"1/RUCHANG",false)
            elseif skin_id == 1003406 then
                self.roleSpineSkeleton.AnimationState:SetAnimation(0,"RUCHANG",false)   
                self.roleGo.transform.localPosition = Vector3.New(-107,-156,0)
            elseif skin_id == 1005005 then
                self.roleSpineSkeleton.AnimationState:SetAnimation(0,"RUCHANG",false) 
                roleSpineBinder.touzi:SetActive(false)
                roleSpineBinder.touzi2:SetActive(false)  
                local animator = roleSpineBinder.animator
                animator:Play("")
                animator:Play("RuChang")
            else
                self.roleSpineSkeleton.AnimationState:SetAnimation(1,"RUCHANG",false)
            end
            local Complete = self.roleSpineSkeleton.AnimationState.Complete
            Complete = Complete + self.delegetFun[1]
            self.roleSpineSkeleton.AnimationState.Complete = Complete
        end
        SoundManager.StopAudioByType(SoundType.UIBg)
        if skin_id == 1005005 then
            SoundManager.PlayWithRole(10050,1005005,0, "se_get_UR_"..skin_id, SoundType.RoleAct)
        else
            SoundManager.Play("se_get_UR_"..skin_id, SoundType.UI)
        end
       
    else
        self:InitRoleImgRes()
    end
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    if self.activityModel:CheckIsOptionSkin(skin_id) then
        self.activityModel:specialBag()
        self.delayTimerTable:Append(self.ShowActivityFinishTips,1.2,1,self);
    end
end

function M:ShowActivityFinishTips()
    UIHelper.HideView(UIViewDef.SpecialPack)
    UIHelper.ShowView(UIViewDef.Prompt, i18NStr.selfpick_oufit_end, nil, function()
    end, nil, nil, true, nil)
end

--初始化改角色的专属头像和称号的展示
function M:InitRoleImgRes(isUr)
    if not isUr then
        SoundManager.StopAudioByType(SoundType.UIBg)
        SoundManager.Play("se_get_UR_default", SoundType.UI)
        SoundManager.Play("bgm_get_UR_default", SoundType.UIBg)
    end
    self.uiElemsBinder.uRSkinGetAniRoot.gameObject:SetActive(false)
    self.uiElemsBinder.animRoot:SetActive(true)
    self.uiElemsBinder.roleImg.gameObject:SetActive(true)
    local skin_id = self.skinID == nil and 0 or self.skinID
    local model = self.model == nil and 0 or self.model
    UIHelper.LoadRoleImg(self.roleID, skin_id,model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.ShowRole)

    local skinCfg = Configuration.role_skin_config[skin_id]
    if skinCfg and skinCfg.skin_level and skinCfg.skin_level > 0 then
        local spriteName = "icon_skin_SP"
        if skinCfg.skin_level == 1 then
            spriteName = "icon_skin_SP"
        elseif skinCfg.skin_level == 2 then
            spriteName = "icon_skin_UR"
        end
        self.uiElemsBinder.specialSkinFlag.gameObject:SetActive(true)
        self.uiElemsBinder.specialSkinFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNew", spriteName)
        self.uiElemsBinder.specialSkinFlag:SetNativeSize()
    else
        self.uiElemsBinder.specialSkinFlag.gameObject:SetActive(false)
    end
    if skinCfg then
        self.uiElemsBinder.roleName.text = i18NStr["role_name_"..self.roleID]
        self.uiElemsBinder.name.text = i18NStr["skin_name_"..self.skinID]
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.skipBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.gotoBtn, self.OnClickGotoBtn)
    Event.AddSelfListener(self, InternalEvt.on_skillPreview_close, self.InitRoleImgRes)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickGotoBtn()
    UIHelper.ShowView(UIViewDef.RoleSkin,self.skinID,self.roleID,self.model)
    self:Close()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
    GameHelper.ContinueHallBGM()
    if self.roleGo then
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
    if self.delayTimerTable then
        self.delayTimerTable:Clear()
        self.delayTimerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
