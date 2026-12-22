local UIViewBase             = require "Modules/UIView/UIViewBase"
local EHallCmptType          = require "ProceStates/Hall/HallCmptType"
local TopCurrencyView        = require "UIView.Common.TopCurrencyView"
local M                      = class(UIViewBase)
local PrefabLoader           = require "Modules/Resource/PrefabLoader"
local TimerTable             = require "Common/TimerTable"
local MatchRankCmp           = require "UIView/Common/MatchRankCmp"
local AutoMsgBox             = require "UIView/Common/AutoMsgBox"
local ThreePieces            = require "UIView/Common/ThreePieces"
local RuYueSPInteractive     = require "UIView/Common/RuYueSPInteractive"
local SpineInteractive       = require "UIView/Common/SpineInteractive"
local VamSPInteractive       = require "UIView/Common/VamSpInteractive"
local AlsSpInteractive       = require "UIView/Common/AlsSpInteractive"
local FjSpInteractive        = require "UIView/Common/FjSpInteractive"
local YcSpInteractive        = require "UIView/Common/YcSpInteractive"
local JglInteractive         = require "UIView/Common/JglInteractive"
local CXLinSpInteractive     = require "UIView/Common/CXLinSpInteractive"
local CxlTTInteractive       = require "UIView/Common/CxlTTInteractive"
local BuPoURSpineInteractive = require "UIView/Common/BuPoURSpineInteractive"
local YinWuInteractive       = require "UIView/Common/YinWuInteractive"
local MiXiaoSpineInteractive = require "UIView/Common/MiXiaoSpineInteractive"
local SwimBgSpineInteractive = require "UIView/Common/SwimBgSpineInteractive"
local RySpInteractive        = require "UIView/Common/RySpInteractive"
local MnySpInteractive       = require "UIView/Common/MnySpInteractive"
local SlfnSpInteractive      = require "UIView/Common/SlfnSpInteractive"
local QiongxianSpInteractive = require "UIView/Common/QiongxianSpInteractive"
local AierXiSpineInteractive = require "UIView/Common/AierXiSpineInteractive"
local LuoLeiLaiSpInteractive = require "UIView/Common/LuoLeiLaiSpInteractive"
local LuoQiYaSpInteractive = require "UIView/Common/LuoQiYaSpInteractive"
local YxnSpInteractive       = require "UIView/Common/YxnSpInteractive"
local SzSpInteractive        = require "UIView/Common/SzSpInteractive"
local YtksSPInteractive      = require "UIView/Common/YtksSPInteractive"
local YtksJXInteractive      = require "UIView/Common/YtksJXInteractive"
local YtksSP3Interactive     = require "UIView/Common/YtksSP3Interactive"
local CxlURInteractive       = require "UIView/Common/CxlURInteractive"
local HyzSpInteractive       = require "UIView/Common/HyzSpInteractive"

local is_first = true
local initMsgBgPos;

function M:ctor()
    --self.ObjName = "HallPanel"
end

function M:OnInit(go)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.uiPlayEffectCmpt = self:GetComponent(EUIComponentType.PlayEffect)
    local tmpUIElemsBinder = self.uiElemsBinder
    tmpUIElemsBinder.gmBtnGo:SetActive(AppInfo.GM)
    self.autoMsgBox = AutoMsgBox.new(self.uiElemsBinder.msgBg,self)
    self.spineInteractive = SpineInteractive.new(self)
    self.spineInteractive:SetAutoMsgBox(self.autoMsgBox)
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.threePieces = nil
    self.ruYueSPInteractive = nil
    self.vamInteractive = nil
    self.alsSpInteractive = nil
    self.fjSpInteractive = nil
    self.ycspInteractive = nil
    self.jglInteractive = nil
    self.xclInteractive =  nil
    self.cxlTTInteractive = nil
    self.bupoUrSpineInteractive = nil
    self.yinWuInteractive = nil
    self.mixiaoSpineInteractive = nil
    self.swimBgSpineInteractive = nil
    self.rySpInteractive = nil
    self.mnySpInteractive = nil
    self.slfnSpInteractive = nil
    self.qiongxianSpInteractive = nil
    self.aierXiSpineInteractive = nils
    self.luoleilaiSpInteractive = nil
    self.luoQiYaSpInteractive = nil
    self.yxnSpInteractive = nil
    self.szSpInteractive = nil
    self.ytksSpInteractive = nil
    self.ytksJxInteractive = nil
    self.ytksSp3Interactive = nil
    self.cxlURInteractive = nil
    self.hyzSpInteractive = nil
    self.matchRankCmp = nil
    self.rcView = nil
    self.prefabLoader = PrefabLoader.new()
    CommonHelper.GameLogShowView(EnumDefine.LogViewID.Hall, is_first)
    is_first = false
    self.matching_scroll_aim = false
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    self.clubModel = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    ---@type PlayerModel
    self.playerModel = playerModel
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    self.inner_go = nil
    self.inner_bg_front_go = nil
    self.matching_login_trigger = false
    self.trigger_sound_key = self.hallDiyDesignModel:GetTriggerSoundKey()
    self.trigger_rolego_key = nil
    self.trigger_sound_delay_timer = nil 
    self.trigger_club_timer = nil
end

function M:OnInitChildView()
    local uiElemsBinder = self.uiElemsBinder
    local tmpChildViewRootTrans = uiElemsBinder.childViewRootTrans

    self:CreateChildView(tmpChildViewRootTrans, UISubViewDef.HallRoleInfo, uiElemsBinder.roleInfoPanel)
    local currencyView = self:CreateChildView(tmpChildViewRootTrans, UISubViewDef.TopCurrency, uiElemsBinder.rtPanelGo)
    self:CreateChildView(tmpChildViewRootTrans, UISubViewDef.HallViewRB, uiElemsBinder.rbPanelGo)
    self.rcView = self:CreateChildView(tmpChildViewRootTrans, UISubViewDef.HallViewRC, uiElemsBinder.rcPanelGo)
    self.LCView = self:CreateChildView(tmpChildViewRootTrans, UISubViewDef.HallViewLC, uiElemsBinder.lcPanelGo)
    currencyView.position = EnumDefine.TopCurrencyPos.Hall
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.gmBtnGo, self.OnClickGMBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleEvent, self.OnClickRole)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleImgRect.gameObject, self.OnClickRole)
    UITools.AddSelfClickHandle(self, uiElemsBinder.bg.gameObject, self.OnClickDisableInter)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightDesignArrow.gameObject, self.OnClickRightDesignArrow)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftDesignArrow.gameObject, self.OnClickLeftDesignArrow)
    Event.AddSelfListener(self, NetEvt.readStageClassifies, self.OnReadStageClassifiles)
    Event.AddSelfListener(self, NetEvt.CMDRoomReconnect, self.OnCMDRoomReconnect)
    Event.AddSelfListener(self, NetEvt.CMDInGame, self.OnCMDInGame)
    --Event.AddSelfListener(self, NetEvt.updateRoleInfo, self.OnUpdateRoleInfo)
    Event.AddSelfListener(self, NetEvt.userHomePage, self.OnUserHomePage)
    Event.AddSelfListener(self, NetEvt.cmd_cross_day_auto_login, self.OnCmdCrossDayAutoLogin)
    Event.AddSelfListener(self, InternalEvt.on_guide_end, self.OnGuideEnd)
    Event.AddSelfListener(self, NetEvt.equipItem, self.OnEquipItem)
    Event.AddSelfListener(self, NetEvt.userEquip, self.OnUserEquip)
    Event.AddSelfListener(self, InternalEvt.CMD_APPLICATION_PAUSE, self.OnApplicationPause)
    Event.AddSelfListener(self, InternalEvt.ON_DEEPLINK_ACTIVATE, self.OnDeeplinkActive)
    Event.AddSelfListener(self, InternalEvt.on_view_close, self.OnViewClose)
    Event.AddSelfListener(self, InternalEvt.on_ready_view_show, self.OnReadyViewShow)
    Event.AddSelfListener(self, InternalEvt.matchingViewClose, self.OnMatchingClose)
    Event.AddSelfListener(self, InternalEvt.SHOW_HALL_ROLE, self.OnShowHallRole)
    Event.AddSelfListener(self, NetEvt.updateCurRoleInfo, self.UpdateRoleScaleAndPos)
    Event.AddSelfListener(self, InternalEvt.playHallAnimator, self.OnPlayHallAnimator)
    Event.AddSelfListener(self, InternalEvt.SHOW_HALL_CURROLE, self.OnShowHallCurRole)
    Event.AddSelfListener(self, InternalEvt.OnDisableInterAccordingLevel, self.OnDisableInterAccordingLevel)
    --OnDisableInterAccordingLevel
    Event.AddSelfListener(self, InternalEvt.Refersh_Design_Arrow, self.RefershDesignArrow)
    Event.AddSelfListener(self, InternalEvt.OnChangeHallInfo, self.OnChangeHallInfo)
    Event.AddSelfListener(self, InternalEvt.OnChangeHallBgInfo, self.OnChangeHallBgInfo)
    Event.AddSelfListener(self, InternalEvt.UseCurHallInfo, self.OnUseCurHallInfo)
    Event.AddSelfListener(self, InternalEvt.SHOW_HALL_DESIGN_CHANGE, self.OnShowHallDesignChange)
    Event.AddSelfListener(self, NetEvt.homePageList, self.OnUpdateChangeDesignBtn)
    Event.AddSelfListener(self, NetEvt.removeHomePage, self.OnUpdateChangeDesignBtn)
    Event.AddSelfListener(self, InternalEvt.skin_game_trigger, self.OnSkinGameTrigger)
    Event.AddSelfListener(self, InternalEvt.skin_change_state, self.OnSkinChangeState)
    Event.AddSelfListener(self, InternalEvt.skin_game_trigger_ruyuesp, self.OnSkinGameTriggerRuYueSP)
    Event.AddSelfListener(self, InternalEvt.skin_game_trigger_vamsp, self.OnVamSPInteractive)
    Event.AddSelfListener(self, InternalEvt.skin_game_trigger_vam_timeline, self.OnVamSPTimeLine)
    Event.AddSelfListener(self, InternalEvt.skin_game_trigger_fjsp, self.OnFjSPInteractive)
    Event.AddSelfListener(self, InternalEvt.skin_game_trigger_fjsp_close, self.OnFjSPInteractiveClose)
    Event.AddSelfListener(self, InternalEvt.skin_game_trigger_fjsp_close_state, self.OnFjSPInteractiveChangeCloseState)
    Event.AddSelfListener(self, InternalEvt.skin_game_trigger_jglsp,self.OnSkinGameTriggerJglsp)
    Event.AddSelfListener(self, InternalEvt.hall_bg_state_change, self.OnHallBgStateChange)
    Event.AddSelfListener(self, InternalEvt.skin_game_trigger_yc, self.OnSkinGameTriggerYc)
    Event.AddSelfListener(self, InternalEvt.skin_game_trigger_cxlinsp,self.OnSkinGameCxLinSp)
    Event.AddSelfListener(self, InternalEvt.on_yinwu_spine_trigger,self.OnYinwuSpineTrigger)
    Event.AddSelfListener(self, InternalEvt.on_ry_sp_trigger,self.OnRySpTrigger)
    Event.AddSelfListener(self, InternalEvt.on_mny_sp_trigger,self.OnMnySpTrigger)
    Event.AddSelfListener(self, InternalEvt.on_slfnsp_spine_trigger,self.OnSlfnSpineTrigger)
    Event.AddSelfListener(self, InternalEvt.on_qiongxiansp_spine_trigger,self.OnQiongxianSpInteractive)
    Event.AddSelfListener(self, InternalEvt.skin_game_trigger_cxlintt,self.OnSkinGameTriggerCxlTT)
    Event.AddSelfListener(self, InternalEvt.on_aierxi_ur_trigger,self.OnAiErXiURTrigger)
    Event.AddSelfListener(self, InternalEvt.common_skin_part_trigger,self.OnCommonSkinPartTrigger)
    Event.AddSelfListener(self, InternalEvt.on_luoqiya_sp_trigger,self.OnLuoQiYaSpPartTrigger)
    Event.AddSelfListener(self, InternalEvt.on_yxnsp_spine_trigger,self.OnYxnSpTrigger)
    Event.AddSelfListener(self, InternalEvt.on_ytkssp_spine_trigger,self.OnYtksSpTrigger)
    Event.AddSelfListener(self, InternalEvt.on_ytksjx_spine_trigger,self.OnYtksJxTrigger)
    Event.AddSelfListener(self, InternalEvt.on_ytkssp3_spine_trigger,self.OnYtksSp3Trigger)

    
    Event.AddSelfListener(self, InternalEvt.hide_hall_vice_role, self.OnHideHallViceRole)
    Event.AddSelfListener(self, NetEvt.cmd_user_red_dot,self.OnCmdUserRedDot)
    Event.AddSelfListener(self, InternalEvt.only_refersh_bg,self.UpdateBg)
    Event.AddSelfListener(self, InternalEvt.on_view_show,self.OnViewShow)
end

function M:OnShowHallDesignChange(isShowHallDesign)
    local isMatchingPanelShow = UIHelper.IsViewShow(UIViewDef.Matching)
    if isMatchingPanelShow then
        self.uiElemsBinder.designArrowLayout.gameObject:SetActive(false)
        return
    end
    local roleNotShowMsgFlag = self.playerModel:GetRoleNotShowMsgFlag()
    if isShowHallDesign == true and not roleNotShowMsgFlag then
        self.uiElemsBinder.designArrowLayout.gameObject:SetActive(true)
        if self.hallDesignBtnTimer then
            self.hallDesignBtnTimer:Stop()
            self.hallDesignBtnTimer = nil
        end
        self.hallDesignBtnTimer = self.btnTimerTable:Append(function()
            self.uiElemsBinder.designArrowLayout.gameObject:SetActive(false)
        end,3.5,1)
    else
        self.uiElemsBinder.designArrowLayout.gameObject:SetActive(false)
    end
end

function M:OnUseCurHallInfo(data,isNotPlayAnimator,isNotRefershBg)
    if self.spineInteractive then
        self.spineInteractive:DisableActiveMsgBox()
    end
    self:OnChangeRoleTimer(data)
    if not isNotRefershBg then
        self:UpdateBg(data)
    end
    if isNotPlayAnimator then return end
    self.uiElemsBinder.hallAnimator:Play("HP_Adjust_Dimension_out",0,0)
end

function M:OnChangeHallInfo(data,isChangeRole,isOnlyRefershHall)
    if self.spineInteractive then
        self.spineInteractive:DisableActiveMsgBox()
    end
    self:OnChangeRoleTimer(data)
end

function M:OnChangeHallBgInfo(data,isNight)
    self:UpdateBg(data,isNight)
end

function M:OnShowHallRole(data,notShowAnimator)
    if self.roleGo ~= nil then
        self.roleGo:SetActive(true);
        if self.roleGo2 then
            self.roleGo2:SetActive(true)
        end
        self:UpdateRoleScaleAndPos(data);
        if notShowAnimator then
            return
        end
        self.uiElemsBinder.hallAnimator:Play("HP_Adjust_Dimension_out",0,0)
    end
end

function M:OnShowHallCurRole(data)
    local homeData = self.hallDiyDesignModel:GetCurHallDiyDesignData()
    if data then homeData = data end
    if homeData.isVice and homeData.viceRoleID ~= 0 then
        if homeData.viceIs2D then
            if self.roleGo2 ~= nil then
                self.roleGo2:SetActive(false)
            end
            self.uiElemsBinder.roleImgRect2.gameObject:SetActive(true)
        else
            self.uiElemsBinder.roleImgRect2.gameObject:SetActive(false)
            if self.roleGo2 ~= nil then
                self.roleGo2:SetActive(true);
            else
                self:LoadViceRoleGo(data)
            end
        end
    end

    if homeData.is2D then
        if self.roleGo ~= nil then
            self.roleGo:SetActive(false)
        end
        self.uiElemsBinder.roleImgRect.gameObject:SetActive(true)
        self:UpdateRoleScaleAndPos(data);
        self:UpdateBg(data)
        --self.uiElemsBinder.hallAnimator:Play("HP_Adjust_Dimension_out",0,0)
    else
        self.uiElemsBinder.roleImgRect.gameObject:SetActive(false)
        if self.roleGo ~= nil then
            self.roleGo:SetActive(true);
            self:UpdateRoleScaleAndPos(data);
            self:UpdateBg(data)
        else
            self:LoadRoleGo(data);
            self:UpdateRoleScaleAndPos(data);
            self:UpdateBg(data)
        end
    end

end

function M:OnDisableInterAccordingLevel()
    if self.spineInteractive then
        self.spineInteractive:DisableInterAccordingLevel(true)
    end
end

function M:OnShow(is_from_login,aim_type,trigger_rank_guide)

    self.timerTable = TimerTable.new()
    self.btnTimerTable = TimerTable.new()
    if is_from_login then
        GameModules.UIMgr:EnableTimeCheck();
    end
    self:ShowAllChildView(is_from_login)

    if not GameModules.ModelMgr:GetModel(EModelType.Guide):GetIsGuide() then
        self:OnChangeRoleTimer()
    end
    local roomModel = GameModules.ModelMgr:GetModel(EModelType.Room)
    if roomModel:IsInGameData()then
        GameModules.ModelMgr:GetModel(EModelType.Room):ReqReconnect()
    end

    self:UpdateBg()

    self.matching_login_trigger = is_from_login
    self.is_from_login = is_from_login
    if is_from_login then
        self:OnClickRole(nil, true, true)
    end

    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    matchModel:readTimingMatch();
    if is_from_login then
        --检测是否有copy友人房信息
        if not CommonHelper.CheckClipborad() then
            if csharp.Application.isMobilePlatform then
                CommonHelper.CheckDeepLink()
            end
        end
        CommonHelper.GameFlowLog("homepage3_visit")
        --是否需要显示段位战入口提示
    end

    if trigger_rank_guide then
        local show = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.RankGuideEnter)
        self.uiElemsBinder.rankGuideEnter:SetActive(show)
    end
    

    if aim_type == EnumDefine.RollAimType.ToOut then
        self.uiElemsBinder.hallAnimator:Play("Bg2_Scroll_In")
        self.uiElemsBinder.roleAnimator:Play("RoleNode_Scroll_Right")
    elseif aim_type == EnumDefine.RollAimType.ToInQuick then
        self.matching_scroll_aim = true
        self.uiElemsBinder.msgBg:SetActive(false)
        self.uiElemsBinder.hallAnimator:Play("Bg2_Scroll_Out",0,1)
        self.uiElemsBinder.roleAnimator:Play("RoleNode_Scroll_Left",0,1)
    end
    DeviceManager.SetFrameRate();
    if self.rcView then
        self.rcView:UpdateStarChatEnter(is_from_login)
    end
end

local test_role_skin_ids = {
    {10001, 0},
    {10001, 1000101},
    {10002, 0},
    {10002, 1000201},
    {10002, 1000202},
    {10003, 0},
    {10003, 1000301},
    {10004, 0},
    {10004, 1000401},
    {10005, 0},
    {10005, 1000501},
    {10006, 0},
    {10006, 1000601},
    {20001, 0},
    {20001, 2000101},
    {20002, 0},
    {20002, 2000201},
}
function M:OnChangeRoleTimer(data)
    if initMsgBgPos == nil then
        initMsgBgPos = self.uiElemsBinder.msgBg.transform.localPosition;
    end
    local hallDiyDesignData = self.hallDiyDesignModel:GetCurHallDiyDesignData()
    if data then hallDiyDesignData = data end
    local role_id = hallDiyDesignData.roleID
    local skin_id = hallDiyDesignData.skinID
    local model = hallDiyDesignData.model --使用的形态
    --静态立绘处理------------------
    UIHelper.LoadRoleImg(role_id, skin_id,model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Hall)
    self.initRoleScale2D = Vector3(1,1,1)
    self.initRolePos2D = self.uiElemsBinder.roleImg.transform.localPosition
    --副雀士
    if hallDiyDesignData.isVice and hallDiyDesignData.viceRoleID ~= 0 then
        self.uiElemsBinder.roleImg2.gameObject:SetActive(true)
        local role_id = hallDiyDesignData.viceRoleID
        local skin_id = hallDiyDesignData.viceSkinID
        local model = hallDiyDesignData.vicemodel --使用的形态
        --静态立绘处理------------------
        UIHelper.LoadRoleImg(role_id, skin_id,model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg2, EnumDefine.ShowRolePanel.Hall)
        self.initRoleScale2D2 = Vector3(1,1,1)
        self.initRolePos2D2 = self.uiElemsBinder.roleImg2.transform.localPosition
    else
        self.uiElemsBinder.roleImg2.gameObject:SetActive(false)
    end
    ------------------------------

    --spine-----
    self:LoadViceRoleGo(data)
    self:LoadRoleGo(data)
    -----
    self:UpdateRoleScaleAndPos(data);
    self:OnUpdateChangeDesignBtn()
end

function M:LoadRoleGo(data,isVice)
    if self.roleGo ~= nil then
        UITools.RemoveSelfClickHandle(self, self.roleGo)
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end

    local hallDiyDesignData = self.hallDiyDesignModel:GetCurHallDiyDesignData()
    if data then hallDiyDesignData = data end
    local role_id = hallDiyDesignData.roleID
    local skin_id = hallDiyDesignData.skinID
    local model = hallDiyDesignData.model --使用的形态
    if role_id == EnumDefine.SpecialRole.MiXiao then
        self.trigger_rolego_key = string.format("%s_%s_%s",role_id,skin_id,0)
    else
        self.trigger_rolego_key = string.format("%s_%s_%s",role_id,skin_id,model)
    end
    --spine-----
    local resName = CommonHelper.GetSpineResName(role_id,skin_id,model)
    if CommonHelper.CheckRoleSpineExist(resName) then--如果存在spine资源才显示
        local role_prfab = self.prefabLoader:Load(EResType.Spine, resName)
        self.roleGo = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleNode)

        self.spineInteractive:InitAnim(self.roleGo,role_id,skin_id,model)
        self.initRoleScale = self.roleGo.transform.localScale
        self.initRolePos = self.roleGo.transform.localPosition

        --这个皮肤特有的玩法
        if self.threePieces then
            self.threePieces:Destroy()
            self.threePieces = nil
        end
        if skin_id == 1000905 then
            self.threePieces = ThreePieces.new(self.roleGo,self)
            self.threePieces:SetSpineInteractive(self.spineInteractive)
        end

        -- 如月璃纱-霞樱春雨后 皮肤玩法
        if self.ruYueSPInteractive then
            self.ruYueSPInteractive:Destroy()
            self.ruYueSPInteractive = nil
        end

        if self.vamInteractive then
            self.vamInteractive:Destroy()
            self.vamInteractive = nil
        end

        if self.alsSpInteractive then
            self.alsSpInteractive:Destroy()
            self.alsSpInteractive = nil
        end

        if self.fjSpInteractive then
            self.fjSpInteractive:Destroy()
            self.fjSpInteractive = nil
        end

        if self.ycspInteractive then
            self.ycspInteractive:Destroy()
            self.ycspInteractive = nil
        end

        if self.jglInteractive then
            self.jglInteractive:Destroy()
            self.jglInteractive = nil
        end

        if self.xclInteractive  then
            self.xclInteractive:Destroy()
            self.xclInteractive = nil
        end

        if self.cxlTTInteractive then
            self.cxlTTInteractive:Destroy()
            self.cxlTTInteractive = nil
        end

        if self.slfnSpInteractive  then
            self.slfnSpInteractive:Destroy()
            self.slfnSpInteractive = nil
        end

        if self.qiongxianSpInteractive  then
            self.qiongxianSpInteractive:Destroy()
            self.qiongxianSpInteractive = nil
        end

        if self.bupoUrSpineInteractive  then
            self.bupoUrSpineInteractive:Destroy()
            self.bupoUrSpineInteractive = nil
        end

        if self.yinWuInteractive then
            self.yinWuInteractive:Destroy()
            self.yinWuInteractive = nil
        end

        if self.mixiaoSpineInteractive then
            self.mixiaoSpineInteractive:Destroy()
            self.mixiaoSpineInteractive = nil
        end

        if self.rySpInteractive then
            self.rySpInteractive:Destroy()
            self.rySpInteractive = nil
        end

        if self.mnySpInteractive then
            self.mnySpInteractive:Destroy()
            self.mnySpInteractive = nil
        end

        if self.aierXiSpineInteractive then
            self.aierXiSpineInteractive:Destroy()
            self.aierXiSpineInteractive = nil
        end


        if self.luoleilaiSpInteractive then
            self.luoleilaiSpInteractive:Destroy()
            self.luoleilaiSpInteractive = nil
        end

        if self.luoQiYaSpInteractive then
            self.luoQiYaSpInteractive:Destroy()
            self.luoQiYaSpInteractive = nil
        end

        if self.yxnSpInteractive then
            self.yxnSpInteractive:Destroy()
            self.yxnSpInteractive = nil
        end

        if self.ytksSpInteractive then
            self.ytksSpInteractive:Destroy()
            self.ytksSpInteractive = nil
        end

        if self.ytksJxInteractive then
            self.ytksJxInteractive:Destroy()
            self.ytksJxInteractive = nil
        end

        if self.ytksSp3Interactive then
            self.ytksSp3Interactive:Destroy()
            self.ytksSp3Interactive = nil
        end

        if self.hyzSpInteractive then
            self.hyzSpInteractive:Destroy()
            self.hyzSpInteractive = nil
        end

        if skin_id == 1003504 then
            self.ruYueSPInteractive = RuYueSPInteractive.new(self.roleGo,self)
            self.ruYueSPInteractive:SetSpineInteractive(self.spineInteractive)
        end

        if skin_id == 1003505 then
            self.rySpInteractive = RySpInteractive.new(self.roleGo,self)
            self.rySpInteractive:SetSpineInteractive(self.spineInteractive)
        end

        if skin_id == 1001105 then
            self.mnySpInteractive = MnySpInteractive.new(self.roleGo,self)
            self.mnySpInteractive:SetSpineInteractive(self.spineInteractive)
        end

        if skin_id == 1001203 then
            self.vamInteractive = VamSPInteractive.new(self.roleGo,self)
            self.vamInteractive:SetSpineInteractive(self.spineInteractive)
        end

        if skin_id == 1001604 then
            self.jglInteractive = JglInteractive.new(self.roleGo,self)
            self.jglInteractive:SetSpineInteractive(self.spineInteractive)
        end

        if skin_id == 1002304 then
            self.ycspInteractive =  YcSpInteractive.new(self.roleGo,self)
            self.ycspInteractive:SetSpineInteractive(self.spineInteractive)
        end


        if skin_id == 1001005 then
            self.alsSpInteractive = AlsSpInteractive.new(self.roleGo,self)
            self.alsSpInteractive:SetSpineInteractive(self.spineInteractive)
        end

        if skin_id == 1003004 then
            self.fjSpInteractive = FjSpInteractive.new(self.roleGo,self)
            self.fjSpInteractive:SetSpineInteractive(self.spineInteractive)
        end

        if skin_id == 1005002 then
            self.xclInteractive = CXLinSpInteractive.new(self.roleGo,self)
            self.xclInteractive:SetSpineInteractive(self.spineInteractive)
        end

        if skin_id == 1005003 then
            self.cxlTTInteractive = CxlTTInteractive.new(self.roleGo,self)
            self.cxlTTInteractive:SetSpineInteractive(self.spineInteractive)
        end

        if skin_id == 1002206 then
            self.bupoUrSpineInteractive = BuPoURSpineInteractive.new(self.roleGo,self)
            self.bupoUrSpineInteractive:SetSpineInteractive(self.spineInteractive)
        end
        
        if skin_id == 1001505 then
            self.yinWuInteractive = YinWuInteractive.new(self.roleGo,self)
            self.yinWuInteractive:SetSpineInteractive(self.spineInteractive)
        end

        if skin_id == 1005103 then
            self.slfnSpInteractive = SlfnSpInteractive.new(self.roleGo,self)
            self.slfnSpInteractive:SetSpineInteractive(self.spineInteractive)
        end
        if skin_id == 1006502 then
            self.qiongxianSpInteractive = QiongxianSpInteractive.new(self.roleGo,self)
            self.qiongxianSpInteractive:SetSpineInteractive(self.spineInteractive)
        end

        if role_id == EnumDefine.SpecialRole.MiXiao then
            self.mixiaoSpineInteractive = MiXiaoSpineInteractive.new(self.roleGo,self)
            self.mixiaoSpineInteractive:SetSpineInteractive(self.spineInteractive)
        end

        if skin_id == 1003406 then
            self.aierXiSpineInteractive = AierXiSpineInteractive.new(self.roleGo,self)
            self.aierXiSpineInteractive:SetSpineInteractive(self.spineInteractive)
        end


        if skin_id == 1004404 then
            self.luoleilaiSpInteractive = LuoLeiLaiSpInteractive.new(self.roleGo,self)
            self.luoleilaiSpInteractive:SetSpineInteractive(self.spineInteractive)
        end

        if skin_id == 1004104 then
            self.szSpInteractive = SzSpInteractive.new(self.roleGo,self)
            self.szSpInteractive:SetSpineInteractive(self.spineInteractive)
            self.szSpInteractive:SetDisplayParent(self.uiElemsBinder.spineDisplayRoot)
        end

        if skin_id == 1006603 then
            self.luoQiYaSpInteractive = LuoQiYaSpInteractive.new(self.roleGo,self)
            self.luoQiYaSpInteractive:SetSpineInteractive(self.spineInteractive)
        end

        if skin_id == 1006702 then
            self.yxnSpInteractive = YxnSpInteractive.new(self.roleGo,self)
            self.yxnSpInteractive:SetSpineInteractive(self.spineInteractive)
        end

        if skin_id == 2001402 then
            self.ytksSpInteractive = YtksSPInteractive.new(self.roleGo,self)
            self.ytksSpInteractive:SetSpineInteractive(self.spineInteractive)
        end

        if skin_id == 2001401 then
            self.ytksJxInteractive = YtksJXInteractive.new(self.roleGo,self)
            self.ytksJxInteractive:SetSpineInteractive(self.spineInteractive)
        end


        if skin_id == 2001403 then
            self.ytksSp3Interactive = YtksSP3Interactive.new(self.roleGo,self)
            self.ytksSp3Interactive:SetSpineInteractive(self.spineInteractive)
        end


        if skin_id == 1005005 then
            
            self.cxlURInteractive = CxlURInteractive.new(self.roleGo,self,self.uiResLoaderCmptCache)
            self.cxlURInteractive:SetSpineInteractive(self.spineInteractive)
        end

        if skin_id == 1003606 then
            self.hyzSpInteractive = HyzSpInteractive.new(self.roleGo,self,self.uiResLoaderCmptCache)
            self.hyzSpInteractive:SetSpineInteractive(self.spineInteractive)
        end


        UITools.AddSelfClickHandle(self, self.roleGo, self.OnClickRole)

        self:TryTriggerLoginSound()
    end
end


function M:TryTriggerLoginSound()

    if self.trigger_sound_delay_timer then
        self.trigger_sound_delay_timer:Stop()
        self.trigger_sound_delay_timer = nil
    end
    self.trigger_sound_delay_timer = self.timerTable:Append(function ()
        --播放登录语音
        if  GameModules.UIMgr:IsNearTopView(UIViewDef.Hall.viewName) then
            if self.trigger_rolego_key ~= self.trigger_sound_key then
                self:OnClickRole(nil, true, true)
            end
        end
    end,0.1,1)
end

function M:LoadViceRoleGo(data)
    local hallDiyDesignData = self.hallDiyDesignModel:GetCurHallDiyDesignData()
    if data then hallDiyDesignData = data end
    if self.roleGo2 ~= nil then
        FunctionUtil.destroy(self.roleGo2)
        self.roleGo2 = nil
    end
    if not hallDiyDesignData.isVice or hallDiyDesignData.viceRoleID == 0 then
        return
    end

    local role_id = hallDiyDesignData.viceRoleID
    local skin_id = hallDiyDesignData.viceSkinID
    local model = hallDiyDesignData.viceModel --使用的形态
    --spine-----
    local resName = CommonHelper.GetSpineResName(role_id,skin_id,model)
    if CommonHelper.CheckRoleSpineExist(resName) then--如果存在spine资源才显示
        local role_prfab = self.prefabLoader:Load(EResType.Spine, resName)
        self.roleGo2 = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleNode2)
        self.spineInteractive:InitAnim(self.roleGo2,role_id,skin_id,model)
        self.initRoleScale2 = self.roleGo2.transform.localScale
        self.initRolePos2 = self.roleGo2.transform.localPosition
    end
end

function M:UpdateRoleScaleAndPos( data )
    --if self.roleGo == nil then
    --    return
    --end
    if self.initRolePos2D == nil or self.initRolePos2D == nil then
        return
    end
    local homeData = self.hallDiyDesignModel:GetCurHallDiyDesignData()
    self.curUseHomePageId = self.hallDiyDesignModel:GetUseHomePageId()
    if data then homeData = data end
    self:RefershRoleShow(false,homeData,homeData.roleID,homeData.skinID,homeData.model,homeData.is2D,self.roleGo,self.uiElemsBinder.roleImg)
    if homeData.isVice and homeData.viceRoleID ~= 0 then
        self:RefershRoleShow(true,homeData,homeData.viceRoleID,homeData.viceSkinID,homeData.viceModel,homeData.viceIs2D,self.roleGo2,self.uiElemsBinder.roleImg2)
    end
    --[[local role_id = homeData.roleID
    local skin_id = homeData.skinID
    local model = homeData.model --使用的形态
    --spine-----
    local resName = CommonHelper.GetSpineResName(role_id,skin_id,model)
    if homeData.is2D or CommonHelper.CheckRoleSpineExist(resName,false)==false or self.roleGo == nil then
        if self.roleGo then
            self.roleGo:SetActive(false)
        end
        self.uiElemsBinder.roleImg.gameObject:SetActive(true)
        if homeData.skinSize2D ~= 0 and homeData.skinSize2D ~= nil then
            local curScale = homeData.skinSize2D/100 - 0.5;
            local curLocalPos = Vector3(homeData.skinX2D,homeData.skinY2D,1);
            self.uiElemsBinder.roleImgRect.localPosition = curLocalPos;
            local nowScale = self.initRoleScale2D*curScale;
            self.uiElemsBinder.roleImgRect.localScale = nowScale;
        elseif homeData.skinSize2D == 0 then--初始坐标
            --TODO 配置初始坐标
            self.uiElemsBinder.roleImgRect.localPosition = self.initRolePos2D
            self.uiElemsBinder.roleImgRect.localScale = self.initRoleScale2D
        end
    else
        if self.roleGo then
            self.roleGo:SetActive(true)
        end
        self.uiElemsBinder.roleImg.gameObject:SetActive(false)
        if homeData.skinSize ~= 0 and homeData.skinSize ~= nil then
            local curScale = homeData.skinSize/100 - 0.5;
            local curLocalPos = Vector3(homeData.skinX,homeData.skinY,1);
            self.roleGo.transform.localPosition = curLocalPos;
            local diff = curLocalPos - self.initRolePos;
            -- self.uiElemsBinder.msgBg.transform.localPosition = Vector3((initMsgBgPos + diff/curScale).x,initMsgBgPos.y,1);
            local nowScale = self.initRoleScale*curScale;
            self.roleGo.transform.localScale = nowScale;
        elseif homeData.skinSize == 0 then--初始坐标
            print("self.roleGo ",self.roleGo);
            self.roleGo.transform.localScale = self.initRoleScale;
            self.roleGo.transform.localPosition = self.initRolePos;
            --self.uiElemsBinder.msgBg.transform.localPosition = initMsgBgPos;
        end
    end]]
end

function M:RefershRoleShow(isVice,homeData,roleID,skinID,model,is2D,roleGo,roleImg)
    local role_id = roleID
    local skin_id = skinID
    local model = model --使用的形态
    local is2D = is2D
    --spine-----
    local resName = CommonHelper.GetSpineResName(role_id,skin_id,model)
    if is2D or CommonHelper.CheckRoleSpineExist(resName,false)==false or roleGo == nil then
        if roleGo then
            roleGo:SetActive(false)
        end
        roleImg.gameObject:SetActive(true)
        if isVice then
            if homeData.viceSkinSize2D ~= 0 and homeData.viceSkinSize2D ~= nil then
                local curScale = homeData.viceSkinSize2D/100 - 0.5;
                local curLocalPos = Vector3(homeData.viceSkinX2D,homeData.viceSkinY2D,1);
                self.uiElemsBinder.roleImgRect2.localPosition = curLocalPos;
                local nowScale = self.initRoleScale2D2*curScale;
                self.uiElemsBinder.roleImgRect2.localScale = nowScale;
            elseif homeData.viceSkinSize2D == 0 then--初始坐标
                self.uiElemsBinder.roleImgRect2.localPosition = self.initRolePos2D2
                self.uiElemsBinder.roleImgRect2.localScale = self.initRoleScale2D2
            end
        else
            if homeData.skinSize2D ~= 0 and homeData.skinSize2D ~= nil then
                local curScale = homeData.skinSize2D/100 - 0.5;
                local curLocalPos = Vector3(homeData.skinX2D,homeData.skinY2D,1);
                self.uiElemsBinder.roleImgRect.localPosition = curLocalPos;
                local nowScale = self.initRoleScale2D*curScale;
                self.uiElemsBinder.roleImgRect.localScale = nowScale;
            elseif homeData.skinSize2D == 0 then--初始坐标
                self.uiElemsBinder.roleImgRect.localPosition = self.initRolePos2D
                self.uiElemsBinder.roleImgRect.localScale = self.initRoleScale2D
            end
        end
    else
        if roleGo then
            roleGo:SetActive(true)
        end
        roleImg.gameObject:SetActive(false)
        if isVice then
            if homeData.viceSkinSize ~= 0 and homeData.viceSkinSize ~= nil then
                local curScale = homeData.viceSkinSize/100 - 0.5;
                local curLocalPos = Vector3(homeData.viceSkinX,homeData.viceSkinY,1);
                roleGo.transform.localPosition = curLocalPos;
                local diff = curLocalPos - self.initRolePos2;
                -- self.uiElemsBinder.msgBg.transform.localPosition = Vector3((initMsgBgPos + diff/curScale).x,initMsgBgPos.y,1);
                local nowScale = self.initRoleScale2*curScale;
                roleGo.transform.localScale = nowScale;
            elseif homeData.viceSkinSize == 0 then--初始坐标
                --print("self.roleGo2 ",self.roleGo2);
                roleGo.transform.localScale = self.initRoleScale2;
                roleGo.transform.localPosition = self.initRolePos2;
                --self.uiElemsBinder.msgBg.transform.localPosition = initMsgBgPos;
            end
        else
            if homeData.skinSize ~= 0 and homeData.skinSize ~= nil then
                local curScale = homeData.skinSize/100 - 0.5;
                local curLocalPos = Vector3(homeData.skinX,homeData.skinY,1);
                self.roleGo.transform.localPosition = curLocalPos;
                local diff = curLocalPos - self.initRolePos;
                -- self.uiElemsBinder.msgBg.transform.localPosition = Vector3((initMsgBgPos + diff/curScale).x,initMsgBgPos.y,1);
                local nowScale = self.initRoleScale*curScale;
                self.roleGo.transform.localScale = nowScale;
            elseif homeData.skinSize == 0 then--初始坐标
                print("self.roleGo ",self.roleGo);
                self.roleGo.transform.localScale = self.initRoleScale;
                self.roleGo.transform.localPosition = self.initRolePos;
                --self.uiElemsBinder.msgBg.transform.localPosition = initMsgBgPos;
            end
        end
    end
end

function M:OnUpdateChangeDesignBtn()
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    local hallDiyDesignList = hallDiyDesignModel:GetAllHallDiyDesignDatas()
    local hallDiyDesignNum = #hallDiyDesignList
    self.uiElemsBinder.leftDesignArrow:SetActive(hallDiyDesignNum >= 2)
    self.uiElemsBinder.rightDesignArrow:SetActive(hallDiyDesignNum >= 2)
end


function M:OnSkinGameTrigger(is_start,skin_id)
    if not is_start then
        self.spineInteractive:SetSkinGameState(false)
    end
end

function M:OnSkinChangeState(is_start)


end

function M:OnSkinGameTriggerRuYueSP()
    if self.ruYueSPInteractive then
        self.ruYueSPInteractive:StartGame()
    end
end

function M:OnHideHallViceRole(isHide)
    --如果是要激活副雀士
    local designData = self.hallDiyDesignModel:GetCurHallDiyDesignData()
    if not designData.isVice then
        return
    end
    if self.roleGo2 then
        if isHide then
            self.roleGo2:SetActive(false)
        else
            if designData.isVice and designData.viceIs2D then
                self.roleGo2:SetActive(false)
            else
                self.roleGo2:SetActive(true)
            end
        end
    end
    if self.uiElemsBinder.roleImg2 then
        if isHide then
            self.uiElemsBinder.roleImg2.gameObject:SetActive(false)
        else
            if designData.isVice and designData.viceIs2D then
                self.uiElemsBinder.roleImg2.gameObject:SetActive(true)
            else
                self.uiElemsBinder.roleImg2.gameObject:SetActive(false)
            end
        end
    end
end

function M:OnSkinGameTriggerYc(skin_id,body_part)
    if body_part == EnumDefine.BodyPartType.Mechanism then
        self.ycspInteractive:TriggerHead()
    elseif body_part == EnumDefine.BodyPartType.Mechanism2 then
        self.ycspInteractive:TriggerButtocks()
    elseif body_part == 0 then
        --任意位置
        self.ycspInteractive:TriggerAny()
    end
end

function M:OnSkinGameCxLinSp(skin_id,bodypart)
    if skin_id == 1005002 then
        self.xclInteractive:StartGame(bodypart)
    end
end

function M:OnSkinGameTriggerCxlTT(skin_id,bodypart)
    if skin_id == 1005003 then
        self.cxlTTInteractive:Trigger(bodypart)
    end
end

function M:OnAiErXiURTrigger(skin_id,bodypart)
    self.aierXiSpineInteractive:Trigger(bodypart)
end

function M:OnCommonSkinPartTrigger(skin_id,bodypart,part_config)
    if skin_id == 1004404 then
        self.luoleilaiSpInteractive:Trigger(bodypart)
    end

    if skin_id == 1004104 then
        self.szSpInteractive:Trigger(bodypart)
    end

    if skin_id == 1005005 then
        self.cxlURInteractive:Trigger(bodypart,part_config)
    end

    if skin_id == 1003606 then
        self.hyzSpInteractive:Trigger(bodypart)
    end
end

function M:OnLuoQiYaSpPartTrigger(skin_id,bodypart,part_configs)
    if skin_id == 1006603 then
        self.luoQiYaSpInteractive:Trigger(bodypart,part_configs)
    end
end

function M:OnYxnSpTrigger(skin_id,bodypart,part_configs)
    if skin_id == 1006702 then
        self.yxnSpInteractive:Trigger(bodypart,part_configs)
    end
end

function M:OnYtksSpTrigger(skin_id,bodypart,part_configs)
    if skin_id == 2001402 and self.ytksSpInteractive then
        self.ytksSpInteractive:Trigger(bodypart,part_configs)
    end
end


function M:OnYtksJxTrigger(skin_id,bodypart,part_configs)
    if skin_id == 2001401 and self.ytksJxInteractive then
        self.ytksJxInteractive:Trigger(bodypart,part_configs)
    end
end

function M:OnYtksSp3Trigger(skin_id,bodypart,part_configs)
    if skin_id == 2001403 and self.ytksSp3Interactive then
        self.ytksSp3Interactive:Trigger(bodypart,part_configs)
    end
end


function M:OnJmqsSpTrigger(skin_id,bodypart,part_configs)
    self.jmqsSpInteractive:Trigger(bodypart,part_configs)
end
function M:OnJslnSpTrigger(skin_id,bodypart,part_configs)
    self.jslnSpInteractive:Trigger(bodypart,part_configs)
end

function M:OnSlfnSpineTrigger(skin_id,bodypart,part_configs)
    if skin_id == 1005103 then
        self.slfnSpInteractive:Trigger(bodypart,part_configs)
    end
end

function M:OnQiongxianSpInteractive(skin_id,bodypart,part_configs)
    if skin_id == 1006502 then
        self.qiongxianSpInteractive:Trigger(bodypart,part_configs)
    end
end


function M:OnYinwuSpineTrigger(skin_id,bodypart)
    if skin_id == 1001505 then
        self.yinWuInteractive:Trigger(bodypart)
    end
end

function M:OnRySpTrigger(skin_id,bodypart)
    self.rySpInteractive:Trigger(bodypart)
end

function M:OnMnySpTrigger(skin_id,bodypart)

   
    self.mnySpInteractive:Trigger(bodypart)
end


function M:OnCmdUserRedDot()
    local is_active = self.uiElemsBinder.rankGuideEnter.activeSelf
    if is_active or self.matching_login_trigger then
        local show = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.RankGuideEnter)
        self.uiElemsBinder.rankGuideEnter:SetActive(show)
        self.matching_login_trigger = false
    end

    self:TryPopClubGuide()
end

function M:OnViewShow(viewName,fullScreen)
    if viewName ~= UIViewDef.GuideGame.viewName then
        if self.trigger_club_timer then
            self.trigger_club_timer:Stop()
            self.trigger_club_timer = nil
        end
    end
end

function M:TryPopClubGuide()

    local proce = GameModules.ProceMgr:GetCurrProce()
    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    if pre_proce_type == EProceStateType.Hall then

        local club_state = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.ClubGuide)
        local popCmp = proce:GetComponent(EHallCmptType.HallPopup)
        if self.trigger_club_timer then
            self.trigger_club_timer:Stop()
            self.trigger_club_timer = nil
        end

        if club_state and popCmp:CheckPopDone() and popCmp.is_waiting_popup == false and (not popCmp.isHallDoPop) then
            self.trigger_club_timer = self.timerTable:Append(function ()
                if GameModules.UIMgr:IsNearTopView(UIViewDef.Hall.viewName) then
                    self.clubModel:clubEntryInfo()
                    self.guideModel:StartSpecialGuide(4008)
                    self.redDotModel:SetRedDot(EnumDefine.RedPointEnum.ClubGuide,false)
                    self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.ClubGuide})
                end
            end,1,1)
        end
    end
end


function M:OnVamSPInteractive()
    if self.vamInteractive then
        self.vamInteractive:StartGame()
    end
end

function M:OnVamSPTimeLine(skin_id,idx)
    if self.vamInteractive then
        self.vamInteractive:TriggerLeg(idx)
    end 
end

function M:OnFjSPInteractive(skin_id,idx)
    if self.fjSpInteractive then
        self.fjSpInteractive:ChangeSkinEnter()
    end
end

function M:OnSkinGameTriggerJglsp(skin_id,body_part)
    if self.jglInteractive then
        self.jglInteractive:Trigger(body_part)
    end
end

function M:OnFjSPInteractiveClose(skin_id,idx)
    if self.fjSpInteractive then
        self.fjSpInteractive:ChangeSkinBack(true)
    end
end

function M:OnFjSPInteractiveChangeCloseState(skin_id,idx)
    if self.fjSpInteractive then
        self.fjSpInteractive:SetChangeSkinState(false)
    end
end

function M:OnClose()

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.btnTimerTable ~= nil then
        self.btnTimerTable:Clear()
        self.btnTimerTable = nil
    end
        
    if self.trigger_sound_delay_timer then
        self.trigger_sound_delay_timer:Stop()
        self.trigger_sound_delay_timer = nil
    end

    if self.change_bg_timer ~= nil then
        self.change_bg_timer:Stop()
        self.change_bg_timer = nil
    end
    if self.txt_print_timer ~= nil then
        self.txt_print_timer:Stop()
        self.txt_print_timer = nil
    end

    if self.trigger_club_timer then
        self.trigger_club_timer:Stop()
        self.trigger_club_timer = nil
    end

    if self.roleGo ~= nil then
        UITools.RemoveSelfClickHandle(self, self.roleGo)
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end

    if self.spineInteractive then
        self.spineInteractive:Destroy()
    end
    if self.threePieces then
        self.threePieces:Destroy()
        self.threePieces = nil
    end
    
    if self.ruYueSPInteractive then
        self.ruYueSPInteractive:Destroy()
        self.ruYueSPInteractive = nil
    end

    if self.rySpInteractive then
        self.rySpInteractive:Destroy()
        self.rySpInteractive = nil
    end

    if self.alsSpInteractive then
        self.alsSpInteractive:Destroy()
        self.alsSpInteractive = nil
    end
    if self.fjSpInteractive then
        self.fjSpInteractive:Destroy()
        self.fjSpInteractive = nil
    end

    if self.ycspInteractive then
        self.ycspInteractive:Destroy()
        self.ycspInteractive = nil
    end

    if self.xclInteractive then
        self.xclInteractive:Destroy()
        self.xclInteractive = nil
    end

    if self.cxlTTInteractive then
        self.cxlTTInteractive:Destroy()
        self.cxlTTInteractive = nil
    end
    
    if self.bupoUrSpineInteractive then
        self.bupoUrSpineInteractive:Destroy()
        self.bupoUrSpineInteractive = nil
    end

    if self.mixiaoSpineInteractive then
        self.mixiaoSpineInteractive:Destroy()
        self.mixiaoSpineInteractive = nil
    end

    if self.swimBgSpineInteractive then
        self.swimBgSpineInteractive:Destroy()
        self.swimBgSpineInteractive = nil
    end

    if self.rySpInteractive then
        self.rySpInteractive:Destroy()
        self.rySpInteractive = nil
    end

    if self.slfnSpInteractive then
        self.slfnSpInteractive:Destroy()
        self.slfnSpInteractive = nil
    end

    if self.qiongxianSpInteractive then
        self.qiongxianSpInteractive:Destroy()
        self.qiongxianSpInteractive = nil
    end

    if self.aierXiSpineInteractive then
        self.aierXiSpineInteractive:Destroy()
        self.aierXiSpineInteractive = nil
    end

    if self.luoleilaiSpInteractive then
        self.luoleilaiSpInteractive:Destroy()
        self.luoleilaiSpInteractive = nil
    end

    if self.luoQiYaSpInteractive then
        self.luoQiYaSpInteractive:Destroy()
        self.luoQiYaSpInteractive = nil
    end

    if self.yxnSpInteractive then
        self.yxnSpInteractive:Destroy()
        self.yxnSpInteractive = nil
    end

    if self.szSpInteractive then
        self.szSpInteractive:Destroy()
        self.szSpInteractive = nil
    end

    if self.ytksSpInteractive then
        self.ytksSpInteractive:Destroy()
        self.ytksSpInteractive = nil
    end

    if self.ytksJxInteractive then
        self.ytksJxInteractive:Destroy()
        self.ytksJxInteractive = nil
    end

    if self.ytksSp3Interactive then
        self.ytksSp3Interactive:Destroy()
        self.ytksSp3Interactive = nil
    end

    if self.cxlURInteractive then
        self.cxlURInteractive:Destroy()
        self.cxlURInteractive = nil
    end

    if self.hyzSpInteractive then
        self.hyzSpInteractive:Destroy()
        self.hyzSpInteractive = nil
    end

    if self.matchRankCmp then
        self.matchRankCmp:Destroy()
        self.matchRankCmp = nil
    end
    GameModules.ModelMgr:GetModel(EModelType.Room):ClearInGameData()
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnDestroy()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end

end

function M:OnClickGMBtn()
    UIHelper.ShowView(UIViewDef.GM)
end

function M:RefershDesignArrow(isShow)
    isShow = true
    if isShow then
        --TODO 方案切换按钮显示 拿到当前方案数据
        self.uiElemsBinder.leftDesignArrow:SetActive(true)
        self.uiElemsBinder.rightDesignArrow:SetActive(true)
        if self.designArrowTimer then
            self.designArrowTimer:Stop()
            self.designArrowTimer = nil
        end
        self.designArrowTimer = self.timerTable:Append(function()
            self.uiElemsBinder.leftDesignArrow:SetActive(false)
            self.uiElemsBinder.rightDesignArrow:SetActive(false)
        end,3.5,1)
    else
        self.uiElemsBinder.leftDesignArrow:SetActive(false)
        self.uiElemsBinder.rightDesignArrow:SetActive(false)

    end
end

function M:OnClickRole(go, is_play_login_sound, is_toggle_hand,isStopMatching)
    local hallDiyDesignData = self.hallDiyDesignModel:GetCurHallDiyDesignData();
    local role_id = hallDiyDesignData.roleID
    local skin_id = hallDiyDesignData.skinID
    local model = hallDiyDesignData.model
    if not is_toggle_hand then
        if GameModules.UIMgr:IsViewShow(UIViewDef.Matching.viewName) then
            CommonHelper.GameFlowLog("match_character_click")
        else
            CommonHelper.GameFlowLog("homepage3_character_click")
        end
    end
    if is_play_login_sound then
        --触发登录交互
        if role_id == EnumDefine.SpecialRole.MiXiao then
            self.trigger_sound_key = string.format("%s_%s_%s",role_id,skin_id,0)
        else
            self.trigger_sound_key = string.format("%s_%s_%s",role_id,skin_id,model)
        end
        self.hallDiyDesignModel:SetTriggerSoundKey(self.trigger_sound_key)
        self.spineInteractive:TriggerLogin(role_id,skin_id,model)
    else
        local part
        if skin_id == 1002206 and self.bupoUrSpineInteractive then
            part = self.bupoUrSpineInteractive:TriggerClick(go,role_id,skin_id,model)
        else
            part = self.spineInteractive:TriggerClick(go,role_id,skin_id,model)
        end
        if part and part ~= EnumDefine.BodyPartType.Other then
            if self.threePieces then
                self.threePieces:Reset()
            end
        end
    end

    if go ~= nil then
        GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskAction.RoleClick)
    end
end

function M:OnClickSkinGameTrigger(go,skin_id,roleBinder)
    self.spineInteractive:TriggerSkinGame(skin_id,roleBinder)
end

function M:OnClickTriggerMechanism(go,skin_id,roleGo)
    self.spineInteractive:TriggerMechanism(skin_id,roleGo)
end

function M:OnClickMingtanClick(go)
    if self.live2dHallBg then
        CommonHelper.GameFlowLog("scene_jiezhiyuan_change_click")
        csharp.PlayerPrefs.SetInt(PrefsKey.hall_bg_state_25010, 0)
        local ele =  CommonHelper.GetUIElemBinder(self.live2dHallBg)
        ele.mingtanBg:SetActive(true)
        ele.xianshiBg:SetActive(true)
        ele.animator:Play("HallBgSwitch_Bai",0,0)
    end
end

function M:OnClickXianshiClick(go)
    if self.live2dHallBg then
        CommonHelper.GameFlowLog("scene_jiezhiyuan_change_click")
        csharp.PlayerPrefs.SetInt(PrefsKey.hall_bg_state_25010, 1)
        local ele =  CommonHelper.GetUIElemBinder(self.live2dHallBg)
        ele.mingtanBg:SetActive(true)
        ele.xianshiBg:SetActive(true)
        ele.animator:Play("HallBgSwitch_Hei",0,0)
    end
end

function M:OnHallBgStateChange(bgId,state,bgTimeState)
    if self.live2dHallBg or self.swimBgSpineInteractive then
        if bgId == 25010 then
            local ele =  CommonHelper.GetUIElemBinder(self.live2dHallBg)
            local isXianShi = state == 0
            ele.mingtanBg:SetActive(not isXianShi)
            ele.xianshiBg:SetActive(isXianShi)
        elseif bgId == 25017 then
            if self.swimBgSpineInteractive then
                self.swimBgSpineInteractive:RefershBgState(nil,nil,nil,bgTimeState)
            end
        end
    end
end

function M:OnClickRightDesignArrow()
    CommonHelper.GameFlowLog("homepage3_lobby_plan_switch")
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    hallDiyDesignModel:OnChangeDesignInfo()
    Event.Brocast(InternalEvt.SHOW_HALL_DESIGN_CHANGE,true)
end

function M:OnClickLeftDesignArrow()
    CommonHelper.GameFlowLog("homepage3_lobby_plan_switch")
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    hallDiyDesignModel:OnChangeDesignInfo(true)
    Event.Brocast(InternalEvt.SHOW_HALL_DESIGN_CHANGE,true)
end

function M:OnClickDisableInter()
    if self.spineInteractive then 
        self.spineInteractive:DisableInterAccordingLevel()
    end
end

function M:OnReadStageClassifiles(data,req_data)
    --打开匹配界面
    if not UIHelper.IsViewShow(UIViewDef.Matching) then
        --打开段位战界面
        if req_data and req_data.from_match then
            return
        end
        self.timerTable:Append(function()
            local showeds = GameModules.UIMgr:GetShowedView()
            local count = 0 
            for view_name,v in pairs(showeds) do
                if v:IsShowed() and view_name ~= "MatchingView" and view_name ~= "HallMainView" and (v:GetUILayer() == UILAYER.MIDLE or v:GetUILayer() == UILAYER.DEFUALT) then
                    count = count + 1
                end
            end
            if count >= 1 then
                return 
            end
            self.uiElemsBinder.msgBg:SetActive(false)
            self.matching_scroll_aim = true
            self.uiElemsBinder.hallAnimator:Play("Bg2_Scroll_Out")
            self.uiElemsBinder.roleAnimator:Play("RoleNode_Scroll_Left")
            UIHelper.ShowView(UIViewDef.Matching, true,nil,false,nil,nil,EnumDefine.RollAimType.ToIn)
        end,0,1)
    end
end

function M:OnCMDRoomReconnect(data)

end

function M:OnCMDInGame(data)
    if not FunctionUtil.IsLuaNil(data.room_id) then
        --请求进入房间
        GameModules.ModelMgr:GetModel(EModelType.Room):ReqReconnect()
    end
end

function M:UpdateBg(data,bgTimeState)
    --7-19
    local curDateTime = csharp.DateTime.Now
    local res_name = "homepage_img_bg"
    local Hour = curDateTime.Hour
    local is_show_snow_effect = false
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local homeData = self.hallDiyDesignModel:GetCurHallDiyDesignData()
    if data then homeData = data end
    local curEffInfo,curHallBgInfo
    for i,v in pairs(homeData.items) do
        if v.ItemType == EnumDefine.ItemType.HallBg then
            curHallBgInfo = v
        elseif v.ItemType == EnumDefine.ItemType.SceneEffect then
            curEffInfo = v
        end
    end
    --特效
    local scene_eff_id = curEffInfo.ItemID
    if scene_eff_id ~= nil then
        local item_cfg = Configuration.item_config[scene_eff_id]
        if item_cfg.res_name ~= nil and item_cfg.res_name ~= "" then
            local res_name = item_cfg.res_name
            if self.bg_effect_id ~= nil then
                self.uiPlayEffectCmpt:DestroyEffect(self.bg_effect_id)
            end
            local tmpEffectID = self.uiPlayEffectCmpt:PlayEffectWithParent(EResType.Effect, res_name, self.uiElemsBinder.effectNode, 0)
            self.bg_effect_id = tmpEffectID
        else
            if self.bg_effect_id ~= nil then
                self.uiPlayEffectCmpt:DestroyEffect(self.bg_effect_id)
                self.bg_effect_id = nil
            end
        end
    else
        if self.bg_effect_id ~= nil then
            self.uiPlayEffectCmpt:DestroyEffect(self.bg_effect_id)
            self.bg_effect_id = nil
        end
    end

    --下雪特效 e2d_hall_snow
    -- if is_show_snow_effect then
    --     if self.bg_effect_id == nil then
    --         self.uiPlayEffectCmpt:DestroyEffect(self.bg_effect_id)
    --     end
    --     local tmpEffectID = self.uiPlayEffectCmpt:PlayEffectWithParent(EResType.Effect, "e2d_hall_snow", self.uiElemsBinder.effectNode, 0)
    --     self.bg_effect_id = tmpEffectID
    -- end

    if self.swimBgSpineInteractive then
        self.swimBgSpineInteractive:Destroy()
        self.swimBgSpineInteractive = nil
    end
    if self.inner_bg_front_go then
        UITools.RemoveSelfClickHandle(self, self.inner_bg_front_go)
        FunctionUtil.destroy(self.inner_bg_front_go)
        self.inner_bg_front_go = nil
    end
    --背景
    local wear_skin_id = homeData.skinID
    local cover_cfg =  EnumDefine.Skin2HallBg[wear_skin_id]
    --背景分为live2D背景和普通背景，动态背景没有黑白天区分
    local hall_bg_id = curHallBgInfo.ItemID
    local isLive2dBg = GameHelper.IsLive2dBg(hall_bg_id)
    if (isLive2dBg and cover_cfg == nil) or (isLive2dBg and homeData.is2D) then
        if self.live2dHallBg then
            UITools.RemoveSelfClickHandle(self, self.live2dHallBg)
            FunctionUtil.destroy(self.live2dHallBg)
            self.live2dHallBg = nil
        end
        if self.inner_go then
            UITools.RemoveSelfClickHandle(self, self.inner_go)
            FunctionUtil.destroy(self.inner_go)
            self.inner_go = nil
        end
        if hall_bg_id == 25010 then --冥滩
            local prefab = GameModules.ResMgr:LoadPrefab(EResType.HallBgPrefabs,"MintanSpecialHallBg")
            local go = FunctionUtil.newObject(prefab,self.uiElemsBinder.bg.transform)
            self.live2dHallBg = go
            local ele =  CommonHelper.GetUIElemBinder(self.live2dHallBg)
            if ele.mingtanClick and ele.xianshiClick then
                UITools.AddSelfClickHandle(self, ele.mingtanClick, self.OnClickMingtanClick)
                UITools.AddSelfClickHandle(self, ele.xianshiClick, self.OnClickXianshiClick)
            end
            local isShowXianShi = csharp.PlayerPrefs.GetInt(PrefsKey.hall_bg_state_25010, 0) == 0
            ele.mingtanBg:SetActive(not isShowXianShi)
            ele.xianshiBg:SetActive(isShowXianShi)
            self.uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EnumDefine.AtlasName.HallBg, "homepage_live2d_mintan",false,self.uiElemsBinder.bg);
            self.uiElemsBinder.bg:SetNativeSize()
            return
        elseif hall_bg_id == 25017 then --温泉
            self.swimBgSpineInteractive = SwimBgSpineInteractive.new(self.uiElemsBinder.bg.transform,self.uiElemsBinder.bgFrontRoot.transform,self)
            if bgTimeState ~= nil then
                self.swimBgSpineInteractive:RefershBgState(nil,nil,nil,bgTimeState)
            end
            self:ChangeBgTimer()
            return
        end
    else
        if self.live2dHallBg then
            UITools.RemoveSelfClickHandle(self, self.live2dHallBg)
            FunctionUtil.destroy(self.live2dHallBg)
            self.live2dHallBg = nil
        end
    end

    if hall_bg_id == 25021 and (cover_cfg == nil or homeData.is2D ) then
        if self.matchRankCmp == nil then
            local rank_panel = self.prefabLoader:Load(EResType.UI,"MatchRankInfoPanel")
            local go = FunctionUtil.newObject(rank_panel, self.uiElemsBinder.bg.transform)
            self.matchRankCmp =  MatchRankCmp.new(go,self.uiResLoaderCmptCache,go) 
        end
    else
        if self.matchRankCmp then
            self.matchRankCmp:Destroy()
            self.matchRankCmp = nil
        end
    end

    local is_night = false
    if hall_bg_id ~= nil then
        local item_cfg = Configuration.item_config[hall_bg_id]
        if item_cfg.res_name ~= nil and item_cfg.res_name ~= "" then
            res_name = item_cfg.res_name
        end
    end
    local curTimeSetValue = self.hallDiyDesignModel:GetTimeSetValue(homeData)
    if bgTimeState then
        curTimeSetValue = bgTimeState
    end
    if curTimeSetValue == 0 then
        if Hour <= 7 or Hour >= 19 then
            res_name = res_name .. "_night"
            is_night = true
        end
    elseif curTimeSetValue == 1 then
        is_night = false
    elseif curTimeSetValue == 2 then
        res_name = res_name .. "_night"
        is_night = true
    end
    
    --如果穿了1000905这个皮肤，这个背景要换掉
    local wear_skin_id = homeData.skinID
    local cover_cfg =  EnumDefine.Skin2HallBg[wear_skin_id]
    if cover_cfg and homeData.is2D == false then
        res_name = cover_cfg.cover_bg
        if wear_skin_id == 1002206 then --不破UR有两套背景
            if homeData.model == 1 then
                res_name = res_name .. "_2"
            end
        end
        if self.inner_bg_front_go then
            UITools.RemoveSelfClickHandle(self, self.inner_bg_front_go)
            FunctionUtil.destroy(self.inner_bg_front_go)
            self.inner_bg_front_go = nil
        end
        --新增UR纯背景上面的UI 层级为角色前面
        if cover_cfg and cover_cfg.inner_bg_front_spine then
            local inner_prfab = self.prefabLoader:Load(EResType.NormalSpine, cover_cfg.inner_bg_front_spine)
            self.inner_bg_front_go = FunctionUtil.newObject(inner_prfab, self.uiElemsBinder.roleNode)
            self.inner_bg_front_go.transform:SetAsLastSibling()
        end

        if wear_skin_id == 1005005 then
            local state = self.cxlURInteractive:GetStage()
            if state == 2 then
                res_name = res_name .. "_2"
            end
            -- self.cxlURInteractive:SetFontSpine(self.inner_bg_front_go)
        end
    else
        if self.inner_bg_front_go then
            UITools.RemoveSelfClickHandle(self, self.inner_bg_front_go)
            FunctionUtil.destroy(self.inner_bg_front_go)
            self.inner_bg_front_go = nil
        end
    end

    Event.Brocast(InternalEvt.hallBgChange,res_name,is_night)
    self.uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EnumDefine.AtlasName.HallBg, res_name,true,self.uiElemsBinder.bg)
    self.uiElemsBinder.bg:SetNativeSize()

    if cover_cfg and (cover_cfg.inner_spine or cover_cfg.inner_ui) then
        if self.inner_go then
            UITools.RemoveSelfClickHandle(self, self.inner_go)
            FunctionUtil.destroy(self.inner_go)
            self.inner_go = nil
        end
        
        if homeData.is2D == false then
            if cover_cfg.inner_spine then
                local inner_prfab = self.prefabLoader:Load(EResType.NormalSpine, cover_cfg.inner_spine)
                self.inner_go = FunctionUtil.newObject(inner_prfab, self.uiElemsBinder.bg.transform)
            elseif cover_cfg.inner_ui then
                local inner_prfab = self.prefabLoader:Load(EResType.HallBgPrefabs, cover_cfg.inner_ui)
                self.inner_go = FunctionUtil.newObject(inner_prfab, self.uiElemsBinder.bg.transform)
            end
        end

        if wear_skin_id == 1005005 then
            self.cxlURInteractive:SetBackSpine(self.inner_go)
        end

        if cover_cfg.binder_trigger and self.inner_go then 
            local ele =  CommonHelper.GetUIElemBinder(self.inner_go)
            if self.roleGo then
                local roleBinder = CommonHelper.GetUIElemBinder(self.roleGo)
                if roleBinder then
                    if cover_cfg.binder_trigger then
                        roleBinder[cover_cfg.binder_trigger] = nil
                        roleBinder[cover_cfg.binder_trigger] = ele[cover_cfg.binder_trigger]
                        roleBinder.triggerBinder = ele
                    end
                    if ele.trigger then
                        UITools.AddSelfClickHandle(self, ele.trigger, self.OnClickSkinGameTrigger,wear_skin_id,roleBinder)
                    end
                    if ele.triggerMechanism then
                        UITools.AddSelfClickHandle(self, ele.triggerMechanism, self.OnClickTriggerMechanism,wear_skin_id,self.roleGo)
                    end
                else
                    local a = 1
                end
            end
        
        end   
    else
        if self.inner_go then
            UITools.RemoveSelfClickHandle(self, self.inner_go)
            FunctionUtil.destroy(self.inner_go)
            self.inner_go = nil
        end
    end
    self:ChangeBgTimer(homeData)
end


function M:ChangeBgTimer(aimHomeData)
    local homeData = aimHomeData or self.hallDiyDesignModel:GetCurHallDiyDesignData()
    local curTimeSetValue = self.hallDiyDesignModel:GetTimeSetValue(homeData)
    if self.change_bg_timer ~= nil then
        self.change_bg_timer:Stop()
    end
    if curTimeSetValue == 0 then
        local curDateTime = csharp.DateTime.Now
        local next_change_m = 0
        local Hour = curDateTime.Hour
        if Hour < 7 then
            next_change_m = (6 - Hour) * 60 + (60 - curDateTime.Minute)
        elseif Hour < 19 then
            next_change_m = (18 - Hour) * 60 + (60 - curDateTime.Minute)
        else
            next_change_m = (23 - Hour + 7) * 60 + (60 - curDateTime.Minute)
        end
        self.change_bg_timer = Timer.New(self.UpdateBg, next_change_m * 60, 1, false, self)
        self.change_bg_timer:Start()
    end
end

function M:OnUpdateRoleInfo(data, req_data)
    self:OnChangeRoleTimer()
end

function M:OnUserHomePage(isSyncInGame)
    if isSyncInGame or (self.curUseHomePageId and not self.hallDiyDesignModel:IsCurUseHallDiyDesignById(self.curUseHomePageId)) then
        self:OnChangeRoleTimer()
        self:UpdateBg()
    else
        self:UpdateRoleScaleAndPos()
        self:UpdateBg()
    end
end

function M:OnCmdCrossDayAutoLogin()
    local showeds = GameModules.UIMgr:GetShowedView()
    local count = 0
    for view_name,v in pairs(showeds) do
        if v:IsShowed() and view_name ~= "GMNewView" and view_name ~= "LiveModelTagView"  then
            count = count + 1
        end
    end

    --确保玩家只停留在主界面
    if count <= 1 and (not self.matching_scroll_aim) then
        UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.DATE_CHANGE_REMIND, function()
            SoundManager.StopAudioByType(SoundType.Voice)
            ServerConnecter.StopConnect()
            GameModules.ModelMgr:GetModel(EModelType.Login):SetLastLoginType(EnumDefine.UserTokenType.Unknown)
            GameModules.ProceMgr:ChangeProce(EProceStateType.Login)
        end, nil, nil, i18NStr.COMMON_NAME_QUEREN,nil,true,true,nil,nil,nil,true)
    end
end

function M:OnGuideEnd()
    self.playerModel:SetGuideState()
    self:OnChangeRoleTimer()
end

function M:OnEquipItem(data, req_data)
    if req_data.itemID ~= nil then
        local item_cfg = Configuration.item_config[req_data.itemID]
        if item_cfg ~= nil and (item_cfg.type == EnumDefine.ItemType.HallBg or item_cfg.type == EnumDefine.ItemType.SceneEffect) then
            self:UpdateBg()
        end
    end
end

function M:OnUserEquip(data, req_data)
    self:UpdateBg()
end

function M:OnApplicationPause(isPause)
    log("hall view OnApplicationPause %s", isPause)
    -- if isPause then
    --     if self.change_banner_timer ~= nil then
    --         self.change_banner_timer:Stop()
    --         self.change_banner_timer = nil
    --     end
    -- else
    --     if self.change_banner_timer ~= nil then
    --         self.change_banner_timer:Stop()
    --         self.change_banner_timer = nil
    --     end
    --     self.change_banner_timer = self.timerTable:Append(self.OnChangeBanner, 10, -1, self)
    -- end
    if not isPause then
        --检测是否有copy友人房信息
        -- if not CommonHelper.CheckClipborad() then
        --     if csharp.Application.isMobilePlatform then
        --         CommonHelper.CheckDeepLink()
        --     end
        -- end
    end
end

function M:OnDeeplinkActive()
    --检测是否有copy友人房信息
    if csharp.Application.isMobilePlatform then
        CommonHelper.CheckDeepLink()
    end
end

function M:OnViewClose(viewName,fullScreen)
    local showeds = GameModules.UIMgr:GetShowedView()
    local count = 0
    for view_name,v in pairs(showeds) do
        if v:IsShowed() and view_name ~= "GMNewView" and view_name ~= "MatchingStatusView" and view_name ~= "LiveModelTagView" and view_name ~= "TxtTipsView" and view_name ~= "GuideGameView" then
            count = count + 1
        end
    end
    if (((viewName == "RoleNewView" or viewName == "DecoratDesignView") and UIHelper.IsViewShow(UIViewDef.Matching) or count <= 1)) and self.playerModel:GetChangeRoleState() and fullScreen then
        self:OnClickRole(nil, true,nil,true)
        self.playerModel:ClearChangeRoleState()
    end

    --InternalEvt.on_hall_return_pop 新增弹窗事件，注意，此处需要控制事件Brocast只能触发一次
    --回到主界面的时候检测每日签到界面

    if count <= 1 and (not self.matching_scroll_aim) then
      
        self:TryTriggerLoginSound()
        Event.Brocast(InternalEvt.on_hall_return_pop,
                {EnumDefine.HallReturnPopType.Sign,EnumDefine.HallReturnPopType.CustomerWin,EnumDefine.HallReturnPopType.NewUserGift})
    end

    --当有界面关闭的时候
    if viewName == "MatchingView"  then
        if self.matching_scroll_aim then
            self.matching_scroll_aim = false
            if count <= 1 then
                --self:CheckSignOpen()
                --self:TryPopNewUserGift()
                Event.Brocast(InternalEvt.on_hall_return_pop, {EnumDefine.HallReturnPopType.Sign,EnumDefine.HallReturnPopType.NewUserGift})
            end
            return
        end
    end

    if viewName == "LiveModelTagView" then
        if self.matching_scroll_aim then
            self.matching_scroll_aim = false
            if count <= 1 then
                --self:CheckSignOpen()
                Event.Brocast(InternalEvt.on_hall_return_pop, {EnumDefine.HallReturnPopType.Sign})
            end
            return
        end
    end


    local show_ab_test = false
    local state = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.AbtestGuidePoint)
    if state and count <= 1 then
        self.guideModel:StartSpecialGuide(4004)
        self.redDotModel:SetRedDot(EnumDefine.RedPointEnum.AbtestGuidePoint,false)
        self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.AbtestGuidePoint})    
        show_ab_test = true
    end

    local club_state = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.ClubGuide)
    if club_state and count <= 1 then
       self:TryPopClubGuide()  
    end

    -- 是否是全屏界面
    if (not fullScreen) then
        return
    end

    if count <= 1 and (not self.matching_scroll_aim) then
        --播放入场动画
        self.uiElemsBinder.hallAnimator:Play("")
        self.uiElemsBinder.hallAnimator:Play("HallPanel_NormalIn")
        self.uiElemsBinder.roleAnimator:Play("")
        self.uiElemsBinder.roleAnimator:Play("RoleNode_Normal")
    end

    --段位战点击指引触发？
    if count <= 1 and self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.RankGuideEnter) then
        self.uiElemsBinder.rankGuideEnter:SetActive(true)
    end
end

function M:OnReadyViewShow(fullScreen,viewName)
    if fullScreen and viewName ~= "MatchingView" and viewName ~= "HallMainView" then
         self.spineInteractive:DisableInterAccordingLevel()
    end
end

function M:CheckSignOpen()
    if self.activityModel.is_nextday_popup then-- or self.activityModel.loginSignActivityId then
        --self.activityModel.is_nextday_popup = false
        local activity_data = self.activityModel:GetActivityData(EnumDefine.ActivityType.Sing)
        if activity_data then
            UIHelper.ShowView(UIViewDef.SignPop, activity_data)
        end
        --activityModel:receiveSignAward(activityModel.nextday_sign_activityId, nil, EnumDefine.AwardType.All)
    end
end

function M:TryPopNewUserGift()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    if activityModel.popNewUserGift then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.NewPoolGift)
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local playerId = playerModel:GetUserID()
        csharp.CryptoPrefs.SetInt("newUserPop_gift"..playerId,1)
        activityModel.popNewUserGift = false
    end
end

function M:TryPopCustomerWin()
    local popModel = GameModules.ModelMgr:GetModel(EModelType.HallPopModel)
    if popModel:GetPopCustomWinShow() then
        local redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
        local is_pop = redDotModel:GetRedDotState(EnumDefine.RedPointEnum.SeniorAssistant)
        if is_pop then
            UIHelper.ShowView(UIViewDef.CustomerService)
        end
        popModel:SetPopCustomWinShow(false)
    end
end

function M:OnMatchingClose(is_from_hall,bubble_data)
    if is_from_hall then
        self.uiElemsBinder.hallAnimator:Play("Bg2_Scroll_In")
        self.uiElemsBinder.roleAnimator:Play("RoleNode_Scroll_Right")
    else
        --//这里恢复气泡
        if is_from_hall == false and bubble_data.left_time > 0 then
            self.spineInteractive:SetBubbleInfo(bubble_data)
        end
    end
end

function M:OnPlayHallAnimator(type)
    if type == 1 then
        self.uiElemsBinder.hallAnimator:Play("HP_MenuPreview_Into")
        self.uiElemsBinder.roleAnimator:Play("RoleNode_Scroll_ZoomUp")
    else
        self.uiElemsBinder.hallAnimator:Play("HP_MenuPreview_Return")
        self.uiElemsBinder.roleAnimator:Play("RoleNode_ZoomDown")
    end
end

function M:TriggerInter()
    if self.spineInteractive then
        self:OnClickRole(self.roleGo)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

function M:OnClickClose()
    if self.LCView.isHideView then
        self.LCView:OnClickEventMask()
        return
    end
    UIHelper.ShowView(UIViewDef.ReconnectConfirm,i18NStr.PC_CLOSE_DOUBLECHECK_TEXT, function()
        UnityEngine.Application.Quit()
    end)
end

return M
