--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/3/12 14:47:37
    Comment     : 指令记录界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    self.dir_log_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitDirLogItem, self.OnUpdateDirItem, self)
    self.room_enter_data = nil
    self.game_start_data = nil
    self.hand_record_num = 0 
    self.max_record_num = 0
    self.req_record_num = nil
end

function M:OnShow(room_enter_data,game_start_data)
    self.room_enter_data = room_enter_data
    self.game_start_data = game_start_data
    self.hand_record_num = game_start_data.hand_record_num or 0
    self.max_record_num = self.hand_record_num
    -- local log_list = self.normalGameModel:GetDirectiveLogData(self.max_record_num)
    -- if log_list then
    --     self.dir_log_list_view:UpdateListData(log_list)
    -- else
    self.normalGameModel:ReqCommandGameEventLog(self.hand_record_num)
    -- end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.cmd_command_game_event_log, self.OnCmdCommandGameEventLog)
    Event.AddSelfListener(self, NetEvt.rsp_command_game_event_log, self.OnRspCommandGameEventLog)
    Event.AddSelfListener(self, InternalEvt.on_enter_room, self.OnEnterRoom)
    Event.AddSelfListener(self, InternalEvt.on_game_start, self.OnGameStart)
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

function M:OnClickClose()
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.animator then
        uiElemsBinder.animator:Play("DirectiveLog_Close")
        self:DelayClose(0.25)
    end
end

function M:OnInitDirLogItem(item_info)
    local elemsBinder = item_info.elemsBinder
    for _,txt in ipairs(elemsBinder.contents or {}) do
        UITools.AddSelfClickHandle(self, txt.gameObject, self.OnClickDirLogItem, item_info,_)
    end
    UITools.RemoveSelfClickHandle(self,elemsBinder.leftBtn)
    UITools.RemoveSelfClickHandle(self,elemsBinder.rightBtn)
    UITools.AddSelfClickHandle(self, elemsBinder.leftBtn, self.OnClickLeft)
    UITools.AddSelfClickHandle(self, elemsBinder.rightBtn, self.OnClickRight)
end

function M:OnUpdateDirItem(item_info, data, data_idx)
    
    local elemsBinder = item_info.elemsBinder
    if data_idx == 1 then
        elemsBinder.header:SetActive(true)
        local roundIdx = GameHelper.GetRoundIdx(data.quan_feng, data.chang_ci)
        local name_1 = i18NStr["REPLAY_VIEW_GAME_IDX_"..roundIdx]
        local name_2 = string.format("%s %s", data.ben_chang_num, i18NStr.GAME_COMMON_BENCHANG)
        elemsBinder.gameName.text = string.format("%s %s",name_1,name_2)
    else
        elemsBinder.header:SetActive(false)
    end
    if self.hand_record_num >= self.max_record_num then
        elemsBinder.rightBtn:SetActive(false)
    else
        elemsBinder.rightBtn:SetActive(true)
    end
    if self.hand_record_num <= 1 then
        elemsBinder.leftBtn:SetActive(false)
    else
        elemsBinder.leftBtn:SetActive(true)
    end
    --对局开始
    if data.event_type == EnumDefine.DirectiveLogType.Start then        
        local game_start_data = data.game_start_info[1]
        local pre_card = game_start_data.pre_cards[1]
        elemsBinder.tagName.text = i18NStr.command_card_record_common_2
        local content_list = {}
        if pre_card then
            local cfg = Configuration.directive_card_config[pre_card.card]
            local card_name = i18NStr["command_card_name_"..pre_card.card]
            local item = string.format(i18NStr[cfg.use_log],card_name)
            table.insert(content_list,{content = item,card_id = pre_card.card })
        end

        --发牌
        if game_start_data.hand_cards_num > 0 then
            local item = string.format(i18NStr.command_card_record_common_5,game_start_data.hand_cards_num)
            table.insert(content_list,{content = item})
        else
            --补牌
            local add_num = 0
            for user_id,card_num in pairs(game_start_data.hand_cards_supply_info or {}) do
                if card_num > 0 then
                    local player_name = self:GetPlayerName( tonumber(user_id))
                    local item = string.format(i18NStr.command_card_record_common_6,player_name,card_num)
                    table.insert(content_list,{content = item})
                    add_num = add_num + 1
                end
            end
            --没有发生补牌
            if add_num <= 0 then
                local item = i18NStr.command_card_record_common_8
                table.insert(content_list,{content = item})
            end
        end

        for idx,txt in ipairs(elemsBinder.contents or {}) do
            local ct = content_list[idx]
            if ct then
                txt.gameObject:SetActive(true)
                txt.text = ct.content
            else
                txt.gameObject:SetActive(false)
            end
        end  

        data.content_list = content_list
    end

    --出指令牌
    if data.event_type == EnumDefine.DirectiveLogType.OutCard then
        local use_card_info = data.use_card_info[1]
        local player_name = self:GetPlayerName(use_card_info.user_id)
        local round_name = string.format(i18NStr.command_card_record_common_4,use_card_info.round_num)
        elemsBinder.tagName.text = player_name
        elemsBinder.roundName.text = round_name
        local card_info = use_card_info.card_info
        local content_list = {}
        if not FunctionUtil.IsLuaNil(card_info) then
            local cfg =  Configuration.directive_card_config[card_info.card]
            local card_name = i18NStr["command_card_name_"..card_info.card]
            if use_card_info.to_user_id ~= 0 then
                local atk_name = self:GetPlayerName(use_card_info.to_user_id)
               local to_card_info = use_card_info.to_card_info
               if not FunctionUtil.IsLuaNil(to_card_info) then
                   local atk_card_name = i18NStr["command_card_name_"..to_card_info.card]
                   local color_atk_card_name = atk_card_name
                   local atk_cfg = Configuration.directive_card_config[to_card_info.card]
                   if atk_cfg then
                      color_atk_card_name = string.format("<color=%s>%s</color>",atk_cfg.color_fm,atk_card_name)
                   end
                   local item = ""
                   if LocalizationUtil.GetLanguage() == LanguageType.English then
                       item = string.format(i18NStr[cfg.use_log],player_name,atk_name,color_atk_card_name,"")
                   else
                       item = string.format(i18NStr[cfg.use_log],player_name,atk_name,atk_name,color_atk_card_name,"")
                   end
                   table.insert(content_list,{content = item,card_id = card_info.card,atk_card_id = to_card_info.card} )
               elseif card_info.card == 4001 then
                 --第六感
                 local item = ""
                 if LocalizationUtil.GetLanguage() == LanguageType.English then
                    item = string.format(i18NStr[cfg.use_log],player_name,card_name,atk_name,"")
                 else
                    item = string.format(i18NStr[cfg.use_log],player_name,atk_name,card_name,"")
                 end         
                 table.insert(content_list,{content = item,card_id = card_info.card} )
               else
                   local unknow_card_name = string.format("<color=#32f3ff>%s</color>", i18NStr.command_card_name_unknown)
                   local item = string.format(i18NStr[cfg.use_log],player_name,atk_name,atk_name,unknow_card_name,"")
                   table.insert(content_list,{content = item,card_id = card_info.card,atk_trap = true} )
               end
            else
                local item = string.format(i18NStr[cfg.use_log],player_name,card_name)
                table.insert(content_list,{content = item,card_id = card_info.card})
            end
        else
            --不明指令
            local item = string.format(i18NStr.command_card_record_disruptive_1,player_name,i18NStr.command_card_name_unknown)
            table.insert(content_list,{content = item,trap = true})
        end

        for idx,txt in ipairs(elemsBinder.contents or {}) do
            local ct = content_list[idx]
            if ct then
                txt.gameObject:SetActive(true)
                txt.text = ct.content
            else
                txt.gameObject:SetActive(false)
            end
        end
        data.content_list = content_list
    end

    --牌局结束
    if data.event_type == EnumDefine.DirectiveLogType.GEnd then
        local game_end_data = data.game_end_info[1]
        elemsBinder.tagName.text = i18NStr.command_card_record_common_3
        local content_list = {}
        --生效的牌
        for _,data in pairs(game_end_data.take_effect_cards or {}) do 
            local cfg = Configuration.directive_card_config[data.card]
            local card_name = i18NStr["command_card_name_"..data.card]
            if data.user_id == 0 then
                local item = string.format(i18NStr[cfg.trigger_log],card_name)
                table.insert(content_list,{content = item,card_id = data.card})         
            else
                local player_name = self:GetPlayerName(data.user_id)
                local item = string.format(i18NStr[cfg.trigger_log],player_name,card_name)
                table.insert(content_list,{content = item,card_id = data.card})
            end
        end
        for idx,txt in ipairs(elemsBinder.contents or {}) do
            local ct = content_list[idx]
            if ct then
                txt.gameObject:SetActive(true)
                txt.text = ct.content
            else
                txt.gameObject:SetActive(false)
            end
        end
        data.content_list = content_list
    end
end

function M:GetPlayerName(user_id)
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if game then
        local data = game:GetPlayerData(user_id)
        if data then
            local content = data.user.nickname or ""
            content = string.gsub(content, " ", " ")
            return content
        end
    end
    return ""
end

function M:GetGameName()
    local start_data = self.game_start_data
    local roundIdx = GameHelper.GetRoundIdx(start_data.quan_feng, start_data.chang_ci)
    local name_1 = i18NStr["REPLAY_VIEW_GAME_IDX_"..roundIdx]
    local name_2 = string.format("%s %s", start_data.ben_chang_num, i18NStr.GAME_COMMON_BENCHANG)
    local res = string.format("%s %s",name_1,name_2)
    return res
end

function M:OnClickDirLogItem(go,item_info,idx)
    local aim_data = item_info.data
    if aim_data == nil then
        return
    end
    local atk_data = nil
    local look_data = nil

    local data = aim_data.content_list[idx]
    if data == nil then
        return
    end
    if data.card_id then
        look_data = {card = data.card_id}
        if data.atk_card_id then
            atk_data = {card = data.atk_card_id }
        elseif data.atk_trap then
            atk_data = {trap = true}
        end
       
    elseif data.trap then
        look_data = {trap = true}
    end
    UIHelper.ShowView(UIViewDef.DirectiveCardInfo,look_data,atk_data)
end

function M:OnClickLeft()
    if self.hand_record_num <= 1 then
        return
    end
    self.hand_record_num = self.hand_record_num - 1
    local list_data = self.normalGameModel:GetDirectiveLogData(self.hand_record_num)
    if list_data then
        self.dir_log_list_view:UpdateListData(list_data)
    else
        self.normalGameModel:ReqCommandGameEventLog(self.hand_record_num)
    end
end

function M:OnClickRight()
    if self.hand_record_num >= self.max_record_num then
        return
    end
    self.hand_record_num = self.hand_record_num + 1
    local list_data = self.normalGameModel:GetDirectiveLogData(self.hand_record_num)
    if list_data then
        self.dir_log_list_view:UpdateListData(list_data)
    else
        self.normalGameModel:ReqCommandGameEventLog(self.hand_record_num)
    end
end

function M:OnCmdCommandGameEventLog(log_data)
    if log_data == nil then
        return
    end
    if self.req_record_num then
        return
    end
    if log_data.hand_record_num == self.hand_record_num then
        self.dir_log_list_view:AppendListData({log_data})
        self.dir_log_list_view:ScrollToPercent(1)
    end
end

function M:OnRspCommandGameEventLog(hand_record_num,datas)
    if self.hand_record_num == hand_record_num then
        local log_datas = self.normalGameModel:GetDirectiveLogData(hand_record_num)
        if log_datas then
            self.dir_log_list_view:UpdateListData(log_datas)
        end
    end
    self.req_record_num = nil
end

--断线重连再进来
function M:OnEnterRoom()
    if self.hand_record_num == self.max_record_num then
        self.normalGameModel:ReqCommandGameEventLog(self.max_record_num)
    end
end

function M:OnGameStart(game_start_data)
    if game_start_data then
        self.game_start_data = game_start_data
        self.hand_record_num = game_start_data.hand_record_num or 0
        self.max_record_num = self.hand_record_num
        self.dir_log_list_view:UpdateListData({})
        self.req_record_num = self.hand_record_num
        self.normalGameModel:ReqCommandGameEventLog(self.hand_record_num)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.command_card_record_common_1
    if self.IsShow then
        self.dir_log_list_view:ReloadDatas()
    end
end

return M
