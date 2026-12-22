local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack) 
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)

    self.tableTable = nil
    self.countdownTimer = nil
    self.last_skip_go = nil
    self.cache_action_data = nil
    self.cache_signed_flag = nil
    self.action_pull_you = nil
    self.action_gang = nil
    self.action_zimo = nil
    self.action_xuangao = nil
    self.action_lizhi = nil
    self.is_select_lizhi = nil
    self.is_can_in_card = false
    self.gang_action_type = nil
    self.cache_action_oper_data = nil
end

--[[
    is_recv_enter_room是否在进入界面前一句收到进入房间消息
]]
function M:OnShow()
    self.tableTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    local id = self.bagpackModel:GetEquipID(EnumDefine.ItemType.CardBack)
    local spr = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CardsBg, "back_"..id)
    uiElemsBinder.cardBg.sprite = spr
    self:UpdateOperBtnsLanguage();
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.outCardBtn, self.OnClickOutCard)
    UITools.AddSelfClickHandle(self, uiElemsBinder.keepCardBtn, self.OnClickKeepCard)
    UITools.AddSelfClickHandle(self, uiElemsBinder.baYouBtn, self.OnClickPullYou)
    UITools.AddSelfClickHandle(self, uiElemsBinder.gangBtn, self.OnClickBuGang)
    UITools.AddSelfClickHandle(self, uiElemsBinder.liZhiBtn, self.OnClickLiZhi)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tingBtn, self.OnClickTing)
    UITools.AddSelfClickHandle(self, uiElemsBinder.liZhiRetBtn, self.OnClickLizhiRet)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ziMoBtn, self.OnClickZiMo)

    
    UITools.AddSelfClickHandle(self, uiElemsBinder.cardBg.gameObject, self.OnClickCardBg)
    Event.AddSelfListener(self, InternalEvt.on_youyou_out_card_info, self.OnYouYouOutCardInfo)
    Event.AddSelfListener(self, InternalEvt.on_youyou_hand_draw_card_opt, self.OnYouYouHandDrawCardOpt)
    Event.AddSelfListener(self, InternalEvt.on_youyou_opt_skip,self.OnYouYouOptSkip)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_game_start,self.OnCmdGameStart)
    Event.AddSelfListener(self, NetEvt.cmd_game_end, self.OnCmdGameStart)
    Event.AddSelfListener(self, InternalEvt.on_youyou_pullyou_before,self.OnYouYouPullYouBefore)
    Event.AddSelfListener(self, InternalEvt.on_click_oper, self.OnClickOper)    
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
    if self.tableTable then
        self.tableTable:Clear()
        self.tableTable = nil
    end
end

function M:StopCountDownTimer()
    if self.countdownTimer then
        self.countdownTimer:Stop()
        self.countdownTimer = nil
    end
end

function M:UpdateOperBtnsLanguage()
    local btns = self.uiElemsBinder.operBtns;
    local lan_name = string.format("_language_%s", "operBtns")
    local lan_keys = self.uiElemsBinder[lan_name]
    for idx, lan_key in pairs(lan_keys) do
        UIHelper.LoadTableBtnsIcon(btns[idx],lan_key,self.uiResLoaderCmptCache,true)
    end
end

function M:ShowInfo()
    

end

--是否可以手动补牌
function M:OnYouYouOutCardInfo(flag,last_flag,data)
    self.is_can_in_card = false
    local uiElemsBinder = self.uiElemsBinder
    if flag then
        local can_in_card = data.is_can_in_card
        local has_card_out = data.out_card_list and #data.out_card_list > 0
        if can_in_card then
            local proceNormalRoom = GameModules.ProceMgr:GetCurrProce()
            local gameNormal = proceNormalRoom:GetGame()
            local look_player = gameNormal:GetLookPlayer()
            local draw_card_pos = look_player:GetDrawCardWorldPos()
            --坐标转换
            local camera3D = gameNormal.lockCamera
            local uiCamera = GameModules.UIMgr:GetCamera()
            local view_pos = camera3D:WorldToViewportPoint(draw_card_pos)
            local worldPos = uiCamera:ViewportToWorldPoint(view_pos)
            uiElemsBinder.cardBg.transform.position = worldPos
            uiElemsBinder.cardBg.gameObject:SetActive(true)
            self.is_can_in_card = true
            if has_card_out then
                --有牌可出，且可以补牌
                uiElemsBinder.disableNode:SetActive(true)
                uiElemsBinder.forceNode:SetActive(false)
            else
                uiElemsBinder.disableNode:SetActive(false)
                uiElemsBinder.forceNode:SetActive(true)
            end
        else
            uiElemsBinder.cardBg.gameObject:SetActive(false)
        end

        local show_str = ""
        if last_flag == -1 then
            show_str = i18NStr.CHILL_MAHJONG_OUT_CARD_RANDOM
            uiElemsBinder.operNode:SetActive(true)
        else
            --显示能出什么牌
            if has_card_out and (not data.is_self_in_card ) then
                local out_card_type = {}
                local last_out_card_flag = last_flag & 0xFF
                if last_out_card_flag ~= nil then
                    local card_type = GameHelper.GetCardType(last_out_card_flag)
                    local card_type_str = ""
                    local flag_num =  GameHelper.GetCardNum(last_out_card_flag)
                    local fm_str = ""
                    if card_type == 1 then
                        -- card_type_str = "筒子" 
                        fm_str = i18NStr.CHILL_MAHJONG_DISCARD_ANY_PIN_TILE
                    end
                    if card_type == 2 then
                        -- card_type_str = "索子"
                        fm_str = i18NStr.CHILL_MAHJONG_DISCARD_ANY_SOU_TILE
                    end
                    if card_type == 3 then
                        -- card_type_str = "万子"
                        fm_str = i18NStr.CHILL_MAHJONG_DISCARD_ANY_MAN_TILE
                    end
                    if card_type == 4 then
                        -- card_type_str = "字"
                    end
        
                    if flag_num > 0 then
                        -- show_str = string.format("可出数字为%s牌，",flag_num)
                        show_str = string.format(fm_str,flag_num)
                    end
                    -- show_str = show_str..string.format("%s牌",card_type_str)
                    if data.is_can_in_card then
                    -- show_str = show_str.."或补牌" 
                    end
    
                    uiElemsBinder.operNode:SetActive(true)
                else
                    uiElemsBinder.operNode:SetActive(false)
                end
            else
                if can_in_card then
                    show_str = i18NStr.CHILL_MAHJONG_NO_MATCHES_TIP
                    uiElemsBinder.operNode:SetActive(true)
                else
                    uiElemsBinder.operNode:SetActive(false)
                end
            end
        end
        uiElemsBinder.operTxt.text = show_str
    else

        uiElemsBinder.operNode:SetActive(false)
        uiElemsBinder.cardBg.gameObject:SetActive(false)
    end
    self.cache_action_data = nil 
end

--手动补牌可选操作
function M:OnYouYouHandDrawCardOpt(flag,data,actions)

    self.action_pull_you = nil
    self.action_gang = nil
    self.action_zimo = nil
    self.action_lizhi = nil
    self.action_xuangao = nil

    self.cache_action_oper_data = {
        flag = flag,
        data = data,
        actions = actions,
        draw_out = false
    }
    local uiElemsBinder = self.uiElemsBinder
    if flag then
        local in_card = data.in_card
        local can_out  = false
        for k,flag in pairs(data.out_card_list or {}) do
            if flag == in_card then
                can_out = true
                break
            end
        end

        local can_pull_you = false
        local can_gang = false
        local can_zimo = false
        local can_xuan_gao_ting = false
        local can_lizhi = false

        for k,v in pairs(actions or {}) do
            if v.action == EMjActionType.ActionZiMo then
                can_zimo = true
                self.action_zimo = v
            end
            if v.action == EMjActionType.ActionPullYou then
                can_pull_you = true
                self.action_pull_you = v
            end

            if GameHelper.IsActionGang(v.action) then
                can_gang = true
                self.action_gang = v
                self.gang_action_type = v.action
            end

            if v.action == EMjActionType.ActionYouYouXuanGaoTing then
                can_xuan_gao_ting = true
                self.action_xuangao = v
            end

            if v.action == EMjActionType.ActionLiZhi then
                can_lizhi = true
                self.action_lizhi = v
            end
        end

        local is_in_guide = CommonHelper.IsInGuide()
        if is_in_guide then
            uiElemsBinder.keepCardBtn:SetActive(false)
        else
            uiElemsBinder.keepCardBtn:SetActive(true)
        end
        
        self.cache_action_oper_data.draw_out = can_out
        if can_out or can_pull_you or can_gang or can_zimo or  can_lizhi or can_xuan_gao_ting then
            uiElemsBinder.outCardBtn:SetActive(false)
            uiElemsBinder.baYouBtn:SetActive(can_pull_you)
            uiElemsBinder.gangBtn:SetActive(can_gang)
            uiElemsBinder.ziMoBtn:SetActive(can_zimo)
            uiElemsBinder.actionNode:SetActive(true)
            uiElemsBinder.liZhiBtn:SetActive(can_lizhi)
            uiElemsBinder.tingBtn:SetActive(can_xuan_gao_ting) 
            uiElemsBinder.liZhiRetBtn:SetActive(false)
        else
            uiElemsBinder.actionNode:SetActive(false)
        end
    else
        uiElemsBinder.actionNode:SetActive(false)
    end
    uiElemsBinder.cardBg.gameObject:SetActive(false)
end 

--跳过操作
function M:OnYouYouOptSkip(flag,seat_idx)
    local uiElemsBinder = self.uiElemsBinder
    local aim_go = uiElemsBinder.passGos[seat_idx]
    aim_go:SetActive(flag)
    uiElemsBinder.operNode:SetActive(false)
    uiElemsBinder.actionNode:SetActive(false)
    uiElemsBinder.cardBg.gameObject:SetActive(false)
    self.cache_action_data = nil
    self.cache_signed_flag = nil
end

function M:OnYouYouPullYouBefore(signed_card,data)
    self.cache_signed_flag = signed_card
    self.cache_action_data = data
end

function M:OnClickOper(actionType)
    if actionType == EMjActionType.ActionCheck then
        if self.cache_action_data then
            self:OnYouYouOutCardInfo(true,self.cache_signed_flag,self.cache_action_data)
        end
    end
end

function M:OnCmdGameStart()
    local uiElemsBinder = self.uiElemsBinder
    for k, go in pairs(uiElemsBinder.passGos or {}) do
        go:SetActive(false)
    end
    uiElemsBinder.operNode:SetActive(false)
    uiElemsBinder.cardBg.gameObject:SetActive(false)
    uiElemsBinder.actionNode:SetActive(false)
    self.cache_action_data = nil
    self.cache_signed_flag = nil
end

function M:OnClickCardBg()    
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.cardBg.gameObject:SetActive(false)
    uiElemsBinder.operNode:SetActive(false)
    local is_in_guide = CommonHelper.IsInGuide()
    if is_in_guide then
        self.guideModel:GoToNextStep()    
    else
       --手动补牌
       self.normalGameModel:ReqGameOpt(EMjActionType.ActionHandDrawCard)
    end
end

function M:OnClickOutCard()
    local proceNormalRoom = GameModules.ProceMgr:GetCurrProce()
    local gameNormal = proceNormalRoom:GetGame()
    local look_player = gameNormal:GetLookPlayer()
    local card = look_player.lastDrawCard
    local toIndex = look_player:GetMoveIndexByOutCard(card)
    self.normalGameModel:ReqOutCard(card:GetFlag(), card:GetIndexOfSet(), toIndex, false)
    self.uiElemsBinder.actionNode:SetActive(false)
    self.cache_action_data = nil
    self.cache_signed_flag = nil
end

function M:OnClickKeepCard()
    self.normalGameModel:ReqGameOpt(EMjActionType.ActionPass)
    self.uiElemsBinder.actionNode:SetActive(false)
    self.cache_action_data = nil
    self.cache_signed_flag = nil
end

function M:OnClickPullYou()
    local action_info = self.action_pull_you
    Event.Brocast(InternalEvt.on_click_oper, EMjActionType.ActionPullYou, action_info)
    local is_in_guide = CommonHelper.IsInGuide()
    if is_in_guide then
        self.uiElemsBinder.actionNode:SetActive(false)
    end
end

function M:OnClickBuGang()
    local action_info = self.action_gang
    Event.Brocast(InternalEvt.on_click_oper, self.gang_action_type, action_info)
end

function M:OnClickZiMo()
    local action_info = self.action_zimo
    Event.Brocast(InternalEvt.on_click_oper, EMjActionType.ActionZiMo, action_info)
end

function M:OnClickLiZhi()
    local uiEleemsBinder = self.uiElemsBinder
    local proceNormalRoom = GameModules.ProceMgr:GetCurrProce()
    local gameNormal = proceNormalRoom:GetGame()
    local look_player = gameNormal:GetLookPlayer()
    if look_player ~= nil then
        look_player:RemoveCanLizhiEffect()
        look_player:PlayCallLizhiEffect()
    end
    self:HideOtherOper()
    uiEleemsBinder.liZhiRetBtn:SetActive(true)
    local action_info = self.action_lizhi
    Event.Brocast(InternalEvt.on_lizhi_select_out_card, action_info)
    self.is_select_lizhi = true
    self.uiElemsBinder.cardBg.gameObject:SetActive(false)
end

function M:OnClickTing()
    local uiEleemsBinder = self.uiElemsBinder
    local proceNormalRoom = GameModules.ProceMgr:GetCurrProce()
    local gameNormal = proceNormalRoom:GetGame()
    local look_player = gameNormal:GetLookPlayer()
    if look_player ~= nil then
        look_player:RemoveCanLizhiEffect()
        look_player:PlayCallLizhiEffect()
    end
    self:HideOtherOper()
    uiEleemsBinder.liZhiRetBtn:SetActive(true)
    local action_info = self.action_xuangao
    Event.Brocast(InternalEvt.on_youyou_xuangao_ting_select_out_card, action_info)
    self.is_select_lizhi = true
    self.uiElemsBinder.cardBg.gameObject:SetActive(false)
end

function M:OnClickLizhiRet()
    local uiEleemsBinder = self.uiElemsBinder
    uiEleemsBinder.liZhiRetBtn:SetActive(false)
    self.is_select_lizhi = false
    if self.is_can_in_card then
        self.uiElemsBinder.cardBg.gameObject:SetActive(true)
    end
    if self.cache_action_oper_data then
        self:OnYouYouHandDrawCardOpt(self.cache_action_oper_data.flag,self.cache_action_oper_data.data,self.cache_action_oper_data.actions)
    end
    local proceNormalRoom = GameModules.ProceMgr:GetCurrProce()
    local gameNormal = proceNormalRoom:GetGame()
    local look_player = gameNormal:GetLookPlayer()
    local draw_out = self.cache_action_oper_data.draw_out
    look_player:RefreshDisableCardsAccDraw(draw_out)
    Event.Brocast(InternalEvt.show_hu_cards_tips, false)
    Event.Brocast(InternalEvt.on_click_lizhi_ret)
end

function M:HideOtherOper()
    local uiEleemsBinder = self.uiElemsBinder
    uiEleemsBinder.outCardBtn:SetActive(false)
    uiEleemsBinder.keepCardBtn:SetActive(false)
    uiEleemsBinder.baYouBtn:SetActive(false)
    uiEleemsBinder.gangBtn:SetActive(false)
    uiEleemsBinder.ziMoBtn:SetActive(false)
    uiEleemsBinder.liZhiBtn:SetActive(false)
    uiEleemsBinder.tingBtn:SetActive(false)
    uiEleemsBinder.mask:SetActive(false)
end

function M:CalcFistCardWorldPos(firstCard)
    local proceNormalRoom = GameModules.ProceMgr:GetCurrProce()
    local gameNormal = proceNormalRoom:GetGame()
    local camera3D = gameNormal.lockCamera
    local uiCamera = GameModules.UIMgr:GetCamera()
    local screenPos = camera3D:WorldToScreenPoint(firstCard:GetWorldPos())
    screenPos.z = 3
    local worldPos = uiCamera:ScreenToWorldPoint(screenPos)
    return worldPos
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.disableTxt.text = i18NStr.CHILL_MAHJONG_NEW_TILE
    uiElemsBinder.forceTxt.text = i18NStr.CHILL_MAHJONG_NEW_TILE
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self:UpdateOperBtnsLanguage();
end

return M
