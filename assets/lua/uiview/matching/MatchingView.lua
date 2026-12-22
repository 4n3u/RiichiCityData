--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/5/31 16:39:40
    Comment: 段位匹配中界面
]]
local TimerTable             = require "Common/TimerTable"
local MultiToggleComp        = require "UIView/Common/MultiToggleComp"
local UIViewBase             = require "Modules/UIView/UIViewBase"
local PrefabLoader           = require "Modules/Resource/PrefabLoader"
local AutoMsgBox             = require "UIView/Common/AutoMsgBox"
local SpineInteractive       = require "UIView/Common/SpineInteractive"
local PracticePreparationBtn = require "UIView/Guide/PracticePreparationBtn"
local BuPoURSpineInteractive = require "UIView/Common/BuPoURSpineInteractive"
local SwimBgSpineInteractive = require "UIView/Common/SwimBgSpineInteractive"
local CxlURInteractive       = require "UIView/Common/CxlURInteractive"
local TaiWanMatchCmp         = require "UIView/TaiWanRank/TaiWanMatchCmp"
local MatchRankCmp           = require "UIView/Common/MatchRankCmp"

local M = class(UIViewBase)
local aim_times = 20
local idx_to_statge_event_cfg = 
{
    [1] = "ranked_match_$C_star_east_click",
    [2] = "ranked_match_$C_star_east_click",
    [3] = "ranked_match_$C_star_east_click",
    [4] = "ranked_match_$C_star_east_click",
    [5] = "ranked_match_$C_star_east_click",
    [6] = "ranked_match_$C_star_east_click",
    [7] = "ranked_match_$C_star_east_click",
    [8] = "ranked_match_$C_star_east_click"
}

local idx_to_statge_event_cancel_cfg = 
{
    [1] = "ranked_match_$C_star_east_cancel",
    [2] = "ranked_match_$C_star_hanchan_cancel",
    [3] = "ranked_match_$C_moon_east_cancel",
    [4] = "ranked_match_$C_moon_hanchan_cancel",
    [5] = "ranked_match_$C_sun_east_cancel",
    [6] = "ranked_match_$C_sun_hanchan_cancel",
    [7] = "ranked_match_$C_galaxy_east_cancel",
    [8] = "ranked_match_$C_galaxy_hanchan_cancel"
}
local idx_to_statge_event_limit_cfg = 
{
    [1] = "ranked_match_$C_star_east_limit",
    [2] = "ranked_match_$C_star_hanchan_limit",
    [3] = "ranked_match_$C_moon_east_limit",
    [4] = "ranked_match_$C_moon_hanchan_limit",
    [5] = "ranked_match_$C_sun_east_limit",
    [6] = "ranked_match_$C_sun_hanchan_limit",
    [7] = "ranked_match_$C_galaxy_east_limit",
    [8] = "ranked_match_$C_galaxy_hanchan_limit"       
}
local idx_to_statge_event_explanation_cfg = 
{
    [1] = "ranked_match_$C_star_east_explanation",
    [2] = "ranked_match_$C_star_hanchan_explanation",
    [3] = "ranked_match_$C_moon_east_explanation",
    [4] = "ranked_match_$C_moon_hanchan_explanation",
    [5] = "ranked_match_$C_sun_east_explanation",
    [6] = "ranked_match_$C_sun_hanchan_explanation",
    [7] = "ranked_match_$C_galaxy_east_explanation",
    [8] = "ranked_match_$C_galaxy_hanchan_explanation"
}

local role_click_sounds = {
    5004, 5005, 5006
}

local tab_clolors = {
    Color.New(255/255, 255/255, 255/255, 1),
    Color.New(209/255, 225/255, 246/255, 1),
}
local cache_vec2 = Vector2.New(0, 0)
local idx_to_statge_cfg = GameModules.ModelMgr:GetModel(EModelType.Lobby):GetIdxToStageCfg()
local GetMatchItemInPage = GameModules.ModelMgr:GetModel(EModelType.Lobby):GetMatchItemInPageFun()
local IndexToItem =  GameModules.ModelMgr:GetModel(EModelType.Lobby):IndexToItemFun()
local player_count_to_idx = {
    [4] = 1,
    [3] = 2,
}
local idx_to_player_count = {
    [1] = 4,
    [2] = 3,
}
--雀感提升 播放的语音
local feel_value_sound_cfg = {
    [1] = {5010,5011}
}

local starGameLog = {
    "match_star_click",
    "match_star_moon",
    "match_star_sun",
    "match_star_galaxy",
}

local initMsgBgPos

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.timerTable = TimerTable.new()
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.uiPlayEffectCmpt = self:GetComponent(EUIComponentType.PlayEffect)
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.prefabLoader = PrefabLoader.new()
    self.autoMsgBox = nil
    self.spineInteractive = nil
    self.bupoUrSpineInteractive2 = nil
    self.stageBinders = {}
    for _, matchGo  in ipairs(uiElemsBinder.matchList) do
        local elemsBinder = CommonHelper.GetUIElemBinder(matchGo)
        self.stageBinders[_] = elemsBinder
        elemsBinder.matchingHeader:SetActive(false)
    end
    self.stage3PBinders = {}
    for _, matchGo in ipairs(uiElemsBinder.matchList3P) do
        local elemsBinder = CommonHelper.GetUIElemBinder(matchGo)
        self.stage3PBinders[_] = elemsBinder
        elemsBinder.matchingHeader:SetActive(false)
    end
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity);
    self.multi_tab = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.feelBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.feelNode)
    self.topShowBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.rTPanel)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type CreditSystemModel
    self.creditSystemModel = GameModules.ModelMgr:GetModel(EModelType.CreditSystemModel)
    ---@type RedDotModel
    self.redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    self.run_cor = nil
    self.show_feel = nil
    self.expand_info = {
        [4] = nil,
        [3] = nil
    }
    self.form_hall = false
    self.roleGo = nil
    self.select_tab_idx = 1
    self.lock_aim_cor = nil
    self.is_come_back_expand = false
    self.click_close = false
    self.inner_go = nil
    self.bg_effect_id = nil
    self.click_wait_time = 0
    self.disable_req_data = false
    self.matchRankCmp = nil
 
    self.practicePreparationBtn = PracticePreparationBtn.new(uiElemsBinder.practicePreparationBtn)
    self.trigger_guide_time = 0
    local state = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.NewerStagePoint)
    if state then
        self.trigger_guide_time = os.time()
    end

    --台麻段位战
    self.taiwanMatchCmp = TaiWanMatchCmp.new(uiElemsBinder.taiWanNode,self.uiResLoaderCmptCache,self)
end

function M:OnClickRBg(go )
    local eventStr = UIHelper.CreateEventKey("rate_click");
    CommonHelper.GameFlowLog(eventStr);
end

function M:OnClickStageBg(go )
    local eventStr = UIHelper.CreateEventKey("dan_click");
    CommonHelper.GameFlowLog(eventStr)
    --打开晋升之路
    UIHelper.ShowView(UIViewDef.PromotionInfo)
    CommonHelper.GameFlowLog("match_dan_click")
end

function M:OnClickNewerBook()
    UIHelper.ShowView(UIViewDef.NewbieAreaMajhongUpgradeStarted,2,false,true)
    CommonHelper.GameFlowLog("match_newbie_click") 
end

function M:OnInitChildView()
    local tmpUIElemsBinder = self.uiElemsBinder
    self:CreateChildView(nil, UISubViewDef.TopCurrency, tmpUIElemsBinder.rTPanel)
    local rtBinder = CommonHelper.GetUIElemBinder(tmpUIElemsBinder.rTPanel);
end

function M:GetStageData(stageType, round, player_count)
    local classiflesData = GameModules.ModelMgr:GetModel(EModelType.Lobby):GetStageClassifies()
    for _, data in ipairs(classiflesData) do
        if data.stageType == stageType and data.round == round and data.playerCount == player_count then
        return data
        end
    end
end

--[[
    disable_req_data:大厅点击进来的是不用在请求的
    stage_type:段位战类型
]]

function M:OnShow(disable_req_data, player_count,show_feel,stage_type,round,roll_aim_type,is_tw)

    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.playerModel = playerModel

   
    CommonHelper.GameFlowLog("match_display");
    local uiElemsBinder = self.uiElemsBinder
    self:ShowAllChildView()
    self.show_feel = true

    self.disable_req_data = disable_req_data
    if not disable_req_data then
        GameModules.ModelMgr:GetModel(EModelType.Lobby):readStageClassifies(true)
    end

    is_tw = is_tw or playerModel:GetIsSelectTaiWan()

    if roll_aim_type ~= nil  then
        self.form_hall = true
        local aim_t = 0
        if roll_aim_type == EnumDefine.RollAimType.ToInQuick then
            aim_t = 1
            self.is_come_back_expand = true
            self.click_wait_time = os.time()
        end

        if is_tw then
            uiElemsBinder.matchingAnim:Play("MatchingPanel_TaiwanNode_In",0,aim_t)
        else
            uiElemsBinder.matchingAnim:Play("MatchingPanel_In",0,aim_t)
        end

      
    else
        self.form_hall = false
        uiElemsBinder.matchingAnim:Play("MatchingPanel_commonOpen")
    end

    player_count = player_count or playerModel:GetSelectPlayerCount()
    local idx = player_count_to_idx[player_count]
    self.select_tab_idx = idx

    if GameParam.IsOpenTaiWanMatch then
        --如果选了台麻，这里要切换到台麻
        if is_tw then
            self.taiwanMatchCmp:OnClickSwitch()
        else
            self.taiwanMatchCmp:NormalSelect()
        end
    end


    self:UpdateData()
    self:UpdateStageItems()
    local role_id = playerModel:GetHallRoleID()
    local useSkinID = playerModel:GetHallSkinID()
    local useModel = playerModel:GetHallModel()

    if not self.form_hall then
        ---@type HallDiyDesignModel
        local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
        local homeData = hallDiyDesignModel:GetCurHallDiyDesignData()
        if homeData.isVice then
            if homeData.viceIs2D then
                UIHelper.LoadRoleImg(homeData.viceRoleID, homeData.viceSkinID,homeData.viceModel, self.uiResLoaderCmptCache, self.uiElemsBinder.role2DImg2, EnumDefine.ShowRolePanel.Hall)
                self.uiElemsBinder.role2DImg2.gameObject:SetActive(true)
                self.initRoleScale2 = Vector3.New(1, 1, 1)
            else
                self.uiElemsBinder.role2DImg2.gameObject:SetActive(false)
                local resName = CommonHelper.GetSpineResName(homeData.viceRoleID,homeData.viceSkinID,homeData.viceModel)
                local role_prfab = self.prefabLoader:Load(EResType.Spine, resName)
                self.roleGo2 = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleImg2)
                self.initRolePos2 = self.roleGo2.transform.localPosition
                self.initRoleScale2 = self.roleGo2.transform.localScale
            end
        end
        if homeData.is2D then
            UIHelper.LoadRoleImg(role_id, useSkinID,useModel, self.uiResLoaderCmptCache, self.uiElemsBinder.role2DImg, EnumDefine.ShowRolePanel.Hall)
            self.uiElemsBinder.role2DImg.gameObject:SetActive(true)
            self.initRoleScale = Vector3.New(1, 1, 1)
            self:UpdateRoleScaleAndPos2D()
        else
            self.uiElemsBinder.role2DImg.gameObject:SetActive(false)
            local resName = CommonHelper.GetSpineResName(role_id,useSkinID,useModel)
            local role_prfab = self.prefabLoader:Load(EResType.Spine, resName)
            self.roleGo = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleImg)
            self.initRolePos = self.roleGo.transform.localPosition
            self.initRoleScale = self.roleGo.transform.localScale
            self:UpdateRoleScaleAndPos();
        end
        if initMsgBgPos == nil then
            initMsgBgPos = self.uiElemsBinder.msgBg.transform.localPosition
        end
        --这里需要更新背景
        local curDateTime = csharp.DateTime.Now
        local res_name = "homepage_img_bg"
        local Hour = curDateTime.Hour
        --self.bagpackModel:GetEquipID(EnumDefine.ItemType.HallBg)
        local hall_bg_id = self.hallDiyDesignModel:GetUseHallBgId()
        if hall_bg_id ~= nil then
            local item_cfg = Configuration.item_config[hall_bg_id]
            if item_cfg.res_name ~= nil and item_cfg.res_name ~= "" then
                res_name = item_cfg.res_name
            end
        end
        local curTimeSetValue = self.hallDiyDesignModel:GetTimeSetValue(homeData)
        if curTimeSetValue == 0 then
            if Hour <= 7 or Hour >= 19 then
                res_name = res_name .. "_night"
            end
        elseif curTimeSetValue == 2 then
            res_name = res_name .. "_night"
        end
        --添加特效
        local curEffInfo = nil
        for i,v in pairs(homeData.items) do
            if v.ItemType == EnumDefine.ItemType.SceneEffect then
                curEffInfo = v
            end
        end

        if curEffInfo then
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
            end
        end

        self.autoMsgBox = AutoMsgBox.new(uiElemsBinder.msgBg,self)
        self.spineInteractive = SpineInteractive.new(self)
        self.spineInteractive:SetAutoMsgBox(self.autoMsgBox)
        self:RefershRoleSpineState(role_id,useSkinID,useModel,true)
        if self.bupoUrSpineInteractive2  then
            self.bupoUrSpineInteractive2:Destroy()
            self.bupoUrSpineInteractive2 = nil
        end
        if useSkinID == 1002206 then
            self.bupoUrSpineInteractive2 = BuPoURSpineInteractive.new(self.roleGo,self)
            self.bupoUrSpineInteractive2:SetSpineInteractive(self.spineInteractive)
        end

        if useSkinID == 1005005 then
            self.cxlURInteractive = CxlURInteractive.new(self.roleGo,self,self.uiResLoaderCmptCache)
            self.cxlURInteractive:SetSpineInteractive(self.spineInteractive)
        end

        self:OnHallBgChange(res_name)
    else
        --self:OnLoadHallBgPrefab(useSkinID)
    end
    if useSkinID == 1003004 then
        if self.form_hall then
            Event.Brocast(InternalEvt.skin_game_trigger_fjsp_close)
        else
            Event.Brocast(InternalEvt.skin_game_trigger_fjsp_close_state)
        end
    end
    UIHelper.ShowView(UIViewDef.MatchingStatus)
    self.timerTable:Append(self.OnUpdateTimer, 20, -1, self, true)
  
    self.multi_tab:SetSelect(idx)
    self.uiElemsBinder.panels[1]:SetActive(false)
    self.uiElemsBinder.panels[2]:SetActive(false)
    self:OnTabChange(idx)
    
    --如果是新手引导，主动展开新星
    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    if pre_proce_type == EProceStateType.Guide then
        stage_type = EnumDefine.StateType.NewStar
        round = EnumDefine.RoundType.East
    end
    
    if stage_type and round then
       local root_idx = GetMatchItemInPage(stage_type,round)
        self:OnClickHeader(nil,root_idx,player_count)
    end
    local feel_data = self.playerModel:GetFeelValueData()
    if feel_data ~= nil then
        self:RefreshFeel()
    end

    --這有個很不好的操作
    --判断有没有签到没有领取的
    local pop,activity_data = self.activityModel:CheckSignHasReward()
    if pop then
        local hallPopModel = GameModules.ModelMgr:GetModel(EModelType.HallPopModel)
        local pop_list = {}
        local item = {}
        item.action = function()
            --UIHelper.ShowView(UIViewDef.Activity, activity_data,true)
            UIHelper.ShowView(UIViewDef.SignPop, activity_data)
        end
        item.info = {pop_type = UIViewDef.Activity.viewName, activity_data = activity_data}
        table.insert(pop_list,item)
        hallPopModel:SetPopActions(pop_list)
    end
    --检测是否有役满对局，跳转到排行榜役满周榜的
    local isYiman = GameModules.ModelMgr:GetModel(EModelType.Broadcast):CheckIsYiman()

    self:UpdateMatchRole()
    Event.Brocast(InternalEvt.SHOW_HALL_DESIGN_CHANGE,false)

    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local roomEndTips = normalGameModel:GetRoomEndTips()
    if roomEndTips then
        normalGameModel:ClearRoomEndTips()
        if not isYiman then
            UIHelper.ShowView(UIViewDef.GuideZhenTingWuYi, roomEndTips)
        end
    end
    self.practicePreparationBtn:Refresh()
    self:RefershTopShow()
    self:TryPlayGuide(is_tw)
end

function M:TryPlayGuide(is_tw)
    
    local state = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.NewerStagePoint)
    if state and (not is_tw) then
        self.guideModel:StartSpecialGuide(4000)
        self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.NewerStagePoint})
        self.redDotModel:SetRedDot(EnumDefine.RedPointEnum.NewerStagePoint,false)
    else
        self.taiwanMatchCmp:TryShowBubbleTip()
    end
end


--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.changeBtn, self.OnClickChangeBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.designBtn, self.OnClickDesignBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleTipsBtn, self.OnClickRuleTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.role2DImg.gameObject, self.OnClickRole)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleEvent, self.OnClickRole)
    UITools.AddSelfClickHandle(self, uiElemsBinder.bg.gameObject, self.OnClickDisableInter)
    UITools.AddSelfClickHandle(self, uiElemsBinder.helpBtn, self.OnClickHelp)
    UITools.AddSelfClickHandle(self, uiElemsBinder.newerBook, self.OnClickNewerBook)
    UITools.AddSelfClickHandle(self, uiElemsBinder.stageBg, self.OnClickStageBg)
    

    for _, elemsBinder in ipairs(self.stageBinders) do
        local cfg_idx = _ * 2
        UITools.AddSelfClickHandle(self, elemsBinder.tipBtn, self.OnClickTipBtn, cfg_idx, 4)
        UITools.AddSelfClickHandle(self, elemsBinder.header, self.OnClickHeader, _, 4)
        UITools.AddSelfClickHandle(self, elemsBinder.childs[1], self.OnClickMathItem, cfg_idx - 1, 4)
        UITools.AddSelfClickHandle(self, elemsBinder.childs[2], self.OnClickMathItem, cfg_idx, 4)
        UITools.AddSelfClickHandle(self, elemsBinder.lock, self.OnClickMaskBtn, cfg_idx - 1, 4)
    end

    for _, elemsBinder in ipairs(self.stage3PBinders) do
        local cfg_idx = _ * 2
        UITools.AddSelfClickHandle(self, elemsBinder.tipBtn, self.OnClickTipBtn, cfg_idx, 3)
        UITools.AddSelfClickHandle(self, elemsBinder.header, self.OnClickHeader, _, 3)
        UITools.AddSelfClickHandle(self, elemsBinder.childs[1], self.OnClickMathItem, cfg_idx - 1, 3)
        UITools.AddSelfClickHandle(self, elemsBinder.childs[2], self.OnClickMathItem, cfg_idx, 3)
        UITools.AddSelfClickHandle(self, elemsBinder.lock, self.OnClickMaskBtn, cfg_idx - 1, 3)
    end

    local topBidner = self.topShowBinder
    UITools.AddSelfClickHandle(self, topBidner.rBg, self.OnClickRvalueBg)
    UITools.AddSelfClickHandle(self, topBidner.rankBg, self.OnClickRankBg)
    UITools.AddSelfClickHandle(self, topBidner.weekRankBg, self.OnClickWeekRankBg)

    --好感度
    UITools.AddSelfClickHandle(self, self.feelBinder.awakenBtn, self.OnClickAwaken)
   
    Event.AddSelfListener(self, NetEvt.startStage, self.OnStartStage)
    Event.AddSelfListener(self, NetEvt.cancelStage, self.OnCancelStage)
    Event.AddSelfListener(self, NetEvt.readStageClassifies, self.OnReadStageClassifiles)
    Event.AddSelfListener(self, NetEvt.cmd_stagematch_run, self.OnCMDStageMatchRun)
    Event.AddSelfListener(self, NetEvt.updateRoleInfo, self.OnUpdateRoleInfo)
    Event.AddSelfListener(self, NetEvt.userHomePage, self.UpdateMatchRole)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCMDRefreshCurrency)
    --Event.AddSelfListener(self, NetEvt.userBaseData, self.OnUserBaseData)
    Event.AddSelfListener(self, NetEvt.homeUserData, self.OnHomeUserData)
    --角色觉醒
    Event.AddSelfListener(self, NetEvt.userAwaken, self.OnUserAwaken)
    Event.AddSelfListener(self, NetEvt.giveCultivateGift, self.OnGiveCulivateGift)
    Event.AddSelfListener(self, NetEvt.cmd_feel_value, self.OnFeelValue)
    Event.AddSelfListener(self, NetEvt.cmd_role_exp, self.OnRoleExp)
    --引导
    Event.AddSelfListener(self,InternalEvt.on_guide_click_event,self.OnGuideClickEvent)
    Event.AddSelfListener(self,InternalEvt.hallBgChange,self.OnHallBgChange)
    Event.AddSelfListener(self,InternalEvt.HIDE_MATCHING_VIEW,self.OnHideMatchView)
    --Event.AddSelfListener(self,InternalEvt.show_skin_click_go,self.OnActiveSkinClickGo)

    Event.AddSelfListener(self, InternalEvt.forceCloseMsg, self.ForceCloseMsg)
    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnLoginBack)
    Event.AddSelfListener(self, NetEvt.stageRank, self.OnStageRank)
    Event.AddSelfListener(self, InternalEvt.on_guide_trigger_end, self.OnGuideTriggerEnd)
    Event.AddSelfListener(self, InternalEvt.taiwan_rank_setting_update, self.OnTaiwanRankSettingUpdate)
    Event.AddSelfListener(self, InternalEvt.on_stu_guide_exit, self.OnGuideTriggerEnd)
    
    --Event.AddSelfListener(self, InternalEvt.skin_game_trigger_fjsp, self.OnFjSPInteractive)
end

--刷新顶部显示
function M:RefershTopShow()
    local playerCount = self:GetCurPlayerCount()
    self.playerModel:stageRank(playerCount)
end

function M:OnGuideTriggerEnd()
    self.taiwanMatchCmp:TryShowBubbleTip()
end

function M:OnStageRank()

    local topData = self.playerModel:GetMatchingTopData()
    if topData.rank and topData.rank > 0 then
        self.topShowBinder.stageRankBg:SetActive(true)
        self.topShowBinder.rankBg:SetActive(true)
        if topData.rank > 999 then
            self.topShowBinder.rankTxt.text = "999+"
        else
            self.topShowBinder.rankTxt.text = topData.rank
        end
    else
        self.topShowBinder.stageRankBg:SetActive(false)
        self.topShowBinder.rankBg:SetActive(false)
    end

    if topData.rpRank and topData.rpRank > 0 then
        self.topShowBinder.rValueRankBg:SetActive(true)
        self.topShowBinder.weekRankBg:SetActive(true)
        if topData.rpRank > 999 then
            self.topShowBinder.weekRankTxt.text = "999+"
        else
            self.topShowBinder.weekRankTxt.text = topData.rpRank
        end
    else
        self.topShowBinder.rValueRankBg:SetActive(false)
        self.topShowBinder.weekRankBg:SetActive(false)
    end
     local is_select_tw = self.taiwanMatchCmp:IsSelectTw()
    if topData.rpValue  then
        if (not is_select_tw) then
            self.topShowBinder.rBg:SetActive(true)
        else
            self.topShowBinder.rBg:SetActive(false)
        end
     
        self.topShowBinder.rTxt.text = topData.rpValue / 2
    else
        self.topShowBinder.rBg:SetActive(false)
    end
    
end

function M:OnLoginBack()
    if not UIHelper.IsViewShow(UIViewDef.MatchingStatus) then
        UIHelper.ShowView(UIViewDef.MatchingStatus,true)
    end
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:ResetMatchingStatus()
    GameModules.ModelMgr:GetModel(EModelType.Lobby):readStageClassifies(true)
end

function M:ForceCloseMsg()
    --[[self.hide_msg_timer = nil
    self.uiElemsBinder.msgBg:SetActive(false)
    self.can_play_next = true]]
end

function M:OnHideMatchView( ... )
    self:OnClickClose();
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.run_cor then
        coroutine.stop(self.run_cor)
        self.run_cor = nil
    end
    if self.lock_aim_cor then
        coroutine.stop(self.lock_aim_cor)
        self.lock_aim_cor = nil
    end

    if self.show_get_role_cor ~= nil then
        coroutine.stop(self.show_get_role_cor)
    end

    if self.cxlURInteractive then
        self.cxlURInteractive:Destroy()
        self.cxlURInteractive = nil
    end

    if self.spineInteractive then
        self.spineInteractive:Destroy()
    end
    if self.bupoUrSpineInteractive2 then
        self.bupoUrSpineInteractive2:Destroy()
        self.bupoUrSpineInteractive2 = nil
    end
    if self.swimBgSpineInteractive then
        self.swimBgSpineInteractive:Destroy()
        self.swimBgSpineInteractive = nil
    end

    if self.matchRankCmp then
        self.matchRankCmp:Destroy()
        self.matchRankCmp = nil 
    end

    if self.inner_bg_front_go then
        FunctionUtil.destroy(self.inner_bg_front_go)
        self.inner_bg_front_go = nil
    end
end

--界面销毁
function M:OnDestroy()
    if self.roleGo then
        log("------xxxx-----222-----22211111")
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end

    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
    if self.taiwanMatchCmp then
        self.taiwanMatchCmp:Destroy()
        self.taiwanMatchCmp = nil
    end
    self.practicePreparationBtn:Destroy()
end

function M:UpdateMatchRole()
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    local isRoleRandom = hallDiyDesignModel:GetMatchRoleIsRandom()
    self.uiElemsBinder.randomFlag:SetActive(isRoleRandom)
    local curModel = self.playerModel:GetUseModel()
    local curRoleID = self.playerModel:GetCurRoleID()
    local curSkinID = self.playerModel:GetUseSkinID()
    self.uiElemsBinder.matchHeadImg.sprite = UIHelper.LoadHeadSimple(curRoleID, curSkinID, curModel, self.uiResLoaderCmptCache)
end

function M:RefreshFeelStyle()
    --这个角色有不同的页面风格
    local feelBinder = self.feelBinder
    feelBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MatchingFeel", "ranked_icon_bloodbag")
    feelBinder.iconBubble.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MatchingFeel", "ranked_icon_blood")
    feelBinder.iconProgress.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MatchingFeel", "ranked_bar_blood")
    feelBinder.iconBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MatchingFeel", "ranked_mask_blood_en")
    feelBinder.progressNow.color = Color.New(255 / 255,51 / 255,51 / 255,1)
    feelBinder.levelTxt.text = ""   
    feelBinder.nameTxt.color = Color.New(255 / 255,51 / 255,51 / 255,1)
    self:RefreshFeelName(true)
end

function M:RefreshFeelName(isSpecial)
    if self.isOath then
        self.feelBinder.nameTxt.text = i18NStr.CHARACTER_BOND_AFFECTIONPOINT
    else
        if isSpecial then
            self.feelBinder.nameTxt.text = i18NStr.ROLE_MODEL_EXP_NAME
        else
            self.feelBinder.nameTxt.text = i18NStr.CHARACTER_BOND_FAVORABILITY
        end
    end
end

function M:GetCurRoleInfo()
    local role_list = self.playerModel:GetRoleListData()
    local cur_role_id = self.playerModel:GetHallRoleID()
    local role_data = nil
    for k,v in pairs(role_list or {}) do
        if v and v.roleID == cur_role_id then
            role_data = v
            break
        end
    end
    self.curFeelRoleInfo = role_data
    return role_data
end

--刷新雀感
function M:RefreshFeel()
    local feel_data = self.playerModel:GetFeelValueData()
    local role_data = self:GetCurRoleInfo()
    self.playerModel:getRoleInfo(role_data.roleId)
    self.uiElemsBinder.feelNode:SetActive(false)
    local wait_other_time = 0
    if role_data then
        --动画一
        local feelBinder = self.feelBinder
        local cultivateStatus = role_data.cultivateStatus
        local can_awake = false
        if cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken and feel_data ~= nil and self.show_feel then
            --如果是誓约阶段，那么播放誓约增加的情况
            self.uiElemsBinder.feelNode:SetActive(true)
            feelBinder.bubble:SetActive(false)
            feelBinder.awakenBtn:SetActive(false)
            feelBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MatchingFeel", "chess_develop_pledge_0")
            feelBinder.bubbleIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MatchingFeel", "chess_develop_Increase_1")
            local cur_oath_value = role_data.oathValue
            local cur_level,need_exp,remain_exp = self.playerModel:GetFeelLvData(role_data.cultivateStatus,role_data.FeelValue,role_data.oathValue)
            --local pre_level,pre_need_exp,pre_remain_exp = self.playerModel:GetFeelLvData(role_data.cultivateStatus,role_data.FeelValue,feel_data.updateOath)
            local maxOathValue
            if cur_level < 1 then
                maxOathValue = 2000
            elseif cur_level <= 2 then
                maxOathValue = 3000
                cur_oath_value = cur_oath_value - 2000
            end
            feelBinder.levelTxt.text = string.format("LV.%s",cur_level)
            feelBinder.progressNow.text = math.min(cur_oath_value,maxOathValue)
            feelBinder.progressAll.text = string.format("/%s",maxOathValue)
            feelBinder.progress.fillAmount = cur_oath_value / maxOathValue  --进度条有动画 先设置到初始值
            --气泡
            self:RefreshBubble(true)
            wait_other_time = 3
            self.isOath = true
        else
            self.isOath = false
            if  (cultivateStatus  == EnumDefine.CultivateStatus.AbleAwaken or feel_data ~= nil) and self.show_feel  then
                self.uiElemsBinder.feelNode:SetActive(true)
                if cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
                    can_awake = true
                end
                feelBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MatchingFeel", "ranked_friendship")
                feelBinder.bubbleIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MatchingFeel", "chess_develop_Increase_0")
                local cur_feel = role_data.FeelValue
                local cur_lv = self:GetCurFeelLevel(cur_feel)
                local max_exp_val = self:GetUpExpByLv(cur_lv)
                feelBinder.bubble:SetActive(false)
                feelBinder.awakenBtn:SetActive(can_awake)
                feelBinder.levelTxt.text = string.format("LV.%s",cur_lv)
                feelBinder.progressNow.text = math.min(cur_feel,max_exp_val)
                feelBinder.progressAll.text = string.format("/%s",max_exp_val)
                feelBinder.progress.fillAmount = cur_feel / max_exp_val  --进度条有动画 先设置到初始值
                if not can_awake then
                    --气泡
                    self:RefreshBubble()
                else
                    self.uiElemsBinder.feelAnimator:Play("FeelNodeNoLVUP")
                end
                wait_other_time = 3
            else
                self.uiElemsBinder.feelNode:SetActive(false)
            end
        end
        self:RefreshFeelName()
        --如果是吸血鬼造型，播下一个动画
        local exp_data = self.playerModel:GetBloodSuckerData() 
        self.playerModel:CleanBloodSuckerData()
        local cur_role_id = self.playerModel:GetHallRoleID()
        local cur_skin_id = self.playerModel:GetHallSkinID()
        if cur_role_id == 10012 and self.show_feel and exp_data then

                if exp_data.exp + exp_data.updateExp >= exp_data.maxExp then
                    feelBinder.ignoreMask:SetActive(true)
                end

                self.timerTable:Append(function()
                    self.uiElemsBinder.feelNode:SetActive(false)
                    self:RefreshFeelStyle()
                    self.uiElemsBinder.feelNode:SetActive(true)
                    feelBinder.bubbleTxt.gameObject:SetActive(false)
                    feelBinder.bubbleTxt2.gameObject:SetActive(true)
                    feelBinder.bubbleTxt2.text = string.format("%s +%s",i18NStr.ROLE_MODEL_EXP_NAME,exp_data.updateExp)
                    feelBinder.progressAll.text = string.format("/%s",exp_data.maxExp)
                    feelBinder.awakenBtn:SetActive(false)
                    self:AnimSlider(exp_data.exp,exp_data.exp + exp_data.updateExp,exp_data.maxExp,function()
                        if exp_data.exp + exp_data.updateExp >= exp_data.maxExp then
                            --激活形态
                            if self.show_get_role_cor ~= nil then
                                coroutine.stop(self.show_get_role_cor)
                            end
                            if cur_skin_id == 1001202 or cur_skin_id == 1001203 then
                                cur_skin_id = 0
                            end
                            self.show_get_role_cor = coroutine.start(self.ShowGetRoleCor, self,10012,cur_skin_id,1)
                            --穿戴上角色形态RoleModel
                            self.playerModel:updateRoleInfo(cur_role_id,cur_skin_id,EnumDefine.RoleModel.Black)

                        end
                    end,self.isOath)
                end,wait_other_time,1)
        end  
    end
end

function M:RefreshBubble(isOath)
    --是否弹出气泡
    local feelBinder = self.feelBinder
    local feel_data = self.playerModel:GetFeelValueData()
    local bubbleText
    if feel_data then
        local value,updateValue,old_lv,new_lv,old_full_exp,new_full_exp,role_id,skin_id,model
        if isOath then
            bubbleText = i18NStr.CHARACTER_BOND_AFFECTION
            value = feel_data.oath  --更新前的誓约值
            updateValue = feel_data.updateOath  or 0 --更新的誓约值
            old_lv= self:GetCurOathLevel(value)
            new_lv = self:GetCurOathLevel(value + updateValue)
            old_full_exp = self:GetOathUpExpByLv(old_lv)
            new_full_exp = self:GetOathUpExpByLv( math.min(new_lv,2))
        else
            bubbleText = i18NStr.ROLE_FEELING_TXT
            value = feel_data.value --更新前的雀感值
            updateValue = feel_data.updateValue  or 0 --更新的雀感
            old_lv= self:GetCurFeelLevel(value)
            new_lv = self:GetCurFeelLevel(value + updateValue)
            old_full_exp = self:GetUpExpByLv(old_lv)
            new_full_exp = self:GetUpExpByLv( math.min(new_lv + 1,5))
        end
        feelBinder.arrow:SetActive(value ~= updateValue)
        role_id = self.playerModel:GetHallRoleID()
        skin_id = self.playerModel:GetHallSkinID()
        model = self.playerModel:GetHallModel()

        self.playerModel:CleanFeelValueData()
        feelBinder.bubble:SetActive(true)
        if isOath then
            feelBinder.bubbleTxt2.gameObject:SetActive(false)
            feelBinder.bubbleTxt.gameObject:SetActive(true)
            feelBinder.bubbleTxt.text = string.format("%s +%s",bubbleText,updateValue)
        else
            feelBinder.bubbleTxt2.gameObject:SetActive(true)
            feelBinder.bubbleTxt.gameObject:SetActive(false)
            feelBinder.bubbleTxt2.text = string.format("%s +%s",bubbleText,updateValue)
        end
        --可觉醒
        if new_lv >= 5 and not isOath then
            feelBinder.awakenBtn:SetActive(true)
        end
        if new_lv > old_lv then
            if nil == self.curFeelRoleInfo then
                self:GetCurRoleInfo()
            end
            local cur_skin_id = self.playerModel:GetRecentlyWearSkin(self.curFeelRoleInfo.roleID) or 0
            local cur_select_model = self.curFeelRoleInfo.model or 0
            SoundManager.StopAudioByType(SoundType.Voice)
            UIHelper.ShowView(UIViewDef.RoleFriendShipUp,{role_info = self.curFeelRoleInfo,skin_id = cur_skin_id,model = cur_select_model,lv = new_lv,sound_id = nil,isOath = isOath})
            self.isNotPlayAudio = true
            --等级提升
            if isOath then
                feelBinder.levelTxt.text = string.format("LV.%s",old_lv)
                feelBinder.progressAll.text = string.format("/%s",old_full_exp)
                local realFullExp
                if old_full_exp >= 2000 then
                    realFullExp = old_full_exp + 2000
                end
                self:AnimSlider(value,realFullExp,old_full_exp,function()
                    feelBinder.levelTxt.text = string.format("LV.%s",new_lv)
                    feelBinder.progressAll.text = string.format("/%s",new_full_exp)
                    feelBinder.fX_sg:SetActive(true)
                    local toNum = value + updateValue - 2000
                    if toNum < 3000 then
                        self:AnimSlider(0,toNum,new_full_exp,nil,isOath)
                    end
                end,isOath)
            else
                self:AnimSlider(value,old_full_exp,old_full_exp,function()
                    feelBinder.levelTxt.text = string.format("LV.%s",new_lv)
                    feelBinder.progressAll.text = string.format("/%s",new_full_exp)
                    feelBinder.fX_sg:SetActive(true)
                    self:AnimSlider(0,value + updateValue,new_full_exp,nil,isOath)
                end,isOath)
            end
            self.uiElemsBinder.feelAnimator:Play("FeelNodeLVUP")
        else
            feelBinder.progressAll.text = string.format("/%s",new_full_exp)
            self:AnimSlider(value,value + updateValue,new_full_exp,nil,isOath)
            self.uiElemsBinder.feelAnimator:Play("FeelNodeNoLVUP")
        end
        if self.isNotPlayAudio then
            self.isNotPlayAudio = false
            return
        end
        SoundManager.Play(EnumDefine.SoundName.FeelBubble, SoundType.UI)
        --随机一句语音
        local sound_list = feel_value_sound_cfg[1]
        if feel_value_sound_cfg[role_id] then
            sound_list = feel_value_sound_cfg[role_id]
        end
        local random_idx = math.random(1,#sound_list)
        local len = SoundManager.PlayWithRole(role_id,skin_id,model, sound_list[random_idx], SoundType.Voice)  
    else
        feelBinder.bubble:SetActive(false) 
    end        
end

function M:AnimSlider(from ,to ,full_exp,call_back,isOath)

    self.run_cor = coroutine.start(self.SliderRun,self,from,to,full_exp,call_back,isOath)
end

function M:SliderRun(from,to,full_exp,call_back,isOath)
    local step = (to - from) / aim_times
    local feelBinder = self.feelBinder
    local cur_val = from
    if isOath then
        if cur_val >= 2000 then
            cur_val = cur_val - 2000
        end
        if to > 2000 then
            to = to - 2000
        end
        step = (to - cur_val) / aim_times
        for i = 1,aim_times do
            if i == aim_times then
                feelBinder.progress.fillAmount = to / full_exp
                feelBinder.progressNow.text = math.min(to,full_exp)
                if call_back then
                    call_back()
                end
            else
                cur_val = cur_val + step
                feelBinder.progress.fillAmount = cur_val / full_exp
                feelBinder.progressNow.text = math.min(math.floor(cur_val),full_exp)
            end
            coroutine.wait(0.01)
        end
    else
        for i = 1,aim_times do
            if i == aim_times then
                feelBinder.progress.fillAmount = to / full_exp
                feelBinder.progressNow.text = math.min(to,full_exp)
                if call_back then
                    call_back()
                end
            else
                cur_val = cur_val + step
                feelBinder.progress.fillAmount = cur_val / full_exp
                feelBinder.progressNow.text = math.min(math.floor(cur_val),full_exp)
            end
            coroutine.wait(0.01)
        end
    end
end

function M:ShowGetRoleCor(role_id,skin_id,model)
    UIHelper.ShowView(UIViewDef.RoleAwakeAnimator,role_id,nil,skin_id,1,function ()
        self.feelBinder.ignoreMask:SetActive(false)
    end)
end

function M:GetCurOathLevel(oath_value)
    if oath_value < 2000 then
        return 0
    elseif oath_value < 5000 then
        return 1
    else
        return 2
    end
end

function M:GetOathUpExpByLv(lv)
    if lv == 0 then
        return 2000
    else
        return 3000
    end
end

function M:GetCurFeelLevel(feel_value)
    local charging_config = Configuration.charging_config
    local cur_level = 0
    local cur_feel = feel_value
    for i =1,5 do
        local cur_full_v = charging_config[i].exp
        if cur_feel >= cur_full_v then
            cur_level = i
        end
    end
    return cur_level
end

function M:GetUpExpByLv(lv)
    local charging_config = Configuration.charging_config
    local max_exp_val = 0
    if lv == 0  then
        max_exp_val = charging_config[1].exp
    else
        max_exp_val = charging_config[lv].exp
    end
    return max_exp_val
end

function M:GetStageBinders(player_count)
    if player_count == 3 then
        return self.stage3PBinders
    else
        return self.stageBinders
    end
end

function M:OnTabChange(idx, pre_idx)
    if pre_idx ~= nil then
        self.uiElemsBinder.panels[pre_idx]:SetActive(false)
    end
    self.select_tab_idx = idx
    self.uiElemsBinder.panels[idx]:SetActive(true)
    self:OnHomeUserData()
    self:RefershTopShow()
    CommonHelper.GameFlowLog(idx == 1 and "match_4p_click" or "match_3p_click")
end

function M:UpdateData()
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    local classiflesData = lobbyModel:GetStageClassifies()
    if classiflesData == nil then
        return
    end
    self.classiflesData = classiflesData
    local datas_info = {
        [4] = {},
        [3] = {}
    }

    --合并数据
    for _, data in ipairs(classiflesData) do
        local root_idx,child_idx = GetMatchItemInPage(data.stageType,data.round)
        if datas_info[data.playerCount][root_idx] == nil then
            datas_info[data.playerCount][root_idx] = {}
        end
        datas_info[data.playerCount][root_idx][child_idx] = data
    end
    --刷新界面
    local new_lock_status = {
        [3] = {},
        [4] = {}
    }
    local play_unlock_aims = {
        [3] = {},
        [4] = {}
    }

    local old_lock_status = lobbyModel:GetLockStatus()
    local cur_player_count = self.select_tab_idx == 1 and 4 or 3
    local first_play = csharp.PlayerPrefs.GetInt(PrefsKey.matching_play_unlock,0) == 0

    for player_count,count_list in pairs(datas_info ) do
        --local cur_coin = self.bagpackModel:GetCoinNum()
        local user_base_data = self.playerModel:GetHomeUserBaseData(player_count)
        for root_idx,datas in pairs(count_list) do
            local stageBinders = self:GetStageBinders(player_count)
            local elemsBinder = stageBinders[root_idx]
            local is_lock = false
            local all_online_num = 0
            local is_rank_to_low = false  --是否是因为段位太低
            --local is_r_not_full = false --R值是否满足，这里只是判断
            local cur_rank_lv = user_base_data ~= nil and user_base_data.stageLevel or 1
            for idx, data in pairs(datas or {} ) do
                local child_ele = CommonHelper.GetUIElemBinder(elemsBinder.childs[idx])
                if not is_lock then
                    is_lock = data.isLock
                end
                local show_num = math.max(data.onlinePlayers,0) 
                all_online_num = all_online_num + show_num
                if data.lowRank > cur_rank_lv then
                    is_rank_to_low = true
                    child_ele.number.text = "--"
                else
                    child_ele.number.text = math.max(data.onlinePlayers,0)
                end

                --[[if data.lowCoins <= cur_coin and (cur_rank_lv >= data.lowRank and cur_rank_lv <= data.highRank) then
                   --段位满足，猫币满足，那么只有R值不足了
                   if data.isLock then
                      is_r_not_full = true
                   end
                end]]
            end

            elemsBinder.number.text = is_rank_to_low and "--" or all_online_num
            local play_unlock_aim = false
            local play_unlock_enter = false

            if first_play and is_lock == false and player_count == cur_player_count then
                table.insert(play_unlock_aims[player_count],root_idx)
                play_unlock_enter = true
                csharp.PlayerPrefs.SetInt(PrefsKey.matching_play_unlock,1)
            elseif old_lock_status then
                --是否需要播放解锁动画
                local old_state = old_lock_status[player_count][root_idx]
                if ((is_lock == false and old_state == true ) or old_state == 100 ) and player_count == cur_player_count then
                    table.insert(play_unlock_aims[player_count],root_idx)
                    play_unlock_aim = true
                end
            end
            new_lock_status[player_count][root_idx] = is_lock
            elemsBinder.lock:SetActive(is_lock or play_unlock_aim or play_unlock_enter)
            if is_lock or play_unlock_aim or play_unlock_enter then
                if elemsBinder.state.activeSelf then
                    elemsBinder.anim:Play("MatchItem_close")
                end
            end
        end
    end
    lobbyModel:SetLockStatus(new_lock_status)
    self:PlayUnLockAnim(play_unlock_aims[cur_player_count],cur_player_count)
end

function M:PlayUnLockAnim(aims,cur_player_count)
    if #aims > 0 and self.lock_aim_cor == nil then
        self.lock_aim_cor = coroutine.start(self.RunUnLockAim,self,aims,cur_player_count)
    end
end

function M:RunUnLockAim(aims,player_count)

    --当前选中tab
    local unlock_list = aims
    if #unlock_list > 0 then
        --播放解锁动画
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.ignoreMask2:SetActive(true)
        coroutine.wait(1)
        for _,root_idx in pairs(unlock_list or {}) do
            local stageBinders = self:GetStageBinders(player_count)
            local elemsBinder = stageBinders[root_idx]
            elemsBinder.lock.transform.parent = uiElemsBinder.ignoreMask2.transform
            elemsBinder.tipBtn.transform.parent = uiElemsBinder.ignoreMask2.transform
            elemsBinder.lockAnim:Play("")
            elemsBinder.lockAnim:Play("Lock_broken")
        end

        coroutine.wait(2)
        for _,root_idx in pairs(unlock_list or {}) do
            local stageBinders = self:GetStageBinders(player_count)
            local elemsBinder = stageBinders[root_idx]
            elemsBinder.lock.transform.parent = elemsBinder.header.transform
            elemsBinder.tipBtn.transform.parent = elemsBinder.header.transform
        end
        uiElemsBinder.ignoreMask2:SetActive(false) 
        if self.lock_aim_cor then
            coroutine.stop(self.lock_aim_cor)
            self.lock_aim_cor = nil
        end
    end
end

function M:UpdateMathingInfo()

end

function M:OnClickClose()
    
    if self.click_close then
        return 
    end
    self.activityModel:CheckMahjongStrongestUpPop()
    self.click_close = true
    --完成引导回到大厅
    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    if pre_proce_type == EProceStateType.Guide then
        GameModules.ProceMgr:ChangeProce(EProceStateType.Hall,nil, nil , nil,nil,EnumDefine.RollAimType.ToOut) 
        return 
    end
    if self.form_hall then
        local is_select_tw = self.taiwanMatchCmp:IsSelectTw()

        if is_select_tw then
            self.uiElemsBinder.matchingAnim:Play("MatchingPanel_TaiwanNode_Out")
        else
            self.uiElemsBinder.matchingAnim:Play("MatchingPanel_Out")
        end
        Event.Brocast(InternalEvt.matchingViewClose,self.form_hall,nil) 
        self:DelayClose(0.5)
    else
        local data = self.spineInteractive:GetBubbleInfo()
        Event.Brocast(InternalEvt.matchingViewClose,false,data) 
        self:Close()
    end
end

function M:OnClickChangeBtn()
    UIHelper.ShowView(UIViewDef.Role)
    CommonHelper.GameFlowLog("match_switch_click")
end

--点击装饰方案按钮
function M:OnClickDesignBtn()
    UIHelper.ShowView(UIViewDef.DecoratDesign,3)
end

function M:OnClickRuleTipsBtn()
    local selectId = self.multi_tab:GetSelectIdx()
    local is_select_tw = self.taiwanMatchCmp:IsSelectTw()

    if is_select_tw then
        UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.Segment,nil,4,1,is_select_tw)
    else
        UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.Segment,nil,idx_to_player_count[selectId],1,is_select_tw)
    end

    CommonHelper.GameFlowLog("match_rules_click")
end

function M:OnClickRole(go)

    if self.form_hall then
        local hall_view = UIHelper.FindView(UIViewDef.Hall)
        if hall_view then
            hall_view:TriggerInter()
        end
    else
        local role_id = self.playerModel:GetHallRoleID()
        local skin_id = self.playerModel:GetHallSkinID()
        local model = self.playerModel:GetHallModel()
        local curRoleGo = self.roleGo or go
        if skin_id == 1002206 and self.bupoUrSpineInteractive2 then
            self.bupoUrSpineInteractive2:SetSpineGo(curRoleGo)
            self.bupoUrSpineInteractive2:TriggerClick(curRoleGo,role_id,skin_id,model)
        else
            self.spineInteractive:TriggerClick(curRoleGo,role_id,skin_id,model)
        end
    end
end

function M:OnClickHelp()
    UIHelper.ShowView(UIViewDef.GameHelp)
    CommonHelper.GameFlowLog("match_help_click")
    
end

function M:OnClickDisableInter()
    if self.spineInteractive then 
        self.spineInteractive:DisableInterAccordingLevel(true)
    end
end

function M:OnClickTipBtn(go, idx, player_count)
    local cfg = idx_to_statge_cfg[idx]
    UIHelper.ShowView(UIViewDef.MatchingTips, cfg, player_count)
    if idx_to_statge_event_explanation_cfg[cfg.stageType] ~= nil then
        local eventStr = string.gsub(idx_to_statge_event_explanation_cfg[cfg.stageType],"%$C",player_count);
        CommonHelper.GameFlowLog(eventStr);
    end
end


function M:OnClickRvalueBg(go)
    local playerCount = self:GetCurPlayerCount()
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    local desc
    if playerCount == 4 then
        desc = i18NStr.RANK_POINT_4P_DES
    elseif playerCount == 3 then
        desc = i18NStr.RANK_POINT_3P_DES
    end
    UIHelper.ShowView(UIViewDef.RTDirectTips, desc, pos)
end

function M:OnClickRankBg()
    local playerCount = self:GetCurPlayerCount()
    local subTab = playerCount == 4 and 1 or 2
    self:Close()
    UIHelper.ShowView(UIViewDef.LeaderBoard, EnumDefine.LeaderBoardMainType.RankPlayers,subTab)
end

function M:OnClickWeekRankBg()
    local playerCount = self:GetCurPlayerCount()
    local subTab = playerCount == 4 and 1 or 2
    self:Close()
    UIHelper.ShowView(UIViewDef.LeaderBoard, EnumDefine.LeaderBoardMainType.OneFan,subTab)
end

function M:GetCurPlayerCount()
    local selectId = self.multi_tab:GetSelectIdx()
    local playerCount = idx_to_player_count[selectId]
    return playerCount
end


function M:TryShowGuide(idx)
    local redDotModel = self.redDotModel
    local is_select_tw = self.taiwanMatchCmp:IsSelectTw()
    local state = redDotModel:GetRedDotState(EnumDefine.RedPointEnum.NewerStageSelectPoint)
    if state and idx == 1 and self.select_tab_idx == 1 and (not is_select_tw) then
        self.guideModel:StartSpecialGuide(4001)
        CommonHelper.GameFlowLog("guide_rank_2")
        redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.NewerStageSelectPoint})
        redDotModel:SetRedDot(EnumDefine.RedPointEnum.NewerStageSelectPoint,false)
        return
    end

    if state and idx == 1 and self.select_tab_idx == 2 and  (not is_select_tw)  then
        self.guideModel:StartSpecialGuide(4006)
        CommonHelper.GameFlowLog("guide_rank_2")
        redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.NewerStageSelectPoint})
        redDotModel:SetRedDot(EnumDefine.RedPointEnum.NewerStageSelectPoint,false)
        return
    end

    if not redDotModel:GetRedDotState(EnumDefine.RedPointEnum.NewbieRank) then
        return
    end

    -- if redDotModel:GetRedDotState(EnumDefine.RedPointEnum.NewbieMahjongStudyTask) then
    --     if redDotModel:GetRedDotState(EnumDefine.RedPointEnum.PracticePreparationDone) then
    --         redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.NewbieRank})
    --         redDotModel:SetRedDot(EnumDefine.RedPointEnum.NewbieRank,false)
    --         CommonHelper.GameFlowLog("guide_rank_b2_complete")
    --     else
    --         GameModules.ModelMgr:GetModel(EModelType.Guide):StartSpecialGuide(3006)
    --     end
    -- else
    --     UIHelper.ShowView(UIViewDef.PracticePreparationQuestion)
    -- end
end

function M:OnClickHeader(go,idx,player_count)

    if os.time() - self.trigger_guide_time <= 1 then
        return
    end
    local stageBinders = self:GetStageBinders(player_count)
    local old_expand = self.expand_info[player_count]
    local elemsBinder = stageBinders[idx]
    if old_expand and old_expand ~= idx then
        local oldBinder = stageBinders[old_expand]
        oldBinder.anim:Play("MatchItem_close")
        oldBinder.state:SetActive(false)
    end
    local is_expand = elemsBinder.state.activeSelf
    if not is_expand then
        elemsBinder.body:SetActive(true)
    end
    local aim_name = "MatchItem_close" 

    --播放展开动画
    if not is_expand then
        aim_name = "MatchItem_open"
    end
    local aim_t = 0
    if self.is_come_back_expand then
        aim_t = 1
        self.is_come_back_expand = false
    end
    elemsBinder.anim:Play(aim_name,0,aim_t)
    elemsBinder.state:SetActive(not is_expand)
    self.expand_info[player_count] = idx

    local ct = self.uiElemsBinder.scrollRoot
    local rt = self.uiElemsBinder.matchListRt
    if player_count == 3 then
        rt = self.uiElemsBinder.matchList3PRt
        ct = self.uiElemsBinder.scrollRoot3P
    end

    if idx >= 3 then
        ct.anchorMin = cache_vec2:Set(0.5,0)
        ct.anchorMax = cache_vec2:Set(0.5,0)
        ct.pivot = cache_vec2:Set(0.5,0)
    else
        ct.anchorMin = cache_vec2:Set(0.5,1)
        ct.anchorMax = cache_vec2:Set(0.5,1)
        ct.pivot = cache_vec2:Set(0.5,1)
    end

    self:UpdateStageItems()

    local str = starGameLog[idx]
    CommonHelper.GameFlowLog(str, player_count == 4 and 1 or 2)

    if not is_expand then
        self:TryShowGuide(idx)
    end
end

function M:OnClickMaskBtn(go, idx, player_count)
    local cfg = idx_to_statge_cfg[idx]
    local suffix = ""
    if player_count == 3 then
        suffix = "_3"
    end
    CommonHelper.ShowTips(i18NStr["ranked_rules_short_" .. cfg.stageType .. suffix])
end

function M:OnClickAwaken()
     UIHelper.ShowView(UIViewDef.RoleAwake)
end

function M:OnClickMathItem(go, idx, player_count,needCheckGrandPrix)
    --点击延迟
    if self.click_wait_time > 0 then
        if os.time() - self.click_wait_time <= 1 then
            return
        else
            self.click_wait_time = 0
        end
    end

    local stageBinders = self:GetStageBinders(player_count)
    local cfg = idx_to_statge_cfg[idx]
    local elemsBinder = stageBinders[idx]
    local data = self:GetStageData(cfg.stageType, cfg.round, player_count)
    if data == nil then
        logError("GetStageData is nil cfg = %s", TableUtil.ToString(cfg))
        return
    end

    if cfg.stageType == 1 and self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.WuYiHintSwitch) then
        self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.WuYiHintSwitch})
        UIHelper.ShowView(UIViewDef.GuideWuYiHint, function()
            self:InnerOnClickMathItem(cfg, data, idx, player_count, needCheckGrandPrix)
        end)
    else
        self:InnerOnClickMathItem(cfg, data, idx, player_count, needCheckGrandPrix)
    end
end

function M:InnerOnClickMathItem(cfg, data, idx, player_count, needCheckGrandPrix)
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    local matching_status = lobbyModel:GetMatchingStatus()
    local status = matching_status[player_count]
    local info = status[idx]
    if info.is_matching then
        --恶心的需求，这里判断如果是不满足条件的匹配额外取消其他的匹配
        Event.Brocast(InternalEvt.checkExraCloseMatch, idx, player_count)
        self:CancleStageByID(data.id)
        return
    end
    --查看是否數量限制 4個
    local cur_mathing_count = 0
    for __, status in pairs(matching_status) do
        for _, match_info in pairs(status) do
            if match_info.is_matching then
                cur_mathing_count = cur_mathing_count + 1
            end
        end
    end

    if needCheckGrandPrix == nil or needCheckGrandPrix == true and cur_mathing_count <= 0 then
        local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
        local matchStatus,time = matchModel:GetGrandPrixSignStartWarning();
        if matchStatus then--如果正在大奖赛匹配
            local d,h,m,s = DateUtil.TimeToDMS(time);
            local desc = string.format(i18NStr.GRAND_PRIX_BUTTON_TIPS_5,i18NStr.GRAND_PRIX_TAB_2,m,s);
            UIHelper.ShowView(UIViewDef.CommonConfirm,desc,function ( ... )
                self:OnClickMathItem(go, idx, player_count,false);
            end);
            return;
        end
    end
    if cur_mathing_count >= 8 then
        CommonHelper.ShowTips(i18NStr.MATCHING_VIEW_TIPS_NUM_LIMIT)
        if idx_to_statge_event_limit_cfg[cfg.stageType] ~= nil then
            local eventStr = string.gsub(idx_to_statge_event_limit_cfg[cfg.stageType],"%$C",player_count);
            CommonHelper.GameFlowLog(eventStr);
        end
        return
    end

    --查看消耗是否足够lowCoins
    local cur_coin = self.bagpackModel:GetCoinNum()
    if cur_coin < data.lowCoins then
        CommonHelper.ShowMessageBoxBtn2(i18NStr.MATCHING_COIN_LACK_TITLE, nil, function()
            UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.owlCoin)
        end, i18NStr.COMMON_NAME_QUXIAO, i18NStr.COMMON_NAME_OK)

        if idx_to_statge_event_limit_cfg[cfg.stageType] ~= nil then
            local eventStr = string.gsub(idx_to_statge_event_limit_cfg[cfg.stageType],"%$C",player_count);
            CommonHelper.GameFlowLog(eventStr);
        end
        return
    end
    if not self.creditSystemModel:CanMatch() then
        UIHelper.ShowView(UIViewDef.CreditSystemHangUpBig, data.id)
        return
    end

    if self.creditSystemModel:GetUserHonorWarningData(EnumDefine.MatchBanType.CreditSystemWarning) then
        UIHelper.ShowView(UIViewDef.CreditSystemPop)
        return
    end
    
    lobbyModel:startStage(data.id)
    if idx_to_statge_event_cfg[cfg.stageType] ~= nil then
        local eventStr = string.gsub(idx_to_statge_event_cfg[cfg.stageType],"%$C",player_count);
        CommonHelper.GameFlowLog(eventStr);
    end
end

function M:CancleStageByID(classifyID)
    GameModules.ModelMgr:GetModel(EModelType.Lobby):cancelStage(classifyID)
end

function M:UpdateStageItems()
    local matching_status = GameModules.ModelMgr:GetModel(EModelType.Lobby):GetMatchingStatus()
    local matching_info = {
        [4] = {},
        [3] = {}
    }
    --计算
    for idx,cfg in ipairs(idx_to_statge_cfg) do
        local info_4p = matching_status[4][idx]
        local info_3p = matching_status[3][idx]
        local root_idx,child_idx = IndexToItem(idx)
        --4人
        if matching_info[4][root_idx] == nil then
            matching_info[4][root_idx] = {}
        end
        matching_info[4][root_idx][child_idx] = info_4p

        --3人
        if matching_info[3][root_idx] == nil then
            matching_info[3][root_idx] = {}
        end
        matching_info[3][root_idx][child_idx] = info_3p
    end
    
    --设置匹配状态
    for player_count,infos in pairs(matching_info) do
        local stageBinders = self:GetStageBinders(player_count)
        for root_idx,datas in pairs(infos or {}) do
            local elemsBinder = stageBinders[root_idx] 
            local is_matching = false
            for idx , data in pairs(datas or {}) do
                local child_ele = CommonHelper.GetUIElemBinder(elemsBinder.childs[idx])
                if data.is_matching and not data.is_delay then
                    child_ele.matching:SetActive(true)
                    is_matching = true
                else
                    child_ele.matching:SetActive(false)
                end
            end
            local is_expand =  elemsBinder.state.activeSelf
            elemsBinder.matchingHeader:SetActive(is_matching and (not is_expand) )
        end
    end
end

function M:OnStartStage(success, classifyID)
    if success then
        self:UpdateStageItems()
        --在线人数+1
        for _, data in ipairs(self.classiflesData) do
            if classifyID == data.id then
                data.onlinePlayers = data.onlinePlayers + 1            
                break
            end
        end
        --刷新数据显示
        self:UpdateData()
    end
end

function M:OnCancelStage(success, classifyID, num)
    if success then
        self:UpdateStageItems()
        --在线人数-1
        for _, data in ipairs(self.classiflesData) do
            if classifyID == data.id then
                if num ~= nil then
                    if num > 0 then
                        data.onlinePlayers = num
                    else
                        --兼容錯誤處理
                        if data.onlinePlayers ~= nil then
                            data.onlinePlayers = data.onlinePlayers  - 1
                            if data.onlinePlayers < 0 then
                                data.onlinePlayers = 0
                            end
                        end
                    end
                end
                if idx_to_statge_event_cancel_cfg[data.stageType] ~= nil then
                    local eventStr = string.gsub(idx_to_statge_event_cancel_cfg[data.stageType],"%$C",data.playerCount);
                    CommonHelper.GameFlowLog(eventStr);
                end
                break
            end
        end
         --刷新数据显示
         self:UpdateData()
    end 
end

function M:OnReadStageClassifiles()
    self:UpdateData()
    self:UpdateStageItems()
end

function M:OnCMDStageMatchRun(update_data,istw)

    if istw then
        return
    end
    local classiflesData = GameModules.ModelMgr:GetModel(EModelType.Lobby):GetStageClassifies()
    if classiflesData == nil then
        return
    end
    self.classiflesData = classiflesData
    for _, data in ipairs(classiflesData) do
        if update_data.classifyID == data.id then
            data.onlinePlayers = update_data.onlinePlayers
        end
    end
    self:UpdateData()
end

function M:OnUpdateRolePos()
    local role_id = self.playerModel:GetHallRoleID()
    local useSkinID = self.playerModel:GetHallSkinID()
    local useModel = self.playerModel:GetHallModel()

    if not self.form_hall then
        -- Release callbacks and animation state before replacing their role.
        if self.cxlURInteractive then
            self.cxlURInteractive:Destroy()
            self.cxlURInteractive = nil
        end
        ---@type HallDiyDesignModel
        local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
        local homeData = hallDiyDesignModel:GetCurHallDiyDesignData()
        if homeData.isVice then
            if homeData.viceIs2D then
                if self.roleGo2 ~= nil then
                    self.roleGo2:SetActive(false)
                end
                UIHelper.LoadRoleImg(homeData.viceRoleID, homeData.viceSkinID,homeData.viceModel, self.uiResLoaderCmptCache, self.uiElemsBinder.role2DImg2, EnumDefine.ShowRolePanel.Hall)
                self.uiElemsBinder.role2DImg2.gameObject:SetActive(true)
                self.initRoleScale2 = Vector3.New(1, 1, 1)
                self:UpdateRoleScaleAndPos2D()
            else
                self.uiElemsBinder.role2DImg2.gameObject:SetActive(false)
                if self.roleGo2 ~= nil then
                    FunctionUtil.destroy(self.roleGo2)
                    self.roleGo2 = nil
                end
                local resName = CommonHelper.GetSpineResName(homeData.viceRoleID,homeData.viceSkinID,homeData.viceModel)
                local role_prfab = self.prefabLoader:Load(EResType.Spine, resName)
                self.roleGo2 = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleImg2)
                self.initRolePos2 = self.roleGo2.transform.localPosition
                self.initRoleScale2 = self.roleGo2.transform.localScale
            end
        end
        if homeData.is2D then
            if self.roleGo ~= nil then
                self.roleGo:SetActive(false)
            end
            UIHelper.LoadRoleImg(role_id, useSkinID,useModel, self.uiResLoaderCmptCache, self.uiElemsBinder.role2DImg, EnumDefine.ShowRolePanel.Hall)
            self.uiElemsBinder.role2DImg.gameObject:SetActive(true)
            self.initRoleScale = Vector3.New(1, 1, 1)
            self:UpdateRoleScaleAndPos2D()
        else
            self.uiElemsBinder.role2DImg.gameObject:SetActive(false)
            if self.roleGo ~= nil then
                UITools.RemoveSelfClickHandle(self, self.roleGo)
                FunctionUtil.destroy(self.roleGo)
                self.roleGo = nil
            end
            local resName = CommonHelper.GetSpineResName(role_id,useSkinID,useModel)
            local role_prfab = self.prefabLoader:Load(EResType.Spine, resName)
            self.roleGo = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleImg)
            self.roleGo:SetActive(true)
            self.initRolePos = self.roleGo.transform.localPosition
            if initMsgBgPos == nil then
                initMsgBgPos = self.uiElemsBinder.msgBg.transform.localPosition
            end
            self.initRoleScale = self.roleGo.transform.localScale
            self:UpdateRoleScaleAndPos()
            self:RefershRoleSpineState(role_id,useSkinID,useModel)
            if useSkinID == 1005005 then
                self.cxlURInteractive = CxlURInteractive.new(self.roleGo,self,self.uiResLoaderCmptCache)
                self.cxlURInteractive:SetSpineInteractive(self.spineInteractive)
                self.cxlURInteractive:SetBackSpine(self.inner_go)
            end
        end
    end
end

function M:RefershRoleSpineState(role_id,useSkinID,useModel,isDelay)
    if self.spineInteractive and self.timerTable then
        if isDelay then
            self.timerTable:Append(function()
                self.spineInteractive:InitAnim(self.roleGo,role_id,useSkinID,useModel)
            end,0.02,1)
        else
            self.spineInteractive:InitAnim(self.roleGo,role_id,useSkinID,useModel)
        end
    end
end

function M:OnUpdateRoleInfo()
    self:OnUpdateRolePos()
    self:UpdateMatchRole()
    self:RefreshFeel()
end

function M:UpdateRoleScaleAndPos2D()
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    local homeData = hallDiyDesignModel:GetCurHallDiyDesignData()
    if homeData.is2D then
        local skin_id = self.playerModel:GetHallSkinID()
        local role_id = self.playerModel:GetHallRoleID()
        if homeData.skinID == skin_id and homeData.roleID == role_id then
            local curScale = homeData.skinSize2D/100 - 0.5
            local curLocalPos = Vector3(homeData.skinX2D,homeData.skinY2D,1)
            curLocalPos.x = curLocalPos.x - 326
            curLocalPos.y = curLocalPos.y + 50
            local nowScale = self.initRoleScale*curScale
            self.uiElemsBinder.role2DImg.transform.localScale = nowScale
            self.uiElemsBinder.role2DImg.transform.localPosition = curLocalPos
        end
    end

    --副雀士
    if homeData.isVice then
        if homeData.viceIs2D then
            local curScale = homeData.viceSkinSize2D/100 - 0.5
            local curLocalPos = Vector3(homeData.viceSkinX2D,homeData.viceSkinY2D,1)
            curLocalPos.x = curLocalPos.x - 326
            curLocalPos.y = curLocalPos.y + 50
            local nowScale = self.initRoleScale2*curScale
            self.uiElemsBinder.role2DImg2.transform.localScale = nowScale
            self.uiElemsBinder.role2DImg2.transform.localPosition = curLocalPos
        end
    end
end

function M:UpdateRoleScaleAndPos( )
    if self.roleGo == nil then
        return
    end
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    local homeData = hallDiyDesignModel:GetCurHallDiyDesignData()
    if homeData.skinSize ~= 0 and homeData.skinSize ~= nil then
        local skin_id = playerModel:GetHallSkinID()
        local role_id = playerModel:GetHallRoleID()
        if homeData.skinID == skin_id and homeData.roleID == role_id then
            local curScale = homeData.skinSize/100 - 0.5
            local curLocalPos = Vector3(homeData.skinX,homeData.skinY,1);
            curLocalPos.x = curLocalPos.x
            self.roleGo.transform.localPosition = curLocalPos;
            local diff = curLocalPos - self.initRolePos;
            --self.uiElemsBinder.msgBg.transform.localPosition = Vector3((initMsgBgPos + diff/curScale).x,initMsgBgPos.y,1);
            local nowScale = self.initRoleScale*curScale;
            self.roleGo.transform.localScale = nowScale;
        end
    end
    --副雀士
    if homeData.isVice and self.roleGo2 then
        if homeData.viceSkinSize ~= 0 and homeData.viceSkinSize ~= nil then
            local curScale = homeData.viceSkinSize/100 - 0.5
            local curLocalPos = Vector3(homeData.viceSkinX,homeData.viceSkinY,1);
            curLocalPos.x = curLocalPos.x
            self.roleGo2.transform.localPosition = curLocalPos;
            local diff = curLocalPos - self.initRolePos2;
            --self.uiElemsBinder.msgBg.transform.localPosition = Vector3((initMsgBgPos + diff/curScale).x,initMsgBgPos.y,1);
            local nowScale = self.initRoleScale2*curScale;
            self.roleGo2.transform.localScale = nowScale;
        end
    end
end

function M:OnHomeUserData()
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local player_count = idx_to_player_count[self.multi_tab:GetSelectIdx()]
    local is_select_tw = self.taiwanMatchCmp:IsSelectTw()
    local user_base_data = playerModel:GetHomeUserBaseData(player_count,is_select_tw)
    if user_base_data ~= nil then
        local uiElemsBinder = self.uiElemsBinder
        if uiElemsBinder.rankedIcon ~= nil then
            UIHelper.LoadRankedIcon(uiElemsBinder.rankedIcon,user_base_data.stageLevel, user_base_data.player_count,self.uiResLoaderCmptCache,is_select_tw)
        end
        if uiElemsBinder.stageProgress ~= nil then
            if user_base_data.stageNextPt == 0 then
                uiElemsBinder.stageProgress.value = 1
            else
                uiElemsBinder.stageProgress.value = user_base_data.stagePt / user_base_data.stageNextPt
            end
        end
        if uiElemsBinder.stageProgressTxt ~= nil then
            if user_base_data.stageNextPt == 0 then
                uiElemsBinder.stageProgressTxt.text = user_base_data.stagePt
            else
                uiElemsBinder.stageProgressTxt.text = string.format("%s<color=#37487E><size=19>/%s</size></color>", user_base_data.stagePt, user_base_data.stageNextPt)
            end
        end
    end
    self:OnUpdateRolePos()
end

function M:OnUserAwaken(data,req_data)
    local cur_role_id = self.playerModel:GetHallRoleID()
    if req_data.roleID == cur_role_id then
        self:RefreshFeel()
    end
end

function M:OnGiveCulivateGift(data,req_data)
    local cur_role_id = self.playerModel:GetHallRoleID()
    if req_data.roleID == cur_role_id then
        self:RefreshFeel()
    end
end

function M:OnFeelValue(data)

    self:RefreshFeel()
end

function M:OnRoleExp(data)
    self:RefreshFeel()
end

function M:OnCMDRefreshCurrency()
    --重新刷新一次
end

function M:OnUpdateTimer()
    GameModules.ModelMgr:GetModel(EModelType.Lobby):readStageClassifies(true)
    if GameParam.IsOpenTaiWanMatch  then
        GameModules.ModelMgr:GetModel(EModelType.Lobby):readTwStageClassifies(true)
    end
end

function M:OnGuideClickEvent(event_type)
    if event_type == EnumDefine.GuideEvent.EnterMatch then
        self:OnClickMathItem(nil,1,4)
    end
end

function M:OnHallBgChange(res_name)
    local homeData = self.hallDiyDesignModel:GetCurHallDiyDesignData()
    local hall_bg_id = self.hallDiyDesignModel:GetUseHallBgId()
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local wear_skin_id = playerModel:GetHallSkinID()
    local cover_cfg = EnumDefine.Skin2HallBg[wear_skin_id]
    if cover_cfg then
        res_name = cover_cfg.cover_bg
        if wear_skin_id == 1002206 then --不破UR有两套背景
            if homeData.model == 1 then
                res_name = res_name .. "_2"
            end
        elseif wear_skin_id == 1005005 and homeData.is2D == false
            and self.cxlURInteractive and self.cxlURInteractive:GetStage() == 2 then
            res_name = res_name .. "_2"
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

            if wear_skin_id == 1005005 then
                if self.cxlURInteractive then
                    -- self.cxlURInteractive:SetFontSpine(self.inner_bg_front_go)
                end
            end
        end
    else
        if self.inner_bg_front_go then
            UITools.RemoveSelfClickHandle(self, self.inner_bg_front_go)
            FunctionUtil.destroy(self.inner_bg_front_go)
            self.inner_bg_front_go = nil
        end
    end
    if self.swimBgSpineInteractive then
        self.swimBgSpineInteractive:Destroy()
        self.swimBgSpineInteractive = nil
    end

    local isLive2dBg = GameHelper.IsLive2dBg(hall_bg_id)
    if ((isLive2dBg and cover_cfg == nil) or (isLive2dBg and homeData.is2D)) and not self.form_hall then
        if self.live2dHallBg then
            UITools.RemoveSelfClickHandle(self, self.live2dHallBg)
            FunctionUtil.destroy(self.live2dHallBg)
            self.live2dHallBg = nil
        end

        if hall_bg_id == 25010 then --冥滩
            local prefab = GameModules.ResMgr:LoadPrefab(EResType.HallBgPrefabs,"MintanSpecialHallBg")
            local go = FunctionUtil.newObject(prefab,self.uiElemsBinder.bg.transform)
            self.live2dHallBg = go
            local ele =  CommonHelper.GetUIElemBinder(self.live2dHallBg)
            local isShowXianShi = csharp.PlayerPrefs.GetInt(PrefsKey.hall_bg_state_25010, 0) == 0
            ele.mingtanBg:SetActive(not isShowXianShi)
            ele.xianshiBg:SetActive(isShowXianShi)
            self.uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EnumDefine.AtlasName.HallBg, "homepage_live2d_mintan",false,self.uiElemsBinder.bg)
            return
        elseif hall_bg_id == 25017 then --温泉
            self.swimBgSpineInteractive = SwimBgSpineInteractive.new(self.uiElemsBinder.bg.transform,self.uiElemsBinder.bgFrontRoot.transform,self)
            self.swimBgSpineInteractive:SetBgActive(false)
            self.timerTable:Append(function()
                self.swimBgSpineInteractive:SetBgActive(true)
                self.swimBgSpineInteractive:RefershBgState()
            end,0.03,1)
            self.swimBgSpineInteractive:SetMatchingFrontPos()
            return
        end
    end


    if res_name and (not self.form_hall) then
        if self.inner_go then
            FunctionUtil.destroy(self.inner_go)
        end
        self.uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EnumDefine.AtlasName.HallBg, res_name,false,self.uiElemsBinder.bg)

        if hall_bg_id == 25021 and (cover_cfg == nil or homeData.is2D) then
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

       
        if cover_cfg and (cover_cfg.inner_spine or cover_cfg.inner_ui) and homeData.is2D == false then
            if cover_cfg.inner_spine then
                local inner_prfab = self.prefabLoader:Load(EResType.NormalSpine, cover_cfg.inner_spine)
                self.inner_go = FunctionUtil.newObject(inner_prfab, self.uiElemsBinder.bg.transform)
            elseif cover_cfg.inner_ui then
                local inner_prfab = self.prefabLoader:Load(EResType.HallBgPrefabs, cover_cfg.inner_ui)
                self.inner_go = FunctionUtil.newObject(inner_prfab, self.uiElemsBinder.bg.transform)
            end

            if wear_skin_id == 1005005 then
                if self.cxlURInteractive then
                    self.cxlURInteractive:SetBackSpine(self.inner_go) 
                end
            end
        end
    end
end

function M:OnLoadHallBgPrefab(useSkinID)
    local matching_skinbg_cfg = EnumDefine.MatchingSkinHallBg[useSkinID]
    if matching_skinbg_cfg and self.form_hall then
        if self.inner_go then
            FunctionUtil.destroy(self.inner_go)
        end
        local inner_prfab = self.prefabLoader:Load(EResType.HallBgPrefabs, matching_skinbg_cfg.inner_ui)
        self.inner_go = FunctionUtil.newObject(inner_prfab, self.uiElemsBinder.roleEvent.transform)
        local ele =  CommonHelper.GetUIElemBinder(self.inner_go)
        if ele.triggerMechanism then
            UITools.AddSelfClickHandle(self, ele.triggerMechanism, self.OnClickTriggerMechanism,useSkinID,self.roleGo)
        end
    end
end

function M:OnClickTriggerMechanism(go,skin_id,roleGo)
    if skin_id == 1003004 then
        if self.inner_go then
            local ele =  CommonHelper.GetUIElemBinder(self.inner_go)
            ele.triggerMechanism.gameObject:SetActive(false)
        end
        Event.Brocast(InternalEvt.skin_game_trigger_fjsp_close)
    end
end

function M:OnTaiwanRankSettingUpdate()

    if not GameParam.IsOpenTaiWanMatch then
        local is_select_tw = self.taiwanMatchCmp:IsSelectTw() 
        if is_select_tw then
            self.taiwanMatchCmp:OnClickSwitch()
        end
    end
    self.taiwanMatchCmp:Init()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.WATCH_VIEW_GAME_TYPE_NAME_1
    uiElemsBinder.changeTxt.text = i18NStr.In_Match_Character
    uiElemsBinder.designTxt.text = i18NStr.DECORATION_PLAN_BTN
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.multi_tab:UpdateName({i18NStr.MATCHING_VIEW_PLYAER_4,i18NStr.MATCHING_VIEW_PLYAER_3})

    local feelBinder = self.feelBinder
    feelBinder.nameTxt.text = i18NStr.ROLE_FEELING_TXT
    feelBinder.awakenTxt.text = i18NStr.ROLE_AWAKE_TXT
    uiElemsBinder.newerTxt.text = i18NStr.newcomer_Mahjong_tab2

    if self.taiwanMatchCmp then
        self.taiwanMatchCmp:UpdateLanguage()
    end

    for k,v in pairs(self.stageBinders) do
        LocalizationUtil.UpdateUILanguage(v)
    end

    for k,v in pairs(self.stage3PBinders) do        
        LocalizationUtil.UpdateUILanguage(v)
    end

   

end

return M
