--[[
    操作提示组件
]]

local M = class()
local csharp = csharp
local GameModules = GameModules
local CommonHelper = CommonHelper
local GameHelper = GameHelper
local TimerTable = require "Common.TimerTable"

local is_local_test = false

function M:Init(gameNormal)
    self.componentOwner = gameNormal
    self.gameTable = gameNormal:GetGameTable()
    --自动模切timer
    self.timerTable = TimerTable.new()
end

function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.on_out_card, self.OnOutCard)
    Event.AddSelfListener(self, InternalEvt.on_deal_end, self.OnDealEnd)

    Event.AddSelfListener(self, InternalEvt.on_click_oper, self.OnClickOper)
    Event.AddSelfListener(self, InternalEvt.on_click_ex,self.OnClickEx)

    Event.AddSelfListener(self, InternalEvt.recv_current_action_tips, self.OnRecvCurrentActionTips)
    Event.AddSelfListener(self, InternalEvt.recv_other_action_tips, self.OnRecvOtherActionTips)

    Event.AddSelfListener(self, InternalEvt.update_operate_set, self.OnUpdateOperateSet)
    Event.AddSelfListener(self,InternalEvt.on_run_qie,self.OnRunQie)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Release()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:Reset()
    self.chihu_info = nil
    if self.timerTable ~= nil then
        self.timerTable:Clear()
    end
end

function M:OnGameStart()
    self.chihu_info = nil
    if self.timerTable ~= nil then
        self.timerTable:StopAll()
    end
end

local function GetHandsByPrivateList(privateList)
    local hands = {}
    for _, card in ipairs(privateList) do
        hands[_] = card:GetRealFlag()
    end
    return hands
end

local function GroupSortFun(a, b)
    a = a & 0xFF
    b = b & 0xFF
    if a < b then
        return true
    elseif a > b then
        return false
    else
        return false
    end
end

function M:GetCardIdx(hands, cards)
    local idxs = {}
    local len = #cards
    local find_cards = {}
    for _, card in ipairs(cards) do
        find_cards[_] = card
    end
    --需要传给服务器的(可能有宝牌)
    local group_cards = {}
    for _, hcard in ipairs(hands) do
        local flag = hcard:GetRealFlag()
        for __, card in ipairs(find_cards) do
            if card == flag then
                table.insert(idxs, _)
                table.remove(find_cards, __)
                table.insert(group_cards, hcard:GetFlag())
                break
            end
        end
        if #find_cards <= 0 then
            break
        end
    end

    if #find_cards > 0 then
        logError("GetCardIdx error findIdx:%s,%s", #find_cards, len)
        local logStr = ""
        for _, card in ipairs(hands) do
            logStr = logStr .. "," .. card:GetRealFlag()
        end
        logError(logStr)
        logStr = ""
        for _, card in ipairs(cards) do
            logStr = logStr .. "," .. card
        end
        logError(logStr)
    end

    --GameHelper.SortHands(group_cards)
    table.sort(group_cards, GroupSortFun)

    return idxs, group_cards
end

--[[
    补杠
]]
function M:GetBuGangIdx(player, realFlag)
    local idx = 1
    local group_cards = {}
    -- local start_idx = 0
    -- for _, card in ipairs(player.publicList) do
    --     if card:GetRealFlag() == realFlag then
    --         start_idx = start_idx + 1
    --         if card:GetIsHorizontal() then
    --             idx = start_idx
    --             table.insert(group_cards, card:GetFlag())
    --         else
    --             table.insert(group_cards, card:GetFlag())
    --         end
            
    --     end
    -- end

    for _, groud_info in ipairs(player.groupList) do
        if groud_info.action == EMjActionType.ActionPeng and groud_info.cards[1]:GetRealFlag() == realFlag then
            for __, card in ipairs(groud_info.cards) do
                if card ~= groud_info.out_card then
                    --附露显示顺序与手牌是反过来的
                    table.insert(group_cards, 1, card:GetFlag())
                else
                    idx = __
                end
            end
            --操作提示里面的顺序与附露显示的是反过来的
            if idx == 1 then
                table.insert(group_cards, groud_info.out_card:GetFlag())
                idx = 3
            elseif idx == 2 then
                table.insert(group_cards, 2, groud_info.out_card:GetFlag())
                idx = 2
            else
                table.insert(group_cards, 1, groud_info.out_card:GetFlag())
                idx = 1
            end
        end
    end

    return idx, group_cards
end

function M:GetPengIdx(privateList, real_out_flag)
    local idxs = {}
    local chi_bao_idx = 0
    for _, hcard in ipairs(privateList) do
        local real_flag = hcard:GetRealFlag()
        local flag = hcard:GetFlag()
        if real_flag == real_out_flag then
            table.insert(idxs, _)
            if GameHelper.IsChiBaoPai(flag) then
                chi_bao_idx = #idxs
            end
        end
    end

    local idx_len = #idxs
    if idx_len < 2 then
        local logStr = ""
        for _, card in ipairs(privateList) do
            logStr = logStr .. "," .. card:GetFlag()
        end
        logError("GetPengIdx idx_len %s, %s, real_out_flag:%s", idx_len, logStr, real_out_flag)
        return
    elseif idx_len == 2 then
        local group_cards = {privateList[idxs[1]]:GetFlag(), privateList[idxs[2]]:GetFlag()}
        return idxs, group_cards
    else 
        if chi_bao_idx == 0 then
            --不包含赤宝牌
            table.remove(idxs, 3)
            local group_cards = {privateList[idxs[1]]:GetFlag(), privateList[idxs[2]]:GetFlag()}
            return idxs, group_cards
        else
            local idxs1 = {idxs[1], idxs[2]}
            local idxs2 = {idxs[2], idxs[3]}
            local group_cards1 = {privateList[idxs[1]]:GetFlag(), privateList[idxs[2]]:GetFlag()}
            local group_cards2 = {privateList[idxs[2]]:GetFlag(), privateList[idxs[3]]:GetFlag()}
            return idxs1, group_cards1, idxs2, group_cards2
        end
    end
end

function M:GetChiIdx(privateList, real_flag_1, real_flag_2)
    local idxs1 = {}
    local idxs2 = {}
    local chi_bao_idx = 0
    local chi_bao_pos = 0
    for _, hcard in ipairs(privateList) do
        local real_flag = hcard:GetRealFlag()
        local flag = hcard:GetFlag()
        if real_flag == real_flag_1 then
            table.insert(idxs1, _)
            if GameHelper.IsChiBaoPai(flag) then
                chi_bao_idx = _
                chi_bao_pos = 1
            end
        elseif real_flag == real_flag_2 then
            table.insert(idxs2, _)
            if GameHelper.IsChiBaoPai(flag) then
                chi_bao_idx = _
                chi_bao_pos = 2
            end
        end
    end

    local idx_len1 = #idxs1
    local idx_len2 = #idxs2
    local total_len = idx_len1 + idx_len2
    if idx_len1 < 1 or idx_len2 < 1 then
        local logStr = ""
        for _, card in ipairs(privateList) do
            logStr = logStr .. "," .. card:GetFlag()
        end
        logError("GetChiIdx, %s, real_flag_1:%s, real_flag_2:%s", logStr, real_flag_1, real_flag_2)
        return
    elseif total_len == 2 then
        local idxs = {idxs1[1], idxs2[1]}
        local group_cards = {privateList[idxs[1]]:GetFlag(), privateList[idxs[2]]:GetFlag()}
        return idxs, group_cards
    else
        if chi_bao_idx == 0 then
            local idxs = {idxs1[1], idxs2[1]}
            local group_cards = {privateList[idxs[1]]:GetFlag(), privateList[idxs[2]]:GetFlag()}
            return idxs, group_cards
        else
            if chi_bao_pos == 1 then
                if idx_len1 == 1 then
                    local idxs = {idxs1[1], idxs2[1]}
                    local group_cards = {privateList[idxs[1]]:GetFlag(), privateList[idxs[2]]:GetFlag()}
                    return idxs, group_cards
                end
                local idxs = {chi_bao_idx, idxs2[1]}
                local new_idxs
                
                for _, idx in ipairs(idxs1) do
                    if idx ~= chi_bao_idx and privateList[idx]:GetFlag() ~= privateList[chi_bao_idx]:GetFlag()  then
                        new_idxs = {idx, idxs2[1]}
                        break
                    end
                end

                if new_idxs == nil then
                    for _, idx in ipairs(idxs1)  do
                        if idx ~= chi_bao_idx then
                            new_idxs = {idx, idxs2[1]}
                            break
                        end
                    end
                end

                --这里判断两种选择的结果是不是一样的
                local group_cards1 = {privateList[idxs[1]]:GetFlag(), privateList[idxs[2]]:GetFlag()}
                local group_cards2 = {privateList[new_idxs[1]]:GetFlag(), privateList[new_idxs[2]]:GetFlag()}
                if group_cards1[1] == group_cards2[1] and group_cards1[2] == group_cards2[2] then
                    return idxs, group_cards1
                else
                    return idxs, group_cards1, new_idxs, group_cards2
                end
            else
                if idx_len2 == 1 then
                    local idxs = {idxs1[1], idxs2[1]}
                    local group_cards = {privateList[idxs[1]]:GetFlag(), privateList[idxs[2]]:GetFlag()}
                    return idxs, group_cards
                end
                local idxs = {idxs1[1], chi_bao_idx}
                local new_idxs
                for _, idx in ipairs(idxs2)  do
                    if idx ~= chi_bao_idx and privateList[idx]:GetFlag() ~= privateList[chi_bao_idx]:GetFlag()  then
                        new_idxs = {idxs1[1], idx}
                        break
                    end
                end

                if new_idxs == nil then
                    for _, idx in ipairs(idxs2)  do
                        if idx ~= chi_bao_idx  then
                            new_idxs = {idxs1[1], idx}
                            break
                        end
                    end
                end

                local group_cards1 = {privateList[idxs[1]]:GetFlag(), privateList[idxs[2]]:GetFlag()}
                local group_cards2 = {privateList[new_idxs[1]]:GetFlag(), privateList[new_idxs[2]]:GetFlag()}
                 --这里判断两种选择的结果是不是一样的
                if group_cards1[1] == group_cards2[1] and group_cards1[2] == group_cards2[2] then
                    return idxs, group_cards1
                else
                    return idxs, group_cards1, new_idxs, group_cards2
                end
            end
        end
    end

end

--region---------------------event------------------

function M:OnClickOper(actionType, actionInfo, is_auto_gang,is_qi_qiang)

    self.componentOwner:SetIsSelectAction(false)
    if actionType == EMjActionType.ActionCheck then
 
        local curPlayer = self.gameTable:GetCurOperPlayer()
        local lookPlayer = self.gameTable:GetLookPlayer()
        if curPlayer ~= lookPlayer then
            GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqGameOpt(EMjActionType.ActionCheck)
            Event.Brocast(InternalEvt.show_oper_cd_time, false)
        else
            --如果是立直状态or台麻宣告听状态 继续帮他自动模切
            if lookPlayer:GetHasHu() then
                --血流玩法
                local card = lookPlayer.lastDrawCard
                local toIndex = lookPlayer:GetMoveIndexByOutCard(card)
                GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqOutCard(card:GetFlag(), card:GetIndexOfSet(), toIndex, false)
                self.gameTable:OnLocalPlayerReqOutCard()
            elseif lookPlayer:GetIsLiZhi() or lookPlayer:GetIsXuanGaoTing() then
                local card = lookPlayer.lastDrawCard
                local toIndex = lookPlayer:GetMoveIndexByOutCard(card)
                log("OnClickOper in card toIndex:%s", toIndex)
                GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqOutCard(card:GetFlag(), card:GetIndexOfSet(), toIndex, false)
                self.gameTable:OnLocalPlayerReqOutCard()
            else
                local room_data = self.componentOwner:GetEnterRoomData()
                if room_data.options.game_mode == EnumDefine.GameModeType.TaiWan and is_qi_qiang then
                    --跳过
                    GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqGameOpt(EMjActionType.ActionCheck)
                end
            end
        end
    elseif actionType == EMjActionType.ActionPass then
        local room_data = self.componentOwner:GetEnterRoomData()
        if room_data.options.game_play == EnumDefine.GamePlayType.YouYou then
            --過牌
            GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqGameOpt(EMjActionType.ActionPass)
        end
    else
        if (actionType == EMjActionType.ActionAnGang or actionType == EMjActionType.ActionPullNorth) and is_auto_gang then
            --延迟下 让出牌动画播放完成
            self.timerTable:Append(function()
                GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqGameOpt(actionInfo.action, actionInfo.card, actionInfo.idxs, actionInfo.group_cards)
            end, 0.3, 1)
        else
            --这里发送的，拔北信息
            GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqGameOpt(actionInfo.action, actionInfo.card, actionInfo.idxs, actionInfo.group_cards)
        end
    end
end

function M:OnClickEx(idx)
    local IsDeclareNotTing = true
    if idx == 2 then
        IsDeclareNotTing = false
    end
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqDeclareTingOperate(IsDeclareNotTing)
end

--[[
    1.自己摸牌的是时候 in_card不为0.
    2.庄家开局发牌完后，in_card为0， 提示庄家可以操作信息.
    3.自己吃、碰、杠后，需要出牌，提示出牌相关信息.
]]
-- 处理本人摸牌后的操作提示。
function M:OnRecvCurrentActionTips(data)
  
    local player = self.componentOwner:GetLookPlayer()
    local room_data = self.componentOwner:GetEnterRoomData()
    local game_mode = room_data.options.game_mode
    local is_in_card = true
    local is_hua_flag = GameHelper.IsHuaCard(data.in_card or 0)
    if data.in_card == 0 or data.in_card == nil then
        is_in_card = false
    end

    local actions = {}
    local directive_list = {}
    local pull_you_action_data = nil
    if game_mode == EnumDefine.GameModeType.QingYiSeTrial then --二人麻将玩法
        --必定有自摸
        table.insert(actions, {action = EMjActionType.ActionZiMo, card = data.in_card})
        --暗杠
        if data.gang_cards ~= nil and data.gang_cards ~= "" and #data.gang_cards > 0 then
            for _, flag in ipairs(data.gang_cards) do
                flag = flag & 0xFF
                local idxs, group_cards = self:GetCardIdx(player.privateList, {flag, flag, flag, flag})
                --服务器只需要三张
                local firstCard = group_cards[1]
                table.remove(group_cards, 1)
                table.insert(actions, {action = EMjActionType.ActionAnGang, card = firstCard, idxs = idxs, group_cards = group_cards})
            end
        end
        
        --补杠
        if data.bu_gang_cards ~= nil and data.bu_gang_cards ~= "" and #data.bu_gang_cards > 0 then
            for _, flag in ipairs(data.bu_gang_cards) do
                local realFlag = flag & 0xFF
                local buGangIdx, group_cards = self:GetBuGangIdx(player, realFlag)
                local idx = 1
                for _, hcard in ipairs(player.privateList) do
                    if hcard:GetRealFlag() == realFlag then
                        idx = _
                        break
                    end
                end
                table.insert(actions, {action = EMjActionType.ActionBuGang, card = flag, idxs = {idx}, group_cards = group_cards, gangCardIdx = buGangIdx})
            end
        end

        --如果当前没有立直就有立直
        local lookPlayer = self.componentOwner:GetLookPlayer()
        if not lookPlayer:GetIsLiZhi() then
             table.insert(actions, {action = EMjActionType.ActionLiZhi, card = data.in_card, in_ting_info = data.in_ting_info} )
        end

    elseif game_mode == EnumDefine.GameModeType.YouYou then

        local lookPlayer = self.componentOwner:GetLookPlayer()
        if data.is_zi_mo then
            table.insert(actions, {action = EMjActionType.ActionZiMo, card = data.in_card})
        end

        if data.gang_cards ~= nil and data.gang_cards ~= "" and #data.gang_cards > 0 then
            for _, flag in ipairs(data.gang_cards) do
                flag = flag & 0xFF
                local idxs, group_cards = self:GetCardIdx(player.privateList, {flag, flag, flag, flag})
                --服务器只需要三张
                local firstCard = group_cards[1]
                table.remove(group_cards, 1)
                table.insert(actions, {action = EMjActionType.ActionAnGang, card = firstCard, idxs = idxs, group_cards = group_cards})
            end
        end

        if data.bu_gang_cards ~= nil and data.bu_gang_cards ~= "" and #data.bu_gang_cards > 0 then
            for _, flag in ipairs(data.bu_gang_cards) do
                local realFlag = flag & 0xFF
                local buGangIdx, group_cards = self:GetBuGangIdx(player, realFlag)
                local idx = 1
                for _, hcard in ipairs(player.privateList) do
                    if hcard:GetRealFlag() == realFlag then
                        idx = _
                        break
                    end
                end
                table.insert(actions, {action = EMjActionType.ActionBuGang, card = flag, idxs = {idx}, group_cards = group_cards, gangCardIdx = buGangIdx})
            end
        end

        if data.in_ting_info ~= nil and data.in_ting_info ~= "" and #data.in_ting_info > 0 then
            self.in_ting_info = data.in_ting_info
            if data.is_can_lizhi then
                table.insert(actions, {action = EMjActionType.ActionLiZhi,out_card_list = data.out_card_list,card = data.in_card, in_ting_info = data.in_ting_info})
            end

            if data.is_kai_li_zhi  then
                table.insert(actions, {action = EMjActionType.ActionKaiLiZhi, card = data.in_card, in_ting_info = data.in_ting_info})
            end
        end
    
        if data.is_nine_cards then
            table.insert(actions, {action = EMjActionType.ActionEndGame})
        end

        if data.is_pull_you then
            --拔悠
            local idx = 1
            local you_card = GameHelper.GetYou()
            local realFlag = you_card & 0xFF
            for _,hcard in ipairs(player.privateList) do
                if hcard:GetRealFlag() == realFlag then
                    idx = _
                    break
                end
            end
            pull_you_action_data = {action = EMjActionType.ActionPullYou, card = you_card ,idxs = {idx}}
            --是否设置自动拔U
            --就算立直或者宣告听，只要没有设置自动拔U也要显示操作按钮
            local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)    
            local is_auto_pullyou = normalGameModel:GetAutoPullYou()
            if not is_auto_pullyou then
                table.insert(actions, {action = EMjActionType.ActionPullYou, card = you_card ,idxs = {idx}}) 
            end     
        end

        if data.is_can_check and (not data.is_self_in_card) then
            --是否可以过牌
            table.insert(actions,{action = EMjActionType.ActionPass})
        end

        if data.is_uno_can_xuan_gao_ting then
            --悠悠麻将，宣告听
            table.insert(actions, {action = EMjActionType.ActionYouYouXuanGaoTing,out_card_list = data.out_card_list, card = data.in_card, in_ting_info = data.in_ting_info})
        end

        --UU麻将出牌有一套自己的逻辑
        if data.is_self_in_card then
            local dis = true
            if GameHelper.IsYouCard(data.in_card) then
                dis = false
            else
                for k,flag in pairs(data.out_card_list or {}) do
                    if flag == data.in_card then
                        dis = false
                        break
                    end
                end
            end

            local copy_action = TableUtil.CloneTable(actions)
            lookPlayer:RefreshDisableCardsAccDraw(dis)
            Event.Brocast(InternalEvt.on_youyou_hand_draw_card_opt,true,data,copy_action)
            actions = {}
        else
            if data.out_card_list then
                local out_card_list = TableUtil.CloneTable(data.out_card_list) or {}
                if data.is_pull_you then
                    table.insert(out_card_list,GameHelper.GetYou())
                end
                --刷新那些牌可以出
                local is_xuangao_ting = lookPlayer:GetIsXuanGaoTing()
                local is_real_lizhi = lookPlayer:GetIsRealLiZhi()
                if (not is_real_lizhi) and (not is_xuangao_ting) then
                    lookPlayer:RefreshDisableCards(out_card_list)
                end
            end
        end

        local is_xuangao_ting = lookPlayer:GetIsXuanGaoTing()
        local is_real_lizhi = lookPlayer:GetIsRealLiZhi()
       
        if (not (#data.out_card_list == 0 and data.is_pull_you == true)) and (not is_real_lizhi) and (not is_xuangao_ting) then
            --如果只能拔U，不能显示无牌可出
            local sign_flag = self.gameTable:GetYouYouSignFlag()
            Event.Brocast(InternalEvt.on_youyou_out_card_info,true,sign_flag,data)
        end

        --只能拔U了，但是能不能出牌得拔完才知道
        if #data.out_card_list == 0 and data.is_pull_you == true then
            local sign_flag = self.gameTable:GetYouYouSignFlag()
            Event.Brocast(InternalEvt.on_youyou_pullyou_before,sign_flag,data)
        end

    else
        --抢花胡
        if data.is_can_qiang_hua_hu then
            table.insert(actions, {action = EMjActionType.ActionQiangHuaHu, card = data.in_card})
        end

        if data.is_zi_mo then
            --is_tian_he --是否天和
            table.insert(actions, {action = EMjActionType.ActionZiMo, card = data.in_card,is_tian_he = data.is_tian_he})
        end
        
        if data.gang_cards ~= nil and data.gang_cards ~= "" and #data.gang_cards > 0 then
            for _, flag in ipairs(data.gang_cards) do
                flag = flag & 0xFF
                local idxs, group_cards = self:GetCardIdx(player.privateList, {flag, flag, flag, flag})
                --服务器只需要三张
                local firstCard = group_cards[1]
                table.remove(group_cards, 1)
                table.insert(actions, {action = EMjActionType.ActionAnGang, card = firstCard, idxs = idxs, group_cards = group_cards})
            end
        end
        
        if data.bu_gang_cards ~= nil and data.bu_gang_cards ~= "" and #data.bu_gang_cards > 0 then
            for _, flag in ipairs(data.bu_gang_cards) do
                local realFlag = flag & 0xFF
                local buGangIdx, group_cards = self:GetBuGangIdx(player, realFlag)
                local idx = 1
                for _, hcard in ipairs(player.privateList) do
                    if hcard:GetRealFlag() == realFlag then
                        idx = _
                        break
                    end
                end
                table.insert(actions, {action = EMjActionType.ActionBuGang, card = flag, idxs = {idx}, group_cards = group_cards, gangCardIdx = buGangIdx})
            end
        end


        if data.in_ting_info ~= nil and data.in_ting_info ~= "" and #data.in_ting_info > 0 then
            self.in_ting_info = data.in_ting_info
            if data.is_can_lizhi then
                table.insert(actions, {action = EMjActionType.ActionLiZhi, card = data.in_card, in_ting_info = data.in_ting_info})
            end

            --台麻
            if data.is_can_xuan_gao_ting then
                table.insert(actions, {action = EMjActionType.ActionXuanGaoTing, card = data.in_card, in_ting_info = data.in_ting_info})
            end

            -- AK二人麻将
            if data.is_ak_can_xuan_gao_ting then
                table.insert(actions, {action = EMjActionType.ActionAKXuanGaoTing, card = data.in_card, in_ting_info = data.in_ting_info})
            end

            if data.is_kai_li_zhi  then
                table.insert(actions, {action = EMjActionType.ActionKaiLiZhi, card = data.in_card, in_ting_info = data.in_ting_info})
            end
            log("OnRecvCurrentActionTips in_ting_info:%s", TableUtil.ToString(self.in_ting_info))
        end
    
        if data.is_nine_cards then
            table.insert(actions, {action = EMjActionType.ActionEndGame})
        end

        if data.is_pull_north then
            --拔北
            local idx = 1
            local north_card = GameHelper.GetNorth()
            local realFlag = north_card & 0xFF
            for _, hcard in ipairs(player.privateList) do
                if hcard:GetRealFlag() == realFlag then
                    idx = _
                    break
                end
            end
        
            table.insert(actions, {action = EMjActionType.ActionPullNorth, card = north_card ,idxs = {idx}})
        end

        --处理能出牌的信息
        local command_game_info = GameHelper.GetCommandGameInfo(data)
        if command_game_info and command_game_info.can_use_cards then
            for k,v in ipairs(command_game_info.can_use_cards or {}) do
                table.insert(directive_list,v)
            end
        end
    end

    if game_mode == EnumDefine.GameModeType.Seventeen then
        if data.is_can_lizhi then
            table.insert(actions, {action = EMjActionType.ActionLiZhi, card = 0, in_ting_info = {}})
        end
    end

    if game_mode == EnumDefine.GameModeType.Bleed or game_mode == EnumDefine.GameModeType.Purgatory then
        -- 怒涛和逃杀的后续自摸由服务端处理，发给界面前清掉操作按钮和倒计时。
        local clean_actions = false
        local lookPlayer = self.componentOwner:GetLookPlayer()
        if lookPlayer and lookPlayer:GetHasHu() then 
            for k,v in pairs(actions or {}) do
                if v.action == EMjActionType.ActionZiMo then
                    clean_actions = true
                    break
                end
            end
            if clean_actions then
                actions = {}
                Event.Brocast(InternalEvt.show_oper_cd_time, false)
            end
        end
    end
    

    Event.Brocast(InternalEvt.update_action_list, actions, true, true,directive_list)

    if game_mode == EnumDefine.GameModeType.AK2P and not FunctionUtil.IsLuaNil(data.guess_card_map) and next(data.guess_card_map) ~= nil then
        Event.Brocast(InternalEvt.on_start_guess_mahjong, true, data)
        local look_chair_id = self.gameTable:GetLookChairID()
        self.gameTable:UpdateCurOper(look_chair_id)
    end

    local is_mo_qie = false

    if game_mode == EnumDefine.GameModeType.YouYou then
        local lookPlayer = self.componentOwner:GetLookPlayer()
        local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
        local operateSet = normalGameModel:GetOperateSet() 
        local curPlayer = self.gameTable:GetCurOperPlayer()
        if curPlayer == lookPlayer then
            local is_auto_moqie = operateSet[EMjOperateType.Qie] and not data.is_zi_mo
            local is_table_hosting = self.componentOwner:IsTableHosting()
            local is_lizhi_auto_out_card = lookPlayer:GetIsLiZhi() and #actions <= 0
            local is_xuan_gao_ting = lookPlayer:GetIsXuanGaoTing() and #actions <= 0

            if is_auto_moqie or is_lizhi_auto_out_card or is_table_hosting or is_xuan_gao_ting then
                local is_show_action_list = false
                if  #actions > 0  then
                    --立直情况下，且有额外操作而言
                    if is_lizhi_auto_out_card or is_xuan_gao_ting then
                        -- 未勾选【自动杠牌】、【自动拔悠】情况下，都要出现操作按钮让玩家自己选择
                        local is_auto_pullyou = normalGameModel:GetAutoPullYou()
                        local is_auto_gang = normalGameModel:GetAutoGang()
                        if (not is_auto_pullyou) and (not is_auto_gang) then
                            is_show_action_list = true
                        else
                            local has_push_action = false
                            local has_gang_action = false
                            for k,v in pairs(actions or {}) do
                                if v.action == EMjActionType.ActionPullYou then
                                    has_push_action = true
                                end

                                if v.action == EMjActionType.ActionAnGang or v.action == EMjActionType.ActionBuGang then
                                    has_gang_action = true
                                end
                            end
                            if (not is_auto_pullyou) and is_auto_gang  then
                                --未开启自动拔悠，但自动杠
                                is_show_action_list = has_push_action and (not has_gang_action)
                            end

                            if (not is_auto_gang) and is_auto_pullyou  then
                                --未开启自动杠，但自动拔悠
                                is_show_action_list = has_gang_action and (not has_push_action)
                            end
                        end
                    elseif is_auto_moqie then
                        is_show_action_list = true
                    end
                end
                
                self.timerTable:Append(function()
                    local is_auto_pullyou = normalGameModel:GetAutoPullYou()
                    if data.is_pull_you and is_auto_pullyou then
                        logWarn("auto pull you")
                        --在发送update_action_list中PlayerOperView中已经处理自动拔悠了
                        return
                    end
                    if is_lizhi_auto_out_card and is_xuan_gao_ting then
                        --立直or宣告听自动拔U
                        if data.is_pull_you then
                            --可以拔U
                            if is_auto_pullyou then
                                if pull_you_action_data then
                                    normalGameModel:ReqGameOpt(pull_you_action_data.action, pull_you_action_data.card, pull_you_action_data.idxs, pull_you_action_data.group_cards)
                                end
                            else
                                --手动
                            end
                        else
                            local card = lookPlayer.lastDrawCard
                            local toIndex = player:GetMoveIndexByOutCard(card)
                            normalGameModel:ReqOutCard(card:GetFlag(), card:GetIndexOfSet(), toIndex, false)
                            self.gameTable:OnLocalPlayerReqOutCard()
                        end
                    else
                        --模切逻辑
                        self:OnYouYouMoQie(data,lookPlayer)
                    end
                end, 0.7)

                if #actions > 0 and (not is_show_action_list) then
                    Event.Brocast(InternalEvt.update_action_list, nil, false)
                end
                
                if not is_show_action_list then
                    Event.Brocast(InternalEvt.show_oper_cd_time, false)
                    Event.Brocast(InternalEvt.wait_auto_moqie_ing, true)
                end
            end

            if not lookPlayer:GetIsLiZhi() and not lookPlayer:GetIsXuanGaoTing() then
                --隐藏掉听牌提示按钮
                Event.Brocast(InternalEvt.show_ting_tips_after_out_card, false)
            end
        end
        return
    end

    if is_in_card then
        local lookPlayer = self.componentOwner:GetLookPlayer()
        local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
        local operateSet = normalGameModel:GetOperateSet()
        local curPlayer = self.gameTable:GetCurOperPlayer()
        if curPlayer == lookPlayer then
            --勾选自动模切和立直了的用户 自己帮他主动出牌
            local is_bleed_hu_ald = lookPlayer:GetHasHu()
            local is_xuan_gao_ting = lookPlayer:GetIsXuanGaoTing() and #actions <= 0
            local is_lizhi_auto_out_card = lookPlayer:GetIsLiZhi() and #actions <= 0
            --local is_auto_hu = operateSet[EMjOperateType.Hu] and data.is_zi_mo
            local is_auto_moqie = operateSet[EMjOperateType.Qie] and not data.is_zi_mo
            local is_table_hosting = self.componentOwner:IsTableHosting()
            --优先自动拔北（这里整合了各种摸牌出牌）
            if is_auto_moqie or is_lizhi_auto_out_card or is_table_hosting or is_xuan_gao_ting or is_bleed_hu_ald then

                local is_directive_ctrl = false
                --指令战玩法，如果有牌可打，切没有勾选模切，需要自行操作
                if room_data.options.game_mode == EnumDefine.GameModeType.DirectiveWar then             
                    if is_lizhi_auto_out_card and not is_auto_moqie then
                        local directive_card_num = curPlayer:GetDirectiveNum()
                        if directive_card_num > 0 then
                            is_directive_ctrl = true
                        end
                    end
                end

                local is_show_action_list = false
                if  #actions > 0  then
                    --立直情况下，且有额外操作而言
                    if is_bleed_hu_ald then
                        --没有自动杠，但是有杠的操作空间？
                        for k,v in pairs(actions or {}) do
                            if v.action == EMjActionType.ActionAnGang or v.action == EMjActionType.ActionBuGang then
                                is_show_action_list = true
                                break
                            end
                        end
                    elseif is_lizhi_auto_out_card or is_xuan_gao_ting  then
                        -- 未勾选【自动杠牌】、【自动拔北】情况下，都要出现操作按钮让玩家自己选择
                        local is_auto_bobei = normalGameModel:GetAutoBoBei()
                        local is_auto_gang = normalGameModel:GetAutoGang()
                        if (not is_auto_bobei) and (not is_auto_gang) then
                            is_show_action_list = true
                        else
                            local has_push_action = false
                            local has_gang_action = false
                            for k,v in pairs(actions or {}) do
                                if v.action == EMjActionType.ActionPullNorth then
                                    has_push_action = true
                                end

                                if v.action == EMjActionType.ActionAnGang or v.action == EMjActionType.ActionBuGang then
                                    has_gang_action = true
                                end
                            end
                            if (not is_auto_bobei) and is_auto_gang  then
                                --未开启自动拔北，但自动杠
                                is_show_action_list = has_push_action and (not has_gang_action)
                            end

                            if (not is_auto_gang) and is_auto_bobei  then
                                --未开启自动杠，但自动拔北
                                is_show_action_list = has_gang_action and (not has_push_action)
                            end
                        end
                    elseif is_auto_moqie then
                        is_show_action_list = true
                    end
                end

                local wait_time = 0.7
                self.timerTable:Append(function()

                    if is_hua_flag then
                        return
                    end

                    local is_auto_bobei = normalGameModel:GetAutoBoBei()
                    if data.is_pull_north and is_auto_bobei then
                        logWarn("auto babei")
                        --在发送update_action_list中PlayerOperView中已经处理自动拔北了
                        return
                    end
                    
                    --指令战自己出牌
                    if not is_directive_ctrl and (not is_show_action_list) then
                        local card = lookPlayer.lastDrawCard
                        local toIndex = player:GetMoveIndexByOutCard(card)
                        logWarn("in card toIndex:%s", toIndex)
                        normalGameModel:ReqOutCard(card:GetFlag(), card:GetIndexOfSet(), toIndex, false)
                        self.gameTable:OnLocalPlayerReqOutCard()
                    end

                end, wait_time)

                if #actions > 0 and (not is_show_action_list) then
                    Event.Brocast(InternalEvt.update_action_list, nil, false)
                end
                
                if not is_directive_ctrl then
                    if not is_show_action_list then
                        Event.Brocast(InternalEvt.show_oper_cd_time, false)
                        Event.Brocast(InternalEvt.wait_auto_moqie_ing, true)
                    end
                    is_mo_qie = true
                else
                    --指令战进去模切阶段，一些牌不可操作
                    Event.Brocast(InternalEvt.on_directive_select_out_card)
                end
            end
            
            if not lookPlayer:GetIsLiZhi() and not lookPlayer:GetIsXuanGaoTing() and not lookPlayer:GetHasHu() then
                --隐藏掉听牌提示按钮
                Event.Brocast(InternalEvt.show_ting_tips_after_out_card, false)
            end
        end
    elseif game_mode == EnumDefine.GameModeType.Seventeen then
        local lookPlayer = self.componentOwner:GetLookPlayer()
        local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
        local operateSet = normalGameModel:GetOperateSet()

        self.timerTable:Append(function()
            if operateSet[EMjOperateType.Qie] or self.componentOwner:IsTableHosting() then
                local card = lookPlayer.privateList[#lookPlayer.privateList]
                local toIndex = player:GetMoveIndexByOutCard(card)
                normalGameModel:ReqOutCard(card:GetFlag(), card:GetIndexOfSet(), toIndex, data.is_can_lizhi)
                self.gameTable:OnLocalPlayerReqOutCard()
            end
        end, 0.7)
   end
    self.cur_action_data = data
end

-- 处理他人出牌后的操作提示。
function M:OnRecvOtherActionTips(data)

    log("其他玩家行动出发的出牌提示：%s",TableUtil.ToString(data))
    local room_data = self.componentOwner:GetEnterRoomData()
    local player = self.componentOwner:GetLookPlayer()
    local outPlayer = self.gameTable:GetLastActionPlayer()
    local game_mode = room_data.options.game_mode
    if outPlayer == player then
        logError("OnRecvOtherActionTips player and outPlayer is eq?")
    end
    local lastChairId = outPlayer:GetChairID()
    local lastCard = outPlayer:GetLastOutCard()
    if lastCard and lastCard:GetFlag() ~= data.out_card then
        logError("OnRecvOtherActionTips flag:%s,out_card:%s", lastCard:GetFlag(), data.out_card)
    end

    local out_flag = data.out_card & 0xFF
    local isQingYiSeTrial = game_mode == EnumDefine.GameModeType.QingYiSeTrial
    local actions = {}
    if isQingYiSeTrial then
        table.insert(actions, {action = EMjActionType.ActionChiHu, card = data.out_card})
        self.chihu_info = {out_card = data.out_card}
        for _, action in ipairs(data.action_list) do
            if action == EMjActionType.ActionMingGang then
                local idxs, group_cards = self:GetCardIdx(player.privateList, {out_flag, out_flag, out_flag})
                local seatType = GameHelper.PosIdxToSeatType(player:GetPosIdx(), outPlayer:GetPosIdx())
                local mingGangIdx = GameHelper.SeatTypeToGangIdx(seatType, self.gameTable.options.player_count)
                table.insert(actions, {action = EMjActionType.ActionMingGang, card = data.out_card, idxs = idxs, group_cards = group_cards, gangCardIdx = mingGangIdx, src_chair_id = lastChairId})
            end
        end
    else
        for _, action in ipairs(data.action_list) do
            if action == EMjActionType.ActionChiHu then
                table.insert(actions, {action = EMjActionType.ActionChiHu, card = data.out_card})
                --保留，提供给后续判断立直振听
                self.chihu_info = {out_card = data.out_card}
            elseif action == EMjActionType.ActionMingGang then
                local idxs, group_cards = self:GetCardIdx(player.privateList, {out_flag, out_flag, out_flag})
                local seatType = GameHelper.PosIdxToSeatType(player:GetPosIdx(), outPlayer:GetPosIdx())
                local mingGangIdx = GameHelper.SeatTypeToGangIdx(seatType, self.gameTable.options.player_count)
                table.insert(actions, {action = EMjActionType.ActionMingGang, card = data.out_card, idxs = idxs, group_cards = group_cards, gangCardIdx = mingGangIdx, src_chair_id = lastChairId})
            elseif action == EMjActionType.ActionPeng then
                local idxs, group_cards, new_idxs, new_group_cards = self:GetPengIdx(player.privateList, out_flag)
                table.insert(actions, {action = EMjActionType.ActionPeng, card = data.out_card, idxs = idxs, group_cards = group_cards, src_chair_id = lastChairId})
                if new_idxs ~= nil then
                    table.insert(actions, {action = EMjActionType.ActionPeng, card = data.out_card, idxs = new_idxs, group_cards = new_group_cards, src_chair_id = lastChairId})
                end
            elseif action == EMjActionType.ActionZuoChi then
                local idxs, group_cards, new_idxs, new_group_cards = self:GetChiIdx(player.privateList, out_flag + 1, out_flag + 2)
                table.insert(actions, {action = EMjActionType.ActionZuoChi, card = data.out_card, idxs = idxs, group_cards = group_cards, src_chair_id = lastChairId})
                if new_idxs ~= nil then
                    table.insert(actions, {action = EMjActionType.ActionZuoChi, card = data.out_card, idxs = new_idxs, group_cards = new_group_cards, src_chair_id = lastChairId})
                end
            elseif action == EMjActionType.ActionZhongChi then
                local idxs, group_cards, new_idxs, new_group_cards = self:GetChiIdx(player.privateList, out_flag - 1, out_flag + 1)
                table.insert(actions, {action = EMjActionType.ActionZhongChi, card = data.out_card, idxs = idxs, group_cards = group_cards, src_chair_id = lastChairId})
                if new_idxs ~= nil then
                    table.insert(actions, {action = EMjActionType.ActionZhongChi, card = data.out_card, idxs = new_idxs, group_cards = new_group_cards, src_chair_id = lastChairId})
                end
            elseif action == EMjActionType.ActionYouChi then
                local idxs, group_cards, new_idxs, new_group_cards = self:GetChiIdx(player.privateList, out_flag - 2, out_flag - 1)
                table.insert(actions, {action = EMjActionType.ActionYouChi, card = data.out_card, idxs = idxs, group_cards = group_cards, src_chair_id = lastChairId})
                if new_idxs ~= nil then
                    table.insert(actions, {action = EMjActionType.ActionYouChi, card = data.out_card, idxs = new_idxs, group_cards = new_group_cards, src_chair_id = lastChairId})
                end
            elseif action == EMjActionType.ActionQiangHuaHu then
                table.insert(actions, {action = EMjActionType.ActionQiangHuaHu, card = data.out_card})
            else
                logError("OnCmdOutCardBrc unhandle action:%s", action)
            end
        end
    end
    log("最终的行动列表为：",TableUtil.ToString(actions))

    if game_mode == EnumDefine.GameModeType.Bleed or game_mode == EnumDefine.GameModeType.Purgatory then
        -- 首次荣和仍可手选，已和过牌时由服务端自动荣和。
        local lookPlayer = self.componentOwner:GetLookPlayer()
        if lookPlayer and lookPlayer:GetHasHu() then
            local is_clean_action = false
            for k,v in pairs(actions or {}) do
                if v.action == EMjActionType.ActionChiHu then
                    is_clean_action =true
                    break
                end
            end
            if is_clean_action then
                actions = {}
                Event.Brocast(InternalEvt.show_oper_cd_time, false)
            end
        end
    end

    Event.Brocast(InternalEvt.update_action_list, actions, true, false)
    if #actions > 0 and not isQingYiSeTrial then
        --自己有操作， 给操作的牌特效提示
        self.gameTable:ShowTileTips(true,self.chihu_info)
        Event.Brocast(InternalEvt.show_oper_tips_in_mjtile, true)
    end

    --2026.5.29 补充 自动鸣牌 没有无役可能提示
    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local operateSet = normalGameModel:GetOperateSet()
    if guideModel:IsCanShowWuYiZhenTingTips() and data.maybe_wu_yi and (not operateSet[EMjOperateType.Ming]) then
        Event.Brocast(InternalEvt.show_maybe_wu_yi_tips, true)
    end
end

function M:OnOutCard(cur_chair_id, card)
    if self.componentOwner.look_chair_id ~= cur_chair_id then
        return
    end
    local player = self.componentOwner:GetLookPlayer()
    local isLiZhi = player:GetIsLiZhi()
    local ting_list = player:GetTingList()
    if ting_list ~= nil then
        Event.Brocast(InternalEvt.show_ting_tips_after_out_card, true, {ting_list = ting_list}, isLiZhi, player.cartoon_type)
    else
        if not player:GetHasHu() then
            Event.Brocast(InternalEvt.show_ting_tips_after_out_card, false)
        end
    end
    self.in_ting_info = nil
    self.chihu_info = nil
end

function M:OnDealEnd(privateList, dontRest)
    if dontRest then
        return
    end
    self:Reset()
    -- local lookPlayer = self.gameTable:GetLookPlayer()
    -- --判断听牌信息
    -- local hands = GetHandsByPrivateList(lookPlayer.privateList)
    -- local opt_tab = GameHelper.IsTing(hands)
    -- if #opt_tab > 0 then
    --     lookPlayer:UpdateTingInfo(opt_tab, false)
    -- end
    -- if self.componentOwner.look_chair_id ~= self.componentOwner.banker then
    --     return
    -- end

    -- local player = self.componentOwner:GetLookPlayer()
    -- local hands = GetHandsByPrivateList(player.privateList)
    -- if GameHelper.CanHu(hands) then
    --     local actions = {}
    --     actions[1] = {action = EMjActionType.ActionZiMo}
    --     Event.Brocast(InternalEvt.update_action_list, actions, true)
    -- end     
end

function M:OnUpdateOperateSet(t)
    local gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    if t == EMjOperateType.Qie and self.componentOwner:IsGameStart() then
        --勾选自动模切
        local lookPlayer = self.componentOwner:GetLookPlayer()
        local operateSet = gameModel:GetOperateSet()
        local curPlayer = self.gameTable:GetCurOperPlayer()
        if curPlayer == lookPlayer and operateSet[EMjOperateType.Qie]  then
            local is_auto_hu = operateSet[EMjOperateType.Hu] and self.cur_action_data ~= nil and self.cur_action_data.is_zi_mo
            if is_auto_hu then
                return
            end
            lookPlayer:UpdateHandIndex()
            --如果是悠悠麻将
            if self.gameTable.options.game_play == EnumDefine.GamePlayType.YouYou then
                self:OnYouYouMoQie(self.cur_action_data,lookPlayer)
            else
                local outCard = lookPlayer:GetAutoOutCard()
                if outCard ~= nil then
                    local toIndex = lookPlayer:GetMoveIndexByOutCard(outCard)
                    gameModel:ReqOutCard(outCard:GetFlag(), outCard:GetIndexOfSet(), toIndex, false)
                    self.gameTable:OnLocalPlayerReqOutCard()
                    --清理自动模切timer
                    self.timerTable:Clear()
                else
                    local handsStr = ""
                    for _, card in ipairs(lookPlayer.privateList) do
                        handsStr = handsStr .. card.GetFlag() .. ","
                    end
                    logError("OnUpdateOperateSet Qie outCard is nil handsStr:%s", handsStr)
                end
            end
        end
    end
end

function M:OnYouYouMoQie(action_data,lookPlayer)
    local gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local outCard = lookPlayer:GetYouYouAutoOutCard()
    if outCard ~= nil then
        local toIndex = lookPlayer:GetMoveIndexByOutCard(outCard)
        gameModel:ReqOutCard(outCard:GetFlag(), outCard:GetIndexOfSet(), toIndex, false)
        self.gameTable:OnLocalPlayerReqOutCard()
        --清理自动模切timer
        self.timerTable:Clear()
        return
    end

    if action_data == nil then
        return
    end

    --判断是否可以拔悠，可以跳过
    if action_data.is_pull_you then
        return
    end
    --判断是否可以摸牌，自动摸牌
    if action_data.is_can_in_card then
        local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
        normalGameModel:ReqGameOpt(EMjActionType.ActionHandDrawCard)
        self.timerTable:Clear()
    end
end

function M:OnRunQie()
    
    local gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    if  self.componentOwner:IsGameStart() then
        local lookPlayer = self.componentOwner:GetLookPlayer()
        local curPlayer = self.gameTable:GetCurOperPlayer()
        if curPlayer == lookPlayer then

            local lastAction = curPlayer.lastAction
            local ignoreList =  { EMjActionType.ActionZuoChi ,EMjActionType.ActionZhongChi,EMjActionType.ActionYouChi,
            EMjActionType.ActionPeng ,EMjActionType.ActionChiHu,EMjActionType.ActionMingGang,EMjActionType.ActionAnGang,
            EMjActionType.ActionBuGang,EMjActionType.ActionZiMo,EMjActionType.ActionLiZhi}

            for k,v in pairs(ignoreList) do
                if v == lastAction then
                    return 
                end
            end
            
            lookPlayer:UpdateHandIndex()
            local outCard = lookPlayer:GetAutoOutCard()
            if outCard ~= nil then
                local toIndex = lookPlayer:GetMoveIndexByOutCard(outCard)
                gameModel:ReqOutCard(outCard:GetFlag(), outCard:GetIndexOfSet(), toIndex, false)
                self.gameTable:OnLocalPlayerReqOutCard()
                --清理自动模切timer
                self.timerTable:Clear()
            else
                local handsStr = ""
                for _, card in ipairs(lookPlayer.privateList) do
                    handsStr = handsStr .. card:GetFlag() .. ","
                end
            end
        end
    end
end


return M
