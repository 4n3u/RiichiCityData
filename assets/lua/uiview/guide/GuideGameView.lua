--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/8/1 17:48:23
    Comment:     Novice guide, no scalability at all!!!
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local EGameCmptType = require "ProceStates/Game/EGameCmptType"

local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

local ArrowDirType = {
    Left = 1,
    Right = 2,
    Up = 3,
    Down = 4
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.miss_timer = nil
    self.pass_timer = nil
    self.delay_timer = nil
    self.click_timer = nil
    self.can_click_next = false
    self.bubbles_pos = {}
    self.is_mobile = csharp.Application.isMobilePlatform
    --初始化bubble pos 
    local style19 = CommonHelper.GetUIElemBinder(uiElemsBinder.styles[19])
    for k,v in ipairs(style19.bubbles or {}) do
        local pos = v.transform.localPosition
        self.bubbles_pos[k] = pos
    end
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.showTable = TimerTable.new()
    self.guideTable = TimerTable.new()
    self.passTable = TimerTable.new()
    self:RefreshGuideStep()
end

function M:OnRefresh()
    self:RefreshGuideStep()
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.eventMask,self.OnClickEventMask)

    Event.AddSelfListener(self,InternalEvt.guide_click_ting,self.OnGuideClickTing)
    Event.AddSelfListener(self,InternalEvt.on_click_oper, self.OnClickOper)
    Event.AddSelfListener(self,"on_lizhi_select_out_card",self.OnLizhiSelectOutCard)
    Event.AddSelfListener(self,InternalEvt.on_youyou_xuangao_ting_select_out_card,self.OnLizhiSelectOutCard)
    Event.AddSelfListener(self,InternalEvt.on_guide_cd_timer_out,self.OnGuideCdTimerOut)
    Event.AddSelfListener(self,InternalEvt.on_game_result_score_close,self.OnGameResultScoreClose)

    Event.AddSelfListener(self,InternalEvt.on_guide_notice_event,self.OnGuideNoticeEvent)
    Event.AddSelfListener(self,InternalEvt.guide_out_card,self.OnGuideOutCard)


    ---一些按钮事件
    local ele17 = CommonHelper.GetUIElemBinder(uiElemsBinder.styles[17])
    UITools.AddSelfClickHandle(self,ele17.singleCloseVr,self.OnClickSingleVrClose)
    UITools.AddSelfClickHandle(self,ele17.singleClose,self.OnClickSingleClose)
    UITools.AddSelfClickHandle(self,ele17.scoreClose,self.OnClickScoreClose)
    UITools.AddSelfClickHandle(self,ele17.finalClose,self.OnClickFinalClose)
    UITools.AddSelfClickHandle(self,ele17.tingTip,self.OnClickTip)

    --一些按钮事件
    --Style19 
    local ele19 = CommonHelper.GetUIElemBinder(uiElemsBinder.styles[19])
    UITools.AddSelfClickHandle(self,ele19.roleGo,self.OnClickRoleHeadGo)
    UITools.AddSelfClickHandle(self,ele19.roleEnter,self.OnClickRoleEnter)
    UITools.AddSelfClickHandle(self,ele19.roleSelect,self.OnClickRoleSelect)
    UITools.AddSelfClickHandle(self,ele19.roleNewSelect,self.OnClickNewRoleSelect)
    UITools.AddSelfClickHandle(self,ele19.taskListArea,self.GoToNextStep)
    UITools.AddSelfClickHandle(self,ele19.chapterListArea,self.GoToNextStep)
    UITools.AddSelfClickHandle(self,ele19.roleCult,self.OnClickRoleCult)
    UITools.AddSelfClickHandle(self,ele19.clubEnter,self.OnCliclClubEnter)
    

    UITools.AddSelfClickHandle(self,ele19.helpTips,self.OnClickHelpTips)
    UITools.AddSelfClickHandle(self,ele19.selectGoods,self.OnClickSelectGoods)
    UITools.AddSelfClickHandle(self,ele19.sendGift,self.OnClickSendGift)
    UITools.AddSelfClickHandle(self,ele19.roleFav,self.OnClickRoleFav)
    UITools.AddSelfClickHandle(self,ele19.setEnter,self.OnClickSetEnter)
    UITools.AddSelfClickHandle(self,ele19.fanEnter,self.OnClickFanEnter)
    UITools.AddSelfClickHandle(self,ele19.closeSet,self.OnClickCloseSet)
    UITools.AddSelfClickHandle(self,ele19.matchEnter,self.OnClickMatchEnter)
    UITools.AddSelfClickHandle(self,ele19.warEnter,self.OnClickWarEnter)
    UITools.AddSelfClickHandle(self,ele19.stuBtn,self.OnClickStuBtn)
    UITools.AddSelfClickHandle(self,ele19.sevenBtn,self.OnClickSevenBtn)
    UITools.AddSelfClickHandle(self,ele19.roleNickNameEditor,self.OnClickRoleNickNameEditor)
    UITools.AddSelfClickHandle(self,ele19.addCPU,self.OnClickAddCPU)
    UITools.AddSelfClickHandle(self,ele19.banking,self.OnClickBanking)
    UITools.AddSelfClickHandle(self,ele19.welfare,self.OnClickWelfare)
    UITools.AddSelfClickHandle(self,ele19.glossaryBtn,self.OnClickGlossaryBtnBtn)
    UITools.AddSelfClickHandle(self,ele19.customerTips,self.OnClickCustomer)
    UITools.AddSelfClickHandle(self,ele19.fAQSelect,self.OnClickFAQSelect)
    UITools.AddSelfClickHandle(self,ele19.chatTips,self.OnClickChatTip)
    UITools.AddSelfClickHandle(self,ele19.youYouBtn,self.OnClickYouYou)
    UITools.AddSelfClickHandle(self,ele19.rankBackHall,self.OnClickRankBackHall)
    UITools.AddSelfClickHandle(self,ele19.mahjongStudy,self.OnClickMahjongStudy)
    UITools.AddSelfClickHandle(self,ele19.promotionEnter,self.OnClickPromotion)

    local ele33 = CommonHelper.GetUIElemBinder(uiElemsBinder.styles[33])
    UITools.AddSelfClickHandle(self,ele33.okBtn,self.OnOkBtnClick)

    local ele34 = CommonHelper.GetUIElemBinder(uiElemsBinder.styles[34])
    UITools.AddSelfClickHandle(self,ele34.okBtn,self.OnOkBtnClick)
    
    --退出
    UITools.AddSelfClickHandle(self,uiElemsBinder.exitBtn,self.OnClickExit)

    Event.AddSelfListener(self,InternalEvt.clear_red_dot,self.OnClearRedDot)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClearRedDot(redDotType)
    ---@type RedDotModel
    local redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    redDotModel:clearUserRedDot({redDotType})
    redDotModel:SetRedDot(redDotType, false)
end

function M:OnClickExit()

    local is_re_view = self.guideModel:GetIsReview()
    local point_step = self.guideModel:GetPointStep()
    if not is_re_view and point_step ~= nil then
        CommonHelper.GameFlowLog("guide_welcome_tutorial_skip_click",point_step)  
    end

    local guide_stage = self.guideModel:GetGuideStage()
    local guide_step = self.guideModel:GetGuideStep()
    if guide_stage == 4000 then
        CommonHelper.GameFlowLog("guide_rank_1_skip",guide_step)  
        self:Close()
    end
    Event.Brocast(InternalEvt.on_stu_guide_exit)
end


function M:MakePointNum()

    local is_re_view = self.guideModel:GetIsReview()
    local guide_stage = self.guideModel:GetGuideStage()
    local point_step = self.guideModel:GetPointStep()
    if not is_re_view and point_step ~= nil and point_step ~= 0 then
        if guide_stage == 4 then
            --打点
            CommonHelper.GameFlowLog("guide_first_num",point_step)     
        elseif guide_stage == 7 or guide_stage == 8 or guide_stage == 9 or guide_stage == 10 or guide_stage == 11  then
           CommonHelper.GameFlowLog("guide_second_num",point_step)     
        end
    end
end

function M:OnClickEventMask()

    local cur_cfg_item = self.guideModel:GetCurGuideCfg()
    if cur_cfg_item.guide_type == 1 then
        self.guideModel:GoToNextStep()
        if cur_cfg_item.show_role then
            Event.Brocast(InternalEvt.on_guide_click_event,EnumDefine.GuideEvent.ShowRole)
            self.guideModel:SetHideRole(false)
        end
    end
end


function M:RefreshGuideStep()

    local uiElemsBinder = self.uiElemsBinder
    local cur_cfg_item = self.guideModel:GetCurGuideCfg()
    local is_re_view = self.guideModel:GetIsReview()
    if cur_cfg_item then
        --设置开始数据
        if cur_cfg_item.set_game_start_data then
            self.guideModel:SetGameStartData(cur_cfg_item.set_game_start_data.data)
        end
        --进入牌桌，如果在牌桌中，则跳过
        if cur_cfg_item.open_act_run then
            local aim_act = self.activityModel:GetAimActivityByType(cur_cfg_item.open_act_run)
            if aim_act == nil then
                self.guideModel:GoToNextStep()
                return
            end
        end
        
        if cur_cfg_item.not_in_table_run then
            local curProceType = GameModules.ProceMgr:GetCurrProceType()
            if curProceType == EProceStateType.GuideGame then
                --这里需要补充，如果是不看剧情
                local is_review_guide = self.guideModel:GetIsReview()
                local root_select = self.guideModel:GetGuideSelect()
                local sub_select = self.guideModel:GetGuideSubSelect()
                local stage = self.guideModel:GetGuideStage()
                self.guideModel:GoToNextStep()
                return   
            end
        end

        ---必要等待
        if cur_cfg_item.start_wait_run then
            local is_wait = self.guideModel:GetIsWait()
            if not is_wait then
                self.guideModel:GoToNextStep()
                return 
            end
        end

        if cur_cfg_item.out_flag_run then
            if cur_cfg_item.out_flag_run ~= self.mark_flag then
                self.guideModel:GoToNextStep()
                return
            end
        end

        if cur_cfg_item.set_is_wait ~= nil then
            self.guideModel:SetIsWait(cur_cfg_item.set_is_wait)
        end


        if cur_cfg_item.truly_win_info then
            self.guideModel:SetTrulyWinInfo(cur_cfg_item.truly_win_info.data)
        end

        if not self.check_time_out then
            if cur_cfg_item.time_out_run then
                self.guideModel:GoToNextStep()
                return 
            end
        end
     

        --设置打点步骤
        if cur_cfg_item.point_step and not is_re_view then
            self.guideModel:SetPointStep(cur_cfg_item.point_step)
            self:MakePointNum()
        end

        --打点
        if cur_cfg_item.make_point and not is_re_view then
            --打点
            CommonHelper.GameFlowLog(cur_cfg_item.make_point)
        end

        local guide_type = cur_cfg_item.guide_type
        local style_idx = cur_cfg_item.style
        if cur_cfg_item.show_new_tag ~= nil then
            uiElemsBinder.guideTag:SetActive(cur_cfg_item.show_new_tag)
            uiElemsBinder.exitBtn:SetActive(cur_cfg_item.show_new_tag)
        end

        --跳过按钮
        if cur_cfg_item.show_exit_btn ~= nil then
            uiElemsBinder.exitBtn:SetActive(cur_cfg_item.show_exit_btn)
        end

        --牌刷光
        local light = cur_cfg_item.light 
        if light  then
            self:LightHandCard(true,light)
        end

        --关闭光
        local unlight =  cur_cfg_item.unlight
        if unlight  then
            self:LightHandCard(false,unlight)
        end

        --
        if cur_cfg_item.show_progress ~= nil then
            local view = UIHelper.FindView(UIViewDef.GuideProgress)
            if view then
                view:SetShow(cur_cfg_item.show_progress)                
            end
        end

        local go = nil

        if self.delay_timer ~= nil then
            self.delay_timer:Stop()
            self.delay_timer = nil
        end

        if cur_cfg_item.for_in then

            self.passTable:Append(function()

                local game = GameModules.ProceMgr:GetCurrProce():GetGame()
                local showActionComp = game:GetComponent(EGameCmptType.ShowAction)
                showActionComp:DisableAnim(true)
                showActionComp:DisableHand(true)
                Event.Brocast(InternalEvt.disable_auto_sound, true)
    
                local list = cur_cfg_item.data
                for k,v in pairs(list) do
                    Event.Brocast(v.event_name,v.data,v.data.user_id)
                end
               
                showActionComp:DisableAnim(false)
                showActionComp:DisableHand(false)
                Event.Brocast(InternalEvt.disable_auto_sound, false)

                if cur_cfg_item.auto == true then
                    self.guideModel:GoToNextStep()
                end  
            end,0,1)
            return 
        end

        self.delay_timer = self.showTable:Append(function()
            for k, v in pairs(uiElemsBinder.styles) do
                if k == style_idx then
                    go = v
                    v:SetActive(false)
                else
                    if k == 5 then
                        local ele = CommonHelper.GetUIElemBinder(v)
                        ele.point:SetActive(false)
                    end
                    v:SetActive(false)
                end
            end

            if uiElemsBinder.special.activeSelf then
                uiElemsBinder.special:SetActive(false)
            end
            if style_idx == 1 then
                self:GuideStyle1(go,cur_cfg_item)
            elseif style_idx == 2 then
                self:GuideStyle2(go,cur_cfg_item)
            elseif style_idx == 3 then
                self:GuideStyle3(go,cur_cfg_item)
            elseif style_idx == 4 then
                self:GuideStyle4(go,cur_cfg_item)
            elseif style_idx == 5 then
                self:GuideStyle5(go,cur_cfg_item)
            elseif style_idx == 6 then
                self:GuideStyle6(go,cur_cfg_item)
            elseif style_idx == 7 then
                self:GuideStyle7(go,cur_cfg_item)
            elseif style_idx == 8 then
                self:GuideStyle8(go,cur_cfg_item)
            elseif style_idx == 10 then
                self:GuideStyle10(go,cur_cfg_item)
            elseif style_idx == 11 then
                self:GuideStyle11(go,cur_cfg_item)
            elseif style_idx == 12 then
                self:GuideStyle12(go,cur_cfg_item)
            elseif style_idx == 13 then
                self:GuideStyle13(go,cur_cfg_item)
            elseif style_idx == 14 then
                self:GuideStyle14(go,cur_cfg_item)
            elseif style_idx == 15 then
                self:GuideStyle15(go,cur_cfg_item)
            elseif style_idx == 16 then
                self:GuideStyle16(go,cur_cfg_item)
            elseif style_idx == 17 then
                self:GuideStyle17(go,cur_cfg_item)
            elseif style_idx == 18 then
                self:GuideStyle18(go,cur_cfg_item)
            elseif style_idx == 19 then

                if cur_cfg_item.wait then
                    self.delay_timer = self.showTable:Append(function()
                        self:GuideStyle19(go,cur_cfg_item)
                    end,cur_cfg_item.wait,1)
                else
                    self:GuideStyle19(go,cur_cfg_item)
                end
            elseif style_idx == 20 then
                self:GuideStyle20(go,cur_cfg_item)
            elseif style_idx == 21 then
                self:GuideStyle21(go,cur_cfg_item)

            elseif style_idx == 22 then
                self:GuideStyle22(go,cur_cfg_item)

            elseif style_idx == 23 then
                self:GuideStyle22(go,cur_cfg_item)
            elseif style_idx == 24 then
                self:GuideStyle22(go,cur_cfg_item)

            elseif style_idx == 25 then
                self:GuideStyle22(go,cur_cfg_item)
            elseif style_idx == 26 then
                self:GuideStyle22(go,cur_cfg_item)
            elseif  style_idx == 27 then
                self:GuideStyle22(go,cur_cfg_item)
            elseif style_idx == 28 then
                self:GuideStyle22(go,cur_cfg_item)
            elseif style_idx == 30 then
                self:GuideStyle5(go,cur_cfg_item)
            elseif style_idx == 31 then
                self:GuideStyle31(go,cur_cfg_item)
            elseif style_idx == 32 then
                self:GuideStyle32(go,cur_cfg_item)
            elseif style_idx == 33 then
                if cur_cfg_item.wait then
                    self.delay_timer = self.showTable:Append(function()
                        self:GuideStyle33(go,cur_cfg_item)
                    end,cur_cfg_item.wait,1)
                else
                    self:GuideStyle33(go,cur_cfg_item)
                end
            elseif style_idx == 34 then
                self:GuideStyle34(go,cur_cfg_item)
            elseif style_idx == 35 then
                self:GuideStyle35(go,cur_cfg_item)
            end
            --log("GuideGameView:%s %s",style_idx,guide_type);

            if cur_cfg_item.start_event_name then
                Event.Brocast(cur_cfg_item.start_event_name, cur_cfg_item.start_event_data)
            end

            if guide_type == 1 then
                self.uiElemsBinder.eventMask:SetActive(true)
                self.uiElemsBinder.eventMask5:SetActive(false)
                self.uiElemsBinder.eventMask6:SetActive(false)
            elseif guide_type == 2 then
                --等待执行
                self.uiElemsBinder.eventMask:SetActive(false)
                self.uiElemsBinder.eventMask5:SetActive(false)
                self.uiElemsBinder.eventMask6:SetActive(false)
            elseif guide_type == 5 then
                self.uiElemsBinder.eventMask:SetActive(false)
                self.uiElemsBinder.eventMask5:SetActive(true)
                self.uiElemsBinder.eventMask6:SetActive(false)
            elseif guide_type == 3 then
                --自动执行
                if self.play_guide_cor ~= nil then
                    coroutine.stop(self.play_guide_cor)
                    self.play_guide_cor = nil
                end
                if cur_cfg_item.mask then
                    self.uiElemsBinder.eventMask6:SetActive(true)
                else
                    self.uiElemsBinder.eventMask6:SetActive(false)
                end
                self.play_guide_cor = coroutine.start(self.AutoPlayGuide, self,cur_cfg_item)
            elseif guide_type == 4 then
                --进入新手引导房间
                GameModules.ProceMgr:ChangeProce(EProceStateType.GuideGame)
                ---
            elseif guide_type == 6 then
                --播放剧情
                self.uiElemsBinder.eventMask:SetActive(false)
                self.uiElemsBinder.eventMask5:SetActive(false)
                self.uiElemsBinder.eventMask6:SetActive(false)
                local file_name = cur_cfg_item.story
                local delay_close = cur_cfg_item.delay_close
                CommonHelper.PlayStoryByFileName(file_name,function ()
                    --fix context !
                    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
                    guideModel:GoToNextStep()
                end,true,delay_close)
            end

            if cur_cfg_item.skip_to then
                if cur_cfg_item.re_view_end == true then
                    if not self.guideModel:GetIsReview() then
                        self.guideModel:SkipToStage(cur_cfg_item.skip_to)
                    end
                else
                    self.guideModel:SkipToStage(cur_cfg_item.skip_to)
                end     
            end

            if cur_cfg_item.is_end then
                self:Close()
            end

            --奖励
            if cur_cfg_item.rewards then
                CommonHelper.ShowReward(cur_cfg_item.rewards,function()
                    self.guideModel:GoToNextStep()
                end)
            end

            if cur_cfg_item.log then
                CommonHelper.GameFlowLog(cur_cfg_item.log,cur_cfg_item.log_arg)
            end

            --集中
            if cur_cfg_item.concentrated then
                self:MakeConcentrated(cur_cfg_item)
            end
            
        end,0.0,1)
    else
        self:Close()
    end
end

function M:AutoPlayGuide(cur_cfg_item)
    
    log("the cur_cfg_item is %s",TableUtil.ToString(cur_cfg_item))
    local event_name = cur_cfg_item.event_name
    local data = cur_cfg_item.data

    if event_name then
        if event_name == "show_ting_tips_after_out_card" then
            Event.Brocast(event_name,true,data)
        elseif event_name == "show_oper_cd_time" then
            Event.Brocast(event_name,data.bool,data.oper_fixed_time,data.oper_var_time)
        else
            Event.Brocast(event_name,data,data.user_id)
        end
    end

    if cur_cfg_item.wait then
        coroutine.wait(cur_cfg_item.wait)
    end
    if cur_cfg_item.auto == true then
        self.guideModel:GoToNextStep()
    end
end

--让手上的牌发光
function M:LightHandCard(flag,cards)
    if cards then
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        local gameTable = game:GetGameTable()
        local user_id = self.guideModel:GetGuideUserId()
        local room_data = self.guideModel:GetEnterRoomData()
        local pos_at = 1
        for k,v in pairs(room_data.players) do
            if v.user.user_id == user_id then
                pos_at = v.position_at
                break
            end
        end
    
        local player = gameTable:GetPlayer(pos_at + 1)
        player:ShowCardLight(flag,cards)
    end
end

function M:SetPosByHandCard(rtf,card_flag,index,offset)

    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local gameTable = game:GetGameTable()
    local lookPlayer = gameTable:GetLookPlayer()
    local lockCamera = game:GetLockCamera()
    local size = lockCamera.rect
    local uiCamera = GameModules.UIMgr:GetCamera()
    local pos = lookPlayer:GetHandCardPos(card_flag)
    local ui_pos = nil
    if pos then
        local view_pos = lockCamera:WorldToViewportPoint(pos)
        view_pos.x = view_pos.x * size.width + size.x
        view_pos.y = view_pos.y * size.height + size.y
        local worldPos = uiCamera:ViewportToWorldPoint(view_pos)
        rtf.transform.position = worldPos
        ui_pos  = rtf.anchoredPosition
    end
    return ui_pos
end

function M:GetPosByOutCard(rtf,card_flag,index,user_id)
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local gameTable = game:GetGameTable()
    local lockCamera = game:GetGameCamera()
    local uiCamera = GameModules.UIMgr:GetCamera()
  
    local room_data = self.guideModel:GetEnterRoomData()
    local pos_at = 1
    for k,v in pairs(room_data.players) do
        if v.user.user_id == user_id then
            pos_at = v.position_at
            break
        end
    end

    local lookPlayer = gameTable:GetPlayer(pos_at + 1)
    local pos = lookPlayer:GetOutCardPos(card_flag,index)
    local view_pos = lockCamera:WorldToViewportPoint(pos)

    local worldPos = uiCamera:ViewportToWorldPoint(view_pos)
    rtf.transform.position = worldPos
    local ui_pos = rtf.anchoredPosition
    return ui_pos
end

function M:GetPosByPullYouCard(rtf,card_flag,index,user_id)

    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local gameTable = game:GetGameTable()
    local lockCamera = game:GetGameCamera()
    local uiCamera = GameModules.UIMgr:GetCamera()
  
    local room_data = self.guideModel:GetEnterRoomData()
    local pos_at = 1
    for k,v in pairs(room_data.players) do
        if v.user.user_id == user_id then
            pos_at = v.position_at
            break
        end
    end

    local lookPlayer = gameTable:GetPlayer(pos_at + 1)
    local pos = lookPlayer:GetYouCardPos(card_flag,index)
    local view_pos = lockCamera:WorldToViewportPoint(pos)

    local worldPos = uiCamera:ViewportToWorldPoint(view_pos)
    rtf.transform.position = worldPos
    local ui_pos = rtf.anchoredPosition
    return ui_pos 
end

function M:GetPosByPublicCard(rtf,card_flag,index,user_id)
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local gameTable = game:GetGameTable()
    local lockCamera = game:GetGameCamera()
    local uiCamera = GameModules.UIMgr:GetCamera()
  
    local room_data = self.guideModel:GetEnterRoomData()
    local pos_at = 1
    for k,v in pairs(room_data.players) do
        if v.user.user_id == user_id then
            pos_at = v.position_at
            break
        end
    end

    local lookPlayer = gameTable:GetPlayer(pos_at + 1)
    local pos = lookPlayer:GetPublicCardPos(card_flag)
    local view_pos = lockCamera:WorldToViewportPoint(pos)
    local worldPos = uiCamera:ViewportToWorldPoint(view_pos)
    rtf.transform.position = worldPos
    local ui_pos = rtf.anchoredPosition
    return ui_pos
end



function M:GetPaiShanPos()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local gameTable = game:GetGameTable()
    local card = gameTable:GetPaiDuiCard()
    local pos = card:GetWorldPos()
    local lockCamera = game:GetGameCamera()
    local uiCamera = GameModules.UIMgr:GetCamera()
    local view_pos = lockCamera:WorldToViewportPoint(pos)
    local worldPos = uiCamera:ViewportToWorldPoint(view_pos)
    return worldPos
end

function M:GetBaoPos()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local gameTable = game:GetGameTable()
    local card = gameTable:GetBaoCard()
    local pos = card:GetWorldPos()
    local lockCamera = game:GetGameCamera()
    local uiCamera = GameModules.UIMgr:GetCamera()
    local view_pos = lockCamera:WorldToViewportPoint(pos)
    local worldPos = uiCamera:ViewportToWorldPoint(view_pos)
    return worldPos
end

function M:GuideStyle1(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    ele.content.text = i18NStr[cur_cfg_item.content]

    if cur_cfg_item.font_size then
        ele.content.fontSize = cur_cfg_item.font_size
    else
        ele.content.fontSize = 36
    end

    local role_src = cur_cfg_item.role_src
    if role_src then
        ele.roleImg.gameObject:SetActive(true)
        ele.roleImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Guide", role_src)
    else
        ele.roleImg.gameObject:SetActive(false)
    end
    ele.name.text = i18NStr[cur_cfg_item.name]
    if cur_cfg_item.sound ~= nil then
        SoundManager.PlayWithRole("guide",0,0, cur_cfg_item.sound, SoundType.Guide)
    end
end

function M:GuideStyle2(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    ele.content.text = i18NStr[cur_cfg_item.content]
    local in_pos = cur_cfg_item.in_pos
    if in_pos then
        local ui_pos = self:SetPosByHandCard(ele.rtf,in_pos.card)
        ui_pos.y = ui_pos.y + 60
        ui_pos.x = 0
        ele.rtf.anchoredPosition = ui_pos
    end
end

--带箭头指引（麻将子说明）
function M:GuideStyle3(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    local inner = cur_cfg_item.inner 
    for k,v in pairs(ele.list) do
        if k == inner then
            v:SetActive(true)
        else
            v:SetActive(false)
        end
    end

    local offset = cur_cfg_item.pos
    local in_pos = cur_cfg_item.in_pos
    if in_pos then
        local ui_pos =  self:SetPosByHandCard(ele.rtf,in_pos.card,in_pos.index)
        ui_pos.y = ui_pos.y + 60 + offset.y
        ui_pos.x = ui_pos.x + offset.x
        ele.rtf.anchoredPosition = ui_pos
    end

    ele.content.text = i18NStr[cur_cfg_item.content]
    if cur_cfg_item.ctpos then
        local ctpos = cur_cfg_item.ctpos
        ele.bgrtf.anchoredPosition = Vector2.New(ctpos.x,ctpos.y)
    else
        ele.bgrtf.anchoredPosition = Vector2.New(311,204)
    end
end

--如何合牌
function M:GuideStyle4(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    ele.content.text = i18NStr[cur_cfg_item.content]
    local in_pos = cur_cfg_item.in_pos
    if in_pos then
        local ui_pos = self:SetPosByHandCard(ele.rtf,in_pos.card)
        ui_pos.y = ui_pos.y + 60
        ui_pos.x = 0
        ele.rtf.anchoredPosition = ui_pos
    end

    self.passTable:Append(function()
        ele.outNode:SetActive(true)
        ele.inNode:SetActive(true)
    end,1,1)

end

--出牌指引
function M:GuideStyle11(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    ele.content.text = i18NStr[cur_cfg_item.content]
    if cur_cfg_item.target then
        local go = csharp.GameObject.Find(cur_cfg_item.target)
        if go then
            ele.rtf.transform.position = go.transform.position
            local ui_pos = ele.rtf.anchoredPosition
            if cur_cfg_item.cd then
                ui_pos.y = ui_pos.y + 40
                ele.rtf.anchoredPosition = ui_pos
            else

                ui_pos.x = ui_pos.x - 90
                ui_pos.y = ui_pos.y + 15
                ele.rtf.anchoredPosition = ui_pos
            end
        end
    end
end

--和牌类型引导
function M:GuideStyle6(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    ele.content.text = i18NStr[cur_cfg_item.content]
    local in_pos = cur_cfg_item.in_pos
    if in_pos then
        local ui_pos = self:SetPosByHandCard(ele.rtf,in_pos.card)
        ui_pos.y = ui_pos.y + 60
        ui_pos.x = 0
        ele.rtf.anchoredPosition = ui_pos
    end
end

--听牌引导
function M:GuideStyle7(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    ele.content.text = i18NStr[cur_cfg_item.content]
    local in_pos = cur_cfg_item.in_pos
    if in_pos then
        local ui_pos = self:SetPosByHandCard(ele.rtf,in_pos.card)
        ui_pos.y = ui_pos.y + 60
        ui_pos.x = 0
        ele.rtf.anchoredPosition = ui_pos
    end
end

--提问
function M:GuideStyle8(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    ele.content.text = i18NStr[cur_cfg_item.content]

    local in_pos = cur_cfg_item.in_pos
    if in_pos then
        ele.point.gameObject:SetActive(true)
        local ui_pos =  self:SetPosByHandCard(ele.point,in_pos.card,in_pos.index)
        ui_pos.y = ui_pos.y + 100
        ele.point.anchoredPosition = ui_pos
    else
        ele.point.gameObject:SetActive(false)
    end

    if cur_cfg_item.left_card then
        self:FouseCardContent(cur_cfg_item)
    end
end

--角色对话
function M:GuideStyle10(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    local show = cur_cfg_item.show

    if #show == 1 then

        ele.roles:SetActive(false)
        ele.role:SetActive(false)
        ele.roleRight:SetActive(false)

        local sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleImg, tostring(show[1].role).."_0")

        local cfg = show[1]
        if cur_cfg_item.dir ~= 2 then
            ele.role:SetActive(true)
            ele.role_center.sprite = sprite
            local role_rtf = ele.role_center.gameObject:GetComponent("RectTransform")
            role_rtf.sizeDelta = Vector2.New(cfg.size.x,cfg.size.y)
            role_rtf.anchoredPosition = Vector2.New(cfg.pos.x,cfg.pos.y)
    
        else
            ele.roleRight:SetActive(true)
            ele.role_right.sprite = sprite
            local role_rtf = ele.role_right.gameObject:GetComponent("RectTransform")
            role_rtf.sizeDelta = Vector2.New(cfg.size.x,cfg.size.y)
            role_rtf.anchoredPosition = Vector2.New(cfg.pos.x,cfg.pos.y)
        end
    else
        ele.roles:SetActive(true)
        ele.role:SetActive(false)
        ele.roleRight:SetActive(false)
        for k,v in pairs(show) do
           local role_rtf = ele["role"..k].gameObject:GetComponent("RectTransform")
            ele["role"..k].sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleImg, tostring(v.role).."_0")
            role_rtf.sizeDelta = Vector2.New(v.size.x,v.size.y)
            role_rtf.anchoredPosition = Vector2.New(v.pos.x,v.pos.y)
            if v.grey then
                ele["role"..k].color = Color(111/255, 111 / 255, 111 / 255, 1)
            else
                ele["role"..k].color = Color(1, 1,1, 1)
            end
        end
    end
    ele.name.text = i18NStr["role_name_"..cur_cfg_item.role]
    ele.content.text = i18NStr[cur_cfg_item.content]
end

--牌桌元素处理
function M:GuideStyle5(go,cur_cfg_item)

    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)

    if cur_cfg_item.font_size then
        ele.content.fontSize = cur_cfg_item.font_size
    else
        ele.content.fontSize = 32
    end
    ele.content.text = i18NStr[cur_cfg_item.content]
    for k,v in pairs(ele.focus or {}) do
        v:SetActive(k == cur_cfg_item.focus)
    end
    if cur_cfg_item.target then
        
        local aim = csharp.GameObject.Find(cur_cfg_item.target)
        local pos = aim.transform.position
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        local gameCamera = game:GetGameCamera()
        local uiCamera = GameModules.UIMgr:GetCamera()
        local view_pos = gameCamera:WorldToViewportPoint(pos)
        local worldPos = uiCamera:ViewportToWorldPoint(view_pos)
        go.transform.position = worldPos
    end

    if cur_cfg_item.arrow_pos then
        local arr_pos = cur_cfg_item.arrow_pos
        ele.arrowNode.anchoredPosition = Vector2.New(arr_pos.x,arr_pos.y)
    else
        ele.arrowNode.anchoredPosition = Vector2.New(0,0)
    end

    if cur_cfg_item.in_pos then
        local in_pos = cur_cfg_item.in_pos 
        local ui_pos =  self:SetPosByHandCard(ele.rtf,in_pos.card,in_pos.index)
        ui_pos.y = ui_pos.y + 60
        ele.rtf.anchoredPosition = ui_pos
    end

    if cur_cfg_item.in_pos_range then
        for k,v in pairs(cur_cfg_item.in_pos_range) do
            local ui_pos = self:SetPosByHandCard(ele.rtf,v,1)
            if ui_pos then
                ui_pos.y = ui_pos.y + 60
                ele.rtf.anchoredPosition = ui_pos
                break
            end
        end
    end


    if cur_cfg_item.out_pos then
        local out = cur_cfg_item.out_pos 
        local ui_pos =  self:GetPosByOutCard(ele.rtf,out.card,out.index,out.user_id)
        ele.rtf.anchoredPosition = ui_pos
    end

    if cur_cfg_item.you_pos then

        local out = cur_cfg_item.you_pos
        local ui_pos =  self:GetPosByPullYouCard(ele.rtf,out.card,out.index,out.user_id)
        ele.rtf.anchoredPosition = ui_pos

    end


    if cur_cfg_item.public_pos then
        local public = cur_cfg_item.public_pos 
        local ui_pos =  self:GetPosByPublicCard(ele.rtf,public.card,public.index,public.user_id)
        ele.rtf.anchoredPosition = ui_pos
    end

    --内容位置
    if cur_cfg_item.ctpos then
        local ctpos = cur_cfg_item.ctpos
        ele.bgrtf.anchoredPosition = Vector2.New(ctpos.x,ctpos.y)
    else
        ele.bgrtf.anchoredPosition = Vector2.New(-195,181)
    end

    if cur_cfg_item.point then

        local path = cur_cfg_item.point
        local aim_go = csharp.GameObject.Find(path)
        if aim_go then
            ele.point:SetActive(true)
            ele.point.transform.position = aim_go.transform.position
        end      
    else
        ele.point:SetActive(false)
    end

    if cur_cfg_item.pai_shan_pos then
        --牌山坐标偏移
        local pos = self:GetPaiShanPos()
        go.transform.position = pos
        local ui_pos = ele.rtf.anchoredPosition
        ui_pos.y = ui_pos.y + 80
        ele.rtf.anchoredPosition = ui_pos
    end

    if cur_cfg_item.bao_pai_pos then
        local pos = self:GetBaoPos()
        go.transform.position = pos
    end

    if cur_cfg_item.offset then
        --偏移
        local ui_pos = ele.rtf.anchoredPosition
        ui_pos.x = ui_pos.x + cur_cfg_item.offset.x
        ui_pos.y = ui_pos.y + cur_cfg_item.offset.y
        ele.rtf.anchoredPosition = ui_pos
    end

    if cur_cfg_item.static_pos then
        
        go.transform.localPosition = Vector2.New(cur_cfg_item.static_pos.x,cur_cfg_item.static_pos.y)
    end

end

function M:GuideStyle12(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    ele.content.text =  i18NStr[cur_cfg_item.content]

    local in_pos = cur_cfg_item.in_pos
    if in_pos then
        local ui_pos = self:SetPosByHandCard(ele.rtf,in_pos.card)
        ui_pos.y = ui_pos.y + 60
        ui_pos.x = 0
        ele.rtf.anchoredPosition = ui_pos
    end
end

--什么是断幺九
function M:GuideStyle13(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    ele.content.text = i18NStr[cur_cfg_item.content]
    local in_pos = cur_cfg_item.in_pos
    if in_pos then
        local ui_pos = self:SetPosByHandCard(ele.rtf,in_pos.card)
        ui_pos.y = ui_pos.y + 60
        ui_pos.x = 0
        ele.rtf.anchoredPosition = ui_pos
    end
end

--勾选操作按钮
function M:GuideStyle14(go,cur_cfg_item)
    go:SetActive(true)
    local point = cur_cfg_item.point
    if point then
        local aim_go = csharp.GameObject.Find(point)
        if aim_go then
            go.transform.position = aim_go.transform.position
        end
    end
end

--过长动效
function M:GuideStyle15(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    self:StopPassTimer()
    self.pass_timer = self.timerTable:Append(function()
        self.guideModel:GoToNextStep()
    end,2,1)
end

--清美气泡对话框
function M:GuideStyle16(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    ele.content.text = i18NStr[cur_cfg_item.content]
end

function M:GuideStyle17(go,cur_cfg_item) 
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    local close_type = cur_cfg_item.close_type
    if close_type == 1 then
        ele.point:SetActive(true)
        ele.tingTip:SetActive(false)
        ele.singleClose:SetActive(true)
        ele.scoreClose:SetActive(false)
        ele.finalClose:SetActive(false)
        ele.singleCloseVr:SetActive(false)
    elseif close_type == 2 then
        ele.point:SetActive(true)
        ele.tingTip:SetActive(false)
        ele.singleClose:SetActive(false)
        ele.scoreClose:SetActive(true)
        ele.finalClose:SetActive(false)
        ele.singleCloseVr:SetActive(false)
    elseif close_type == 3 then
        ele.point:SetActive(true)
        ele.tingTip:SetActive(false)
        ele.singleClose:SetActive(false)
        ele.scoreClose:SetActive(false)
        ele.finalClose:SetActive(true)
        ele.singleCloseVr:SetActive(false)
    elseif close_type == 4 then
        ele.point:SetActive(false)
        ele.tingTip:SetActive(true)
        ele.singleClose:SetActive(false)
        ele.scoreClose:SetActive(false)
        ele.finalClose:SetActive(false)
        ele.singleCloseVr:SetActive(false)

    elseif close_type == 5 then
        ele.point:SetActive(true)
        ele.tingTip:SetActive(false)
        ele.singleClose:SetActive(false)
        ele.scoreClose:SetActive(false)
        ele.finalClose:SetActive(false)
        ele.singleCloseVr:SetActive(true)
    end

    if cur_cfg_item.content then
        ele.content.text = i18NStr[cur_cfg_item.content]
        local target = cur_cfg_item.target
        if target then
            local go = csharp.GameObject.Find(target)
            if go then
                ele.tingTipRtf.transform.position = go.transform.position
            end
        else
            ele.tingTipRtf.anchoredPosition = Vector2.New(-100,232)
        end
    end
end

function M:GuideStyle18(go,cur_cfg_item) 
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    local in_pos = cur_cfg_item.in_pos
    if in_pos then
        local ui_pos =  self:SetPosByHandCard(ele.rtf,in_pos.card,in_pos.index)
        ui_pos.y = ui_pos.y + 100
        ele.rtf.anchoredPosition = ui_pos
    end
end


local preGuideTarget = nil;
function M:GuideStyle19(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    for k,v in pairs(ele.guides) do
        v:SetActive(false)
    end
    local vr_name = cur_cfg_item.vr_target or ""
    local guide_name = cur_cfg_item.guide_target
    local guide_target = ele[guide_name]
    local vr_target = ele[vr_name]
    local isSame = false
    if preGuideTarget == guide_target then
        isSame = true
    end
    if guide_target ~= nil then
        preGuideTarget = guide_target
        local target = cur_cfg_item.target 
        if target then
            local go = csharp.GameObject.Find(target)
            if go then
                guide_target.transform.position = go.transform.position
                if guide_name == "roleSelect" then
                    local tans = guide_target.gameObject:GetComponent("RectTransform")
                    local ui_pos = tans.anchoredPosition
                    ui_pos.y = ui_pos.y - 10
                tans.anchoredPosition = ui_pos
                elseif guide_name == "mahjongStudy" then
                    local tans = guide_target.gameObject:GetComponent("RectTransform")
                    local ui_pos = tans.anchoredPosition
                    ui_pos.y = ui_pos.y - 10
                    tans.anchoredPosition = ui_pos
                end
             end
        end
        ele.mask.gameObject:SetActive(true)
        guide_target:SetActive(true)
        if isSame == false then
            ele.mask:SquareExecute(ele.mask.gameObject, guide_target.gameObject, self.viewCanvas.gameObject)
        end
    else
        ele.mask.gameObject:SetActive(false)
    end
   
    local pos = cur_cfg_item.pos
    local size = cur_cfg_item.size
    local btype = cur_cfg_item.btype
    local bpos = cur_cfg_item.bpos
    local bele = nil
    for k,v in pairs(ele.bubbles) do
        if k == btype then
            v:SetActive(true)
            bele = CommonHelper.GetUIElemBinder(v)
        else
            v:SetActive(false)
        end
    end

    if cur_cfg_item.role_show == false then
        ele.roleRtf.gameObject:SetActive(false)
    else
        ele.roleRtf.gameObject:SetActive(true)
        ele.roleRtf.anchoredPosition = Vector2.New(pos.x,pos.y)
        ele.roleRtf.sizeDelta = Vector2.New(size.x,size.y)
    end

    if cur_cfg_item.mask_alpha ~= nil then
        ele.maskImg.color = Color(0, 0,0, cur_cfg_item.mask_alpha)
    else
        ele.maskImg.color = Color(0, 0,0, 0.6)
    end

    if bele then
        bele.content.text = i18NStr[cur_cfg_item.content]
        --气泡坐标
        if bpos then
            bele.rtf.anchoredPosition =  Vector2.New(bpos.x,bpos.y)
        else
            bele.rtf.anchoredPosition = self.bubbles_pos[btype]
        end
    end

    if vr_target then
        vr_target:SetActive(true)
    end 

end

function M:GuideStyle20(go,cur_cfg_item)

    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    ele.content.text = i18NStr[cur_cfg_item.content]
    local ting = cur_cfg_item.ting_card
    for k,v in pairs(ele.cards) do
        if k <= #ting then
            v:SetActive(true)
            local el = CommonHelper.GetUIElemBinder(v)
            local cardNum = ting[k].card_num
            el.wuYi:SetActive(cardNum == 0)
            el.cardNum:SetActive(cardNum > 0)
            el.cardNumTxt.text = tostring(cardNum) .. i18NStr.GAME_COMMON_ZHANG
            el.wuYiTxt.text = i18NStr.GAME_COMMON_WUYI
            local sprite = UIHelper.LoadUiCardFlag(26001,ting[k].ting_card,self.uiResLoaderCmptCache)
            el.cardFlag.sprite = sprite
        else
            v:SetActive(false)
        end
    end
end

--角色对话
function M:GuideStyle21(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    local show = cur_cfg_item.show

    if #show == 1 then

        ele.roles:SetActive(false)
        ele.role:SetActive(false)
        ele.roleRight:SetActive(false)

        local sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleImg, tostring(show[1].role).."_0")

        local cfg = show[1]
        if cur_cfg_item.dir ~= 2 then
            ele.role:SetActive(true)
            ele.role_center.sprite = sprite
            local role_rtf = ele.role_center.gameObject:GetComponent("RectTransform")
            role_rtf.sizeDelta = Vector2.New(cfg.size.x,cfg.size.y)
            role_rtf.anchoredPosition = Vector2.New(cfg.pos.x,cfg.pos.y)
    
        else
            ele.roleRight:SetActive(true)
            ele.role_right.sprite = sprite
            local role_rtf = ele.role_right.gameObject:GetComponent("RectTransform")
            role_rtf.sizeDelta = Vector2.New(cfg.size.x,cfg.size.y)
            role_rtf.anchoredPosition = Vector2.New(cfg.pos.x,cfg.pos.y)
        end
    else
        ele.roles:SetActive(true)
        ele.role:SetActive(false)
        ele.roleRight:SetActive(false)
        for k,v in pairs(show) do
           local role_rtf = ele["role"..k].gameObject:GetComponent("RectTransform")
            ele["role"..k].sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleImg, tostring(v.role).."_0")
            role_rtf.sizeDelta = Vector2.New(v.size.x,v.size.y)
            role_rtf.anchoredPosition = Vector2.New(v.pos.x,v.pos.y)
            if v.grey then
                ele["role"..k].color = Color(111/255, 111 / 255, 111 / 255, 1)
            else
                ele["role"..k].color = Color(1, 1,1, 1)
            end
        end
    end
    ele.name.text = i18NStr["role_name_"..cur_cfg_item.role]
    ele.content.text = i18NStr[cur_cfg_item.content]
end

function M:GuideStyle22(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    local in_pos = cur_cfg_item.in_pos
    if in_pos then
        local ui_pos = self:SetPosByHandCard(ele.rtf,in_pos.card)
        ui_pos.y = ui_pos.y + 60
        ui_pos.x = 0
        ele.rtf.anchoredPosition = ui_pos
    end
end

function M:GuideStyle31(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    local in_pos = cur_cfg_item.in_pos
    if in_pos then
        local ui_pos = self:SetPosByHandCard(ele.rtf,in_pos.card)
        ui_pos.y = ui_pos.y + 60
        ui_pos.x = 0
        ele.rtf.anchoredPosition = ui_pos
    end
    ele.content.text = i18NStr[cur_cfg_item.content]
end

function M:GuideStyle32(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)

    if cur_cfg_item.font_size then
        ele.content.fontSize = cur_cfg_item.font_size
    else
        ele.content.fontSize = 32
    end
    ele.content.text = i18NStr[cur_cfg_item.content]
    for k,v in pairs(ele.focus or {}) do
        v:SetActive(k == cur_cfg_item.focus)
    end
    if cur_cfg_item.target then
        local aim = csharp.GameObject.Find(cur_cfg_item.target)
        local pos = aim.transform.position
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        local gameCamera = game:GetGameCamera()
        local uiCamera = GameModules.UIMgr:GetCamera()
        local view_pos = gameCamera:WorldToViewportPoint(pos)
        local worldPos = uiCamera:ViewportToWorldPoint(view_pos)
        go.transform.position = worldPos
    end

  
    if cur_cfg_item.out_pos then
        local out = cur_cfg_item.out_pos 
        local ui_pos =  self:GetPosByOutCard(ele.rtf,out.card,out.index,out.user_id)
        ele.rtf.anchoredPosition = ui_pos
    end

    if cur_cfg_item.offset then
        --偏移
        local ui_pos = ele.rtf.anchoredPosition
        ui_pos.x = ui_pos.x + cur_cfg_item.offset.x
        ui_pos.y = ui_pos.y + cur_cfg_item.offset.y
        ele.rtf.anchoredPosition = ui_pos
    end
end

function M:GuideStyle33(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)
    local content_ele

    for i, v in ipairs(ele.contents) do
        local isShow = cur_cfg_item.content_type == i
        v:SetActive(isShow)
        if isShow then
            content_ele = CommonHelper.GetUIElemBinder(v)
        end
    end

    if cur_cfg_item.view and cur_cfg_item.target then
        local view = UIHelper.FindView(cur_cfg_item.view)
        if view and view.ViewGo then
            local target = view.ViewGo.transform:Find(cur_cfg_item.target)
            if target then
                ele.content.position = target.position
            end
        end
    end

    if self.style34RoleGo then
        self:UnloadRole(self.style34RoleGo)
        self.style34RoleGo = nil
    end

    --角色显示
    if cur_cfg_item.role_id then
        self.style34RoleGo = self:LoadRole(ele.roleRoot, cur_cfg_item.role_id, cur_cfg_item.skin_id, cur_cfg_item.model)
        if cur_cfg_item.skin_name then
            local skeleton = self.style34RoleGo:GetComponent("Spine.Unity.SkeletonGraphic")
            if skeleton then
                skeleton.Skeleton:SetSkin(cur_cfg_item.skin_name)
                skeleton.Skeleton:SetSlotsToSetupPose()
            end
            if cur_cfg_item.audio_name then
                SoundManager.StopAudioByType(SoundType.RoleAuto)
                if not cur_cfg_item.role_audio then
                    SoundManager.Play(cur_cfg_item.audio_name, SoundType.RoleAuto)
                else
                    SoundManager.PlayWithRole(cur_cfg_item.role_id,0,0, cur_cfg_item.audio_name, SoundType.RoleAuto,true)
                end
            end
        end
        ele.roleRoot.localScale = Vector3.one * cur_cfg_item.role_scale
        ele.roleRoot.localPosition = Vector3(cur_cfg_item.role_offset.x, cur_cfg_item.role_offset.y, 0)
    end

    local pos = ele.content.anchoredPosition
    ele.maskRect.position = ele.content.position
    ele.maskRect.anchoredPosition = pos + Vector2.New(cur_cfg_item.offset.x, cur_cfg_item.offset.y)
    ele.content.anchoredPosition = pos + Vector2.New(cur_cfg_item.content_offset.x, cur_cfg_item.content_offset.y)

    ele.maskRect.sizeDelta = Vector2.New(cur_cfg_item.size.x, cur_cfg_item.size.y)
    ele.mask:SquareExecute(ele.mask.gameObject, ele.maskRect.gameObject, self.viewCanvas.gameObject)
    if cur_cfg_item.disable_guide then
        self:DisableGuideAnim(ele.mask);
    end
    if cur_cfg_item.mask_alpha ~= nil then
        ele.maskImg.color = Color(0, 0,0, cur_cfg_item.mask_alpha)
    else
        ele.maskImg.color = Color(0, 0,0, 0.6)
    end

    for i, line in ipairs(content_ele.lines) do
        local isShow = cur_cfg_item.arrow_dir == i
        line:SetActive(isShow)
        if isShow and cur_cfg_item.line_pos then
            line.transform.anchoredPosition = Vector2(cur_cfg_item.line_pos.x, cur_cfg_item.line_pos.y)
        end
    end

    if content_ele.titleText then
        content_ele.titleText.text = i18NStr[cur_cfg_item.title]
    end
    content_ele.contentText.text = i18NStr[cur_cfg_item.content]

    ele.okBtnText.text = cur_cfg_item.ok_btn_text and i18NStr[cur_cfg_item.ok_btn_text] or i18NStr.SHINING_LADDER_CONTINUE
    
    if cur_cfg_item.content_type == 2 then
        SoundManager.Play("guide_show", SoundType.UI)
    end
    if cur_cfg_item.touch_dir then
        ele.sliderDir:SetActive(true)
    else
        ele.sliderDir:SetActive(false)
    end

    local lang = LocalizationUtil.GetLanguage()

    if lang == LanguageType.English and  cur_cfg_item.en_font_size  then
        content_ele.contentText.fontSize = cur_cfg_item.en_font_size 
    end
end

function M:GuideStyle34(go,cur_cfg_item)
    go:SetActive(true)
    local ele = CommonHelper.GetUIElemBinder(go)

    if self.style34RoleGo then
        self:UnloadRole(self.style34RoleGo)
        self.style34RoleGo = nil
    end

    self.style34RoleGo = self:LoadRole(ele.roleRoot, cur_cfg_item.role_id, cur_cfg_item.skin_id, cur_cfg_item.model)

    if cur_cfg_item.skin_name then
        local skeleton = self.style34RoleGo:GetComponent("Spine.Unity.SkeletonGraphic")
        if skeleton then
            skeleton.Skeleton:SetSkin(cur_cfg_item.skin_name)
            skeleton.Skeleton:SetSlotsToSetupPose()
        end
        if cur_cfg_item.audio_name then
            SoundManager.StopAudioByType(SoundType.RoleAuto)
            if not cur_cfg_item.role_audio then
                SoundManager.Play(cur_cfg_item.audio_name, SoundType.RoleAuto)
            else
                SoundManager.PlayWithRole(cur_cfg_item.role_id,0,0, cur_cfg_item.audio_name, SoundType.RoleAuto,true)
            end
        end
    end

    ele.roleRoot.localScale = Vector3.one * cur_cfg_item.role_scale
    ele.roleRoot.localPosition = Vector3(cur_cfg_item.role_offset.x, cur_cfg_item.role_offset.y, 0)

    ele.content.localPosition = Vector3(cur_cfg_item.content_offset.x, cur_cfg_item.content_offset.y, 0)
    ele.contentText.text = i18NStr[cur_cfg_item.content]

    ele.okBtnText.text = cur_cfg_item.ok_btn_text and i18NStr[cur_cfg_item.ok_btn_text] or i18NStr.SHINING_LADDER_CONTINUE

  
    SoundManager.Play("guide_show", SoundType.UI)
end

function M:GuideStyle35(go,cur_cfg_item)
    UIHelper.HideView(UIViewDef.GameResultSingle);
    Event.Brocast(InternalEvt.play_yimaneffect_by_event)
    coroutine.start(self.PlayYiMan,self,cur_cfg_item);

end

function M:PlayYiMan(cur_cfg_item)
    UIHelper.ShowView(UIViewDef.YiMan, cur_cfg_item.yimanInfo, EMjGameEndType.ZiMo)
    coroutine.wait(Configuration.const_config.YiMan_CineTime.float_value+0.3)
    Event.Brocast(InternalEvt.start_play_yiman)
end

function M:LoadRole(roleRoot, roleId, skinId, model)
    skinId = skinId or 0
    model = model or 0
    local resName = CommonHelper.GetSpineResName(roleId,skinId, model)
    local rolePrefab = self.uiResLoaderCmptCache:LoadPrefab(EResType.Spine, resName)
    local roleGo = FunctionUtil.newObject(rolePrefab, roleRoot)
    local trans = roleGo.transform
    trans.localPosition = Vector3.zero
    trans.localScale = Vector3.one
    return roleGo
end

function M:UnloadRole(go)
    if not go then
        return
    end

    FunctionUtil.destroy(go)
end

function M:OnOkBtnClick()
    local cur_cfg_item = self.guideModel:GetCurGuideCfg()
    if cur_cfg_item.ok_btn_callback then
        local func = self[cur_cfg_item.ok_btn_callback]
        if func then
            func(self)
        end
    else
        self:GoToNextStep()
    end
end

function M:OnPracticePreparationBtnClick()
    UIHelper.ShowView(UIViewDef.PracticePreparation)
    self:GoToNextStep()
end

function M:OnClickNewerNextCallBack()

    CommonHelper.GameFlowLog("tutorial_newbie")
    self.guideModel:GoToNextStep()
end

function M:OnClickRoleHeadGo()


    CommonHelper.GameFlowLog("guide_welcome_avatar_click")

    --UIHelper.ShowView(UIViewDef.PersonalCenter, 4)
    UIHelper.ShowView(UIViewDef.Role)
    self.guideModel:GoToNextStep()
end

function M:OnClickRoleEnter()
    CommonHelper.GameFlowLog("guide_welcome_role_click")
    UIHelper.ShowView(UIViewDef.Role)
    self.guideModel:GoToNextStep()
end

function M:OnClickRoleSelect()
    CommonHelper.GameFlowLog("guide_welcome_role_choose_click")
    self.guideModel:GoToNextStep()
end

function M:GoToNextStep()
    self.guideModel:GoToNextStep()
end

function M:OnClickAddCPU()
    Event.Brocast(InternalEvt.on_guide_click_event,EnumDefine.GuideEvent.AddCpu)
    self.guideModel:GoToNextStep()
end

function M:OnClickBanking()
    UIHelper.ShowView(UIViewDef.MoneyBanking)
    self.guideModel:GoToNextStep()
end

function M:OnClickWelfare()
    local moneyBankingView = UIHelper.FindView(UIViewDef.MoneyBanking)
    moneyBankingView:ClickWelfare()
    self.guideModel:GoToNextStep()
end

function M:OnClickRoleNickNameEditor()
    Event.Brocast(InternalEvt.on_guide_click_event,EnumDefine.GuideEvent.OpenRoleNameEditor)
    self.guideModel:GoToNextStep()
end

function M:OnClickNewRoleSelect( ... )
    Event.Brocast(InternalEvt.on_guide_click_event,EnumDefine.GuideEvent.ClickNewRole)
    self.guideModel:GoToNextStep()
end

function M:OnCliclClubEnter()
    UIHelper.ShowView(UIViewDef.ClubMain)
    self.guideModel:GoToNextStep()
end

function M:OnClickRoleCult()
    CommonHelper.GameFlowLog("guide_welcome_bonding_click")
    Event.Brocast(InternalEvt.on_guide_click_event,EnumDefine.GuideEvent.OpenCalt)
    self.guideModel:GoToNextStep()
end

function M:OnClickHelpTips()
    UIHelper.ShowView(UIViewDef.GameHelp,EnumDefine.HelpFromType.Hall)
    self.guideModel:GoToNextStep()
end

function M:OnClickSelectGoods()
    CommonHelper.GameFlowLog("guide_welcome_gift_click")
    Event.Brocast(InternalEvt.on_guide_click_event,EnumDefine.GuideEvent.SelectGoods)
    self.guideModel:GoToNextStep()
end

function M:OnClickSendGift()
    CommonHelper.GameFlowLog("guide_welcome_send_click")
    Event.Brocast(InternalEvt.on_guide_click_event,EnumDefine.GuideEvent.SendGift)
    self.guideModel:SetIsCostGift(true)
    self.guideModel:GoToNextStep()
end

function M:OnClickRoleFav()
    UIHelper.ShowView(UIViewDef.RoleFavorite,10001)
    Event.Brocast(InternalEvt.on_guide_click_event,EnumDefine.GuideEvent.ShowRole)
    self.guideModel:SetHideRole(false)
    self.guideModel:GoToNextStep()
    CommonHelper.GameFlowLog("guide_welcome_hobby_click")

end

function M:OnClickSetEnter()

    CommonHelper.GameFlowLog("guide_welcome_setting_click")
    UIHelper.ShowView(UIViewDef.GameMenu)
    self.guideModel:GoToNextStep()
end

function M:OnClickFanEnter()
    CommonHelper.GameFlowLog("guide_welcome_yaku_han_click")
    Event.Brocast(InternalEvt.on_guide_click_event,EnumDefine.GuideEvent.OpenFanType)
    self.guideModel:GoToNextStep()
end

function M:OnClickCloseSet()
   UIHelper.HideView(UIViewDef.GameSet)
   self.guideModel:GoToNextStep()
end

function M:OnClickMatchEnter()

    GameModules.ModelMgr:GetModel(EModelType.Lobby):readStageClassifies()
    self.guideModel:SetEnterMatch(true)
    self.guideModel:GoToNextStep()
    --打点
    CommonHelper.GameFlowLog("guide_welcome_ranked_match_click")
end

function M:OnClickWarEnter()

    CommonHelper.GameFlowLog("guide_welcome_star_east_only_click")
    Event.Brocast(InternalEvt.on_guide_click_event,EnumDefine.GuideEvent.EnterMatch)
    self.guideModel:GoToNextStep()
end

function M:OnClickStuBtn()
    self.guideModel:GoToNextStep()
end

function M:OnClickSevenBtn()
    self.guideModel:GoToNextStep()
end

function M:OnClickGlossaryBtnBtn()
    CommonHelper.GameFlowLog("homepage3_help_lexicon_entry_click",self.fromType)
    csharp.PlayerPrefs.SetInt("MahjongGlossary_Red", 1)
    local helpPanel=UIHelper.FindView(UIViewDef.GameHelp)
    if helpPanel ~= nil then
        helpPanel.uiElemsBinder.mahjongGlossaryRed:SetActive(false)
    end
    UIHelper.ShowView(UIViewDef.MahjongGlossary)
    Event.Brocast(InternalEvt.nurturanceRedUpdate)
    self.guideModel:GoToNextStep()
end

function M:OnClickCustomer()
    UIHelper.ShowView(UIViewDef.CustomerSystem)
    local redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.CustomerChatNewer})
    self.guideModel:GoToNextStep()
end

function M:OnClickFAQSelect()
    self.guideModel:GoToNextStep()
    local click_pos = self:GetClickScreenPos()
    Event.Brocast(InternalEvt.customer_guide_trigger,true,click_pos)
end

function M:OnClickChatTip()
    self.guideModel:GoToNextStep()
end

function M:OnClickYouYou()
    self.guideModel:StartSpecialGuide(2065)
end

function M:OnClickRankBackHall()
    self:GoToNextStep()
    local view = UIHelper.FindView(UIViewDef.Matching)
    if view then
        view:OnClickClose()
    end
end

function M:OnClickMahjongStudy()
    self:GoToNextStep()
    UIHelper.ShowView(UIViewDef.MahjongStudyMain)
end

function M:OnClickPromotion()
    self:GoToNextStep()
    UIHelper.ShowView(UIViewDef.PromotionInfo)
end

function M:OnClickPracticePreparation()
    self:GoToNextStep()
    UIHelper.ShowView(UIViewDef.PracticePreparation)
end

function M:OnClickGuideExit()

end

function M:OnGuideClickTing()
    local cur_cfg_item = self.guideModel:GetCurGuideCfg()
    if cur_cfg_item and cur_cfg_item.trigger_next then
        self.guideModel:GoToNextStep()
    end
end

function M:OnClickOper(actionType, actionInfo)
    local cur_cfg_item = self.guideModel:GetCurGuideCfg()
    if cur_cfg_item then
        if cur_cfg_item.action == actionType then
            self.guideModel:GoToNextStep()
        end
    end
end

function M:OnYouYouXuanGaoTingSelectOutCard()
    self.guideModel:GoToNextStep()
end

function M:OnLizhiSelectOutCard(params)
    self.guideModel:GoToNextStep()
end

function M:OnGuideCdTimerOut()
    self.check_time_out = true
    self.guideModel:GoToNextStep()
end

function M:OnGuideNoticeEvent(event_type)
    if event_type == EnumDefine.NoticeGuideEvent.SingleOpen then
        self.guideModel:GoToNextStep()
    elseif event_type == EnumDefine.NoticeGuideEvent.FinalOpen then
        self.guideModel:GoToNextStep()
    elseif  event_type == EnumDefine.NoticeGuideEvent.ScoreOpen then
        self.guideModel:GoToNextStep()
    elseif event_type == EnumDefine.NoticeGuideEvent.SettingClose then
        Event.Brocast(InternalEvt.on_guide_close_game_menu)
    elseif event_type == EnumDefine.NoticeGuideEvent.GameMenuClose then
        self.timerTable:Append(function()
            self.guideModel:GoToNextStep()
        end,1,1)

    elseif event_type == EnumDefine.NoticeGuideEvent.RoleCenterClose then
        log("EnumDefine.NoticeGuideEvent.RoleCenterClose ");
        self.guideModel:GoToNextStep()
        --打点
        CommonHelper.GameFlowLog("guide_role_end")
    end
end


function M:OnGameResultScoreClose()
    self.guideModel:GoToNextStep()

end

function M:OnClickSingleClose(go)
    go:SetActive(false)
    Event.Brocast(InternalEvt.on_guide_click_event,EnumDefine.GuideEvent.CloseSingle)
    local cur_cfg_item = self.guideModel:GetCurGuideCfg()
    if cur_cfg_item.auto_next then
        self.guideModel:GoToNextStep()
    end
end

function M:OnClickSingleVrClose(go)
    go:SetActive(false)
    self.guideModel:GoToNextStep()
end

function M:OnClickScoreClose(go)

    go:SetActive(false)
    Event.Brocast(InternalEvt.on_guide_click_event,EnumDefine.GuideEvent.CloseScore)
end

function M:OnClickFinalClose(go)
    go:SetActive(false)
    Event.Brocast(InternalEvt.on_guide_click_event,EnumDefine.GuideEvent.CloseFinal)
end

function M:OnClickTip()
    self.guideModel:GoToNextStep()
end

function M:OnGuideOutCard(card)
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.special.activeSelf then
        uiElemsBinder.special:SetActive(false)
    end

    local cur_cfg_item = self.guideModel:GetCurGuideCfg()
    if cur_cfg_item ~= nil then
        if cur_cfg_item.card then
            if cur_cfg_item.card == card.flag or (cur_cfg_item.card2 ~= nil and cur_cfg_item.card2 == card.flag) or
             (cur_cfg_item.card3 ~= nil and cur_cfg_item.card3 == card.flag) or (cur_cfg_item.card4 ~= nil and cur_cfg_item.card4 == card.flag) then
                --标记出什么牌
                if cur_cfg_item.mark_flag then
                    self.mark_flag = card.flag
                end
                self.guideModel:GoToNextStep()
                self:StopMissTimer()
            else
                if cur_cfg_item.not_that_card then
                    local go = uiElemsBinder.styles[cur_cfg_item.style]
                    local ele = CommonHelper.GetUIElemBinder(go)
                    ele.content.text = i18NStr[cur_cfg_item.not_that_card]
                end
                if cur_cfg_item.error_tips then

                    local go = uiElemsBinder.styles[cur_cfg_item.style]
                    local ele = CommonHelper.GetUIElemBinder(go)

                    local tip = cur_cfg_item.error_tips[card.flag]
                    if tip then
                        ele.content.text = i18NStr[tip] 
                    end
                end

            end    
        end
    end
end

function M:FouseCardContent(cfg)

    self.uiElemsBinder.special:SetActive(true)
    local card1 = cfg.left_card
    local ele = CommonHelper.GetUIElemBinder(self.uiElemsBinder.special)
    local pos_1 = self:SetPosByHandCard(ele.point1,card1)
    local size_x = (math.abs(pos_1.x) + 105) * 2
    ele.cardContent.sizeDelta = Vector2.New(size_x,size_x)
    ele.cardContent.anchoredPosition = Vector2(45,  pos_1.y - (size_x /2) + 100)
    ele.mask.gameObject:SetActive(true)
    ele.mask:SquareExecute(ele.mask.gameObject, ele.cardContent.gameObject, self.viewCanvas.gameObject)
end

function M:DisableGuideAnim(guideHighlightMask)
    if guideHighlightMask then
        local bitor = System.Reflection.BindingFlags.NonPublic | System.Reflection.BindingFlags.Instance;
        local resMgr = guideHighlightMask-- 获取 ResourceManager 实例的方式
        local resource_type = typeof(GuideHighlightMask);
        local widfieldInfo = tolua.getfield(resource_type, "widthValue", bitor);
        local heifieldInfo = tolua.getfield(resource_type, "heightValue", bitor);

        local curwidfieldInfo = tolua.getfield(resource_type, "curWidth", bitor);
        local curheifieldInfo = tolua.getfield(resource_type, "curHeight", bitor);
        local wid = widfieldInfo:Get(resMgr)
        local hei = heifieldInfo:Get(resMgr)
        curwidfieldInfo:Set(resMgr, wid-1)
        curheifieldInfo:Set(resMgr, hei-1)
    end
end

function M:StopMissTimer()
    if self.miss_timer ~= nil then
        self.miss_timer:Stop()
        self.miss_timer = nil
    end
end

function M:StopPassTimer()

    if self.pass_timer ~= nil then
        self.pass_timer:Stop()
        self.pass_timer = nil
    end
end

function M:StopClickTimer()
    if self.click_timer ~= nil then
        self.click_timer:Stop()
        self.click_timer = nil
    end
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()

    if self.play_guide_cor ~= nil then
        coroutine.stop(self.play_guide_cor)
        self.play_guide_cor = nil
    end

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.showTable then
        self.showTable:Clear()
        self.showTable = nil
    end

    if self.guideTable then
        self.guideTable:Clear()
        self.guideTable = nil
    end

    if self.passTable then
        self.passTable:Clear()
        self.passTable = nil
    end

    self:StopMissTimer()
    self:StopPassTimer()
    self:StopClickTimer()
end

function M:MakeConcentrated(cur_cfg_item)
    local styles = self.uiElemsBinder.styles
    local ele = CommonHelper.GetUIElemBinder(styles[29])
    local concentrated = cur_cfg_item.concentrated
    ele.obj:SetActive(true)
    ele.focusRtf.sizeDelta = cache_vec3:Set(concentrated.width,concentrated.height,0)


    local in_pos = concentrated.in_pos
    if in_pos then
        local ui_pos = self:SetPosByHandCard(ele.focusRtf,in_pos.card)
        ele.focusRtf.anchoredPosition = ui_pos
    end

    local offset = concentrated.offset
    if offset then
        local ui_pos = ele.focusRtf.anchoredPosition
        ui_pos.x = ui_pos.x + offset.x
        ui_pos.y = ui_pos.y + offset.y
        ele.focusRtf.anchoredPosition = ui_pos
    end
    ele.mask:SquareExecute(ele.focusRtf.gameObject, ele.focusRtf.gameObject, self.viewCanvas.gameObject)

end

function M:IsActiveStyle(idx)
    
    local uiElemsBinder = self.uiElemsBinder
    local styleGo = uiElemsBinder.styles[idx]
    if styleGo then
        return styleGo.activeSelf    
    end
    return false
end

function M:GetClickScreenPos()
    
    local screenPos = nil
    if self.is_mobile then
        if csharp.Input.touchCount <= 0 then
            return
        end
        screenPos = csharp.Input.GetTouch(0).position
    else
        screenPos = csharp.Input.mousePosition
    end
    screenPos.z = 0
    return screenPos
end

function M:UpdateLanguage()
   local uiElemsBinder = self.uiElemsBinder
   LocalizationUtil.UpdateUILanguage(uiElemsBinder)
   local styles = uiElemsBinder.styles

   local style1 = CommonHelper.GetUIElemBinder(styles[1])
   style1.name.text = i18NStr.GUIDE_STYLE_TITLE_1

   --麻将种类
   local style2 = CommonHelper.GetUIElemBinder(styles[2])
   style2.title.text = i18NStr.GUIDE_MJ_CLASS
   style2.wanName.text = i18NStr.GUIDE_MJ_WANZI
   style2.tongName.text = i18NStr.GUIDE_MJ_TONGZI
   style2.suoName.text = i18NStr.GUIDE_MJ_SUOZI
   style2.fengName.text = i18NStr.GUIDE_MJ_FENG
   style2.sangyuanName.text = i18NStr.GUIDE_MJ_SANGYUAN

   --日语标注
   local lang = LocalizationUtil.GetLanguage()
   if lang == LanguageType.Japanese then
        style2.wanTip.text = "(マンズ)"
        style2.tongTip.text = "(ピンズ)"
        style2.suoTip.text = "(ソーズ)"
        style2.fengTip.text = "(フォンパイ)"
        style2.sangYuanTip.text = "(サンゲンパイ)"
   else
        style2.wanTip.text = ""
        style2.tongTip.text = ""
        style2.suoTip.text = ""
        style2.fengTip.text = ""
        style2.sangYuanTip.text = ""
   end

   --如何和牌
   local style4 = CommonHelper.GetUIElemBinder(styles[4])
   style4.title.text = i18NStr.GUIDE_MJ_HE
   style4.outName.text = i18NStr.GUIDE_MJ_OUT
   style4.inName.text = i18NStr.GUIDE_MJ_IN

--    和牌类型
   local style6 = CommonHelper.GetUIElemBinder(styles[6])
   style6.title.text = i18NStr.GUIDE_MJ_HE_TYPE
   style6.sunZi.text = i18NStr.GUIDE_MJ_SUNZI
   style6.sunZi2.text = i18NStr.GUIDE_MJ_SUNZI
   style6.sunZi3.text = i18NStr.GUIDE_MJ_SUNZI
   style6.keZi.text = i18NStr.GUIDE_MJ_KEZI
   style6.duiZi.text = i18NStr.GUIDE_MJ_DUIZI


     --日语标注
     local lang = LocalizationUtil.GetLanguage()
     if lang == LanguageType.Japanese then
        style6.sunZiTip.text = "（シュンツ）"
        style6.sunZiTip2.text = "（シュンツ）"
        style6.sunZiTip3.text = "（シュンツ）"
        style6.keZiTip.text = "（コーツ）"
        style6.duiZiTip.text = "（トイツ）"
     else
          style6.sunZiTip.text = ""
          style6.sunZiTip2.text = ""
          style6.sunZiTip3.text = ""
          style6.keZiTip.text = ""
          style6.duiZiTip.text = ""
     end


   --听牌
   local style7 = CommonHelper.GetUIElemBinder(styles[7])
   style7.title.text = i18NStr.GUIDE_MJ_TING
   style7.tingPai.text = i18NStr.GUIDE_MJ_TING
   style7.keZi.text = i18NStr.GUIDE_MJ_SUNZI
   style7.keZi2.text = i18NStr.GUIDE_MJ_KEZI
   style7.sunZi.text = i18NStr.GUIDE_MJ_KEZI
   style7.sunZi2.text = i18NStr.GUIDE_MJ_DUIZI

     --日语标注
     local lang = LocalizationUtil.GetLanguage()
     if lang == LanguageType.Japanese then
        style7.sunZiTip.text = "（コーツ）"
        style7.keZiTip2.text = "（シュンツ）"
        style7.sunZiTip2.text = "（トイツ）"
        style7.keZiTip3.text = "（コーツ）"
     else
          style7.sunZiTip.text = ""
          style7.keZiTip2.text = ""
          style7.sunZiTip2.text = ""
          style7.keZiTip3.text = ""
     end

   --役牌  
   local style12 = CommonHelper.GetUIElemBinder(styles[12])
   style12.title.text = i18NStr.GUIDE_MJ_YI
   style12.sanyuan.text = i18NStr.GUIDE_MJ_SANGYUAN
   style12.feng.text = i18NStr.GUIDE_MJ_CH_FENG
   style12.ziFeng.text = i18NStr.GUIDE_MJ_ZJ_FENG
   style12.tip.text = i18NStr.GUIDE_MJ_UNCHANGE
   style12.dongFeng.text = i18NStr.GUIDE_MJ_ZJ_DONG
   style12.xiJia.text = i18NStr.GUIDE_MJ_XI

   --什么是段幺九
   local style13 = CommonHelper.GetUIElemBinder(styles[13])
   style13.title.text = i18NStr.GUIDE_MJ_WHAT_DUANYAOJIU
   style13.tabName1.text = i18NStr.GUIDE_MJ_DUANYAOJIU
   style13.tabName2.text = i18NStr.GUIDE_MJ_CANNOT_HAVE

   ---麻將的組成
   local style22 = CommonHelper.GetUIElemBinder(styles[22])
   style22.title.text = i18NStr.guide_new_study_6004
   style22.content1.text = i18NStr.guide_new_study_6005
   style22.content2.text = i18NStr.guide_new_study_6006

   local style23 = CommonHelper.GetUIElemBinder(styles[23])
   style23.title.text = i18NStr.guide_new_study_6004
   style23.content.text = i18NStr.guide_new_study_6010
   style23.tipTxt1.text = i18NStr.guide_new_study_6011
   style23.tipTxt2.text = i18NStr.guide_new_study_6012
   style23.tipTxt3.text = i18NStr.guide_new_study_6013

   local style24 = CommonHelper.GetUIElemBinder(styles[24])
   style24.title.text = i18NStr.guide_new_study_6004
   style24.tipTxt.text = i18NStr.guide_new_study_6015
   style24.content.text = i18NStr.guide_new_study_6014

   local style25 = CommonHelper.GetUIElemBinder(styles[25])
   style25.title.text = i18NStr.guide_new_study_6004
   style25.tipTxt.text = i18NStr.guide_new_study_6017
   style25.content.text = i18NStr.guide_new_study_6016


   local style27 = CommonHelper.GetUIElemBinder(styles[27])
   style27.title.text = i18NStr.guide_new_study_6004
   style27.tipTxt.text = i18NStr.guide_new_study_6019
   style27.content.text = i18NStr.guide_new_study_6018


   local style28 = CommonHelper.GetUIElemBinder(styles[28])
   style28.title.text = i18NStr.guide_new_study_6004
   style28.tipTxt1.text = i18NStr.guide_new_study_6021
   style28.tipTxt2.text = i18NStr.guide_new_study_6022
   style28.content.text = i18NStr.guide_new_study_6018


   local style26 = CommonHelper.GetUIElemBinder(styles[26])
   style26.title.text = i18NStr.guide_new_study_6004
   style26.tipTxt1.text = i18NStr.guide_new_study_6008
   style26.tipTxt2.text = i18NStr.guide_new_study_6009
   style26.content.text = i18NStr.guide_new_study_6007


   local style32 =  CommonHelper.GetUIElemBinder(styles[32])
   style32.tongMen.text = i18NStr.CHILL_MAHJONG_TUTORIAL_6
   style32.tongShu.text = i18NStr.CHILL_MAHJONG_TUTORIAL_7

end


return M
