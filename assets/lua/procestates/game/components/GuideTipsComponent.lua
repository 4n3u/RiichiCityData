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

function M:Init(gameGuide)
    self.componentOwner = gameGuide
    self.gameTable = gameGuide:GetGameTable()
    --自动模切timer
    self.timerTable = TimerTable.new()
end

function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.on_out_card, self.OnOutCard)
    Event.AddSelfListener(self, InternalEvt.on_deal_end, self.OnDealEnd)

    Event.AddSelfListener(self, InternalEvt.on_click_oper, self.OnClickOper)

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

--[[
    补杠
]]
--region---------------------event------------------

function M:OnClickOper(actionType, actionInfo)

    log("引导点击了按钮，执行操作！！！")
end

--当前动作
function M:OnRecvCurrentActionTips(data)

    log("行动列表 is%s",TableUtil.ToString(data))
    local player = self.componentOwner:GetLookPlayer()
    local room_data = self.componentOwner:GetEnterRoomData()
    local is_in_card = true
    if data.in_card == 0 or data.in_card == nil then
        is_in_card = false
    end
    local game_mode = room_data.options.game_mode

   if game_mode == EnumDefine.GameModeType.YouYou then
        local actions = {}
        local pull_you_action_data = nil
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

            log("DDDDD-----DDDDD4444555555")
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
        
        Event.Brocast(InternalEvt.update_action_list, actions, true, true,nil)
    else
        local actions = {}
        for _, action in ipairs(data.action_list or {}) do    
            if action == EMjActionType.ActionMingGang then
                local outPlayer = self.gameTable:GetLastActionPlayer()
                local lastChairId = outPlayer:GetChairID()
                local out_flag = data.out_card & 0xFF
                local idxs, group_cards = self:GetCardIdx(player.privateList, {out_flag, out_flag, out_flag})
                local seatType = GameHelper.PosIdxToSeatType(player:GetPosIdx(), outPlayer:GetPosIdx())
                local mingGangIdx = GameHelper.SeatTypeToGangIdx(seatType, self.gameTable.options.player_count)
                table.insert(actions, {action = EMjActionType.ActionMingGang, card = data.out_card, idxs = idxs, group_cards = group_cards, gangCardIdx = mingGangIdx, src_chair_id = lastChairId})
               break
            end
        end
    
        --抢花胡
        if data.is_can_qiang_hua_hu then
            table.insert(actions, {action = EMjActionType.ActionQiangHuaHu, card = data.in_card})
        end
    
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
                table.insert(actions, {action = EMjActionType.ActionLiZhi, card = data.in_card, in_ting_info = data.in_ting_info})
            end
    
             --台麻
            if data.is_can_xuan_gao_ting then
                table.insert(actions, {action = EMjActionType.ActionXuanGaoTing, card = data.in_card, in_ting_info = data.in_ting_info})
            end
    
            if data.is_kai_li_zhi then
                table.insert(actions, {action = EMjActionType.ActionKaiLiZhi, card = data.in_card, in_ting_info = data.in_ting_info})
            end
            log("OnRecvCurrentActionTips in_ting_info:%s", TableUtil.ToString(self.in_ting_info))
        end
        if data.is_nine_cards then
            table.insert(actions, {action = EMjActionType.ActionEndGame})
        end
        if data.is_pull_north then
            --拔北
            local north_card = GameHelper.GetNorth()
            table.insert(actions, {action = EMjActionType.ActionPullNorth, card = north_card})
        end
        Event.Brocast(InternalEvt.update_action_list, actions, true, true)
    end

end

function M:OnRecvOtherActionTips(data)
    log("其他玩家行动出发的出牌提示：%s",TableUtil.ToString(data))
    local out_flag = data.out_card & 0xFF
    local actions = {}
    local chihu_info = nil
    for k,idx in pairs(data.action_list) do
        local item = { action = idx,card = data.out_card }
        table.insert(actions,item)
        if item.action == EMjActionType.ActionChiHu then
            chihu_info = item
        end 
    end    
    log("最终的行动列表为：",TableUtil.ToString(actions))
    Event.Brocast(InternalEvt.update_action_list, actions, true, false)
    if #actions > 0 then
        --自己有操作， 给操作的牌特效提示
        self.gameTable:ShowTileTips(true,chihu_info)
        Event.Brocast(InternalEvt.show_oper_tips_in_mjtile, true)
    end

end

function M:OnOutCard(cur_chair_id, card)
    if self.componentOwner.look_chair_id ~= cur_chair_id then
        return
    end
    local player = self.componentOwner:GetLookPlayer()
    local isLiZhi = player:GetIsLiZhi()
    local ting_list = player:GetTingList()

    log("get ting list is %s",TableUtil.ToString(ting_list))
    
    if ting_list ~= nil then
        Event.Brocast(InternalEvt.show_ting_tips_after_out_card, true, {ting_list = ting_list}, isLiZhi)
    else
        Event.Brocast(InternalEvt.show_ting_tips_after_out_card, false)
    end

    self.in_ting_info = nil
    self.chihu_info = nil
end

function M:OnDealEnd()
    self:Reset()        
end

function M:OnUpdateOperateSet(t)
    local gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    if t == EMjOperateType.Qie and self.componentOwner:IsGameStart() then
        local lookPlayer = self.componentOwner:GetLookPlayer()
        local operateSet = gameModel:GetOperateSet()
        local curPlayer = self.gameTable:GetCurOperPlayer()
        if curPlayer == lookPlayer and operateSet[EMjOperateType.Qie]  then
            local is_auto_hu = operateSet[EMjOperateType.Hu] and self.cur_action_data ~= nil and self.cur_action_data.is_zi_mo
            if is_auto_hu then
                return
            end
            lookPlayer:UpdateHandIndex()
            local outCard = lookPlayer:GetAutoOutCard()
            if outCard ~= nil then
                --self:ReqOutCard(lookPlayer, outCard, true)
                --local card = lookPlayer.lastDrawCard
                local toIndex = lookPlayer:GetMoveIndexByOutCard(outCard)
                --logWarn("in card toIndex:%s", toIndex)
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
                    handsStr = handsStr .. card.GetFlag() .. ","
                end
            end
        end
    end
end


return M