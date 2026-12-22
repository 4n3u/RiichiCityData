
--[[
    回放操作组件
]]
local M = class()
local csharp = csharp
local GameModules = GameModules
local CommonHelper = CommonHelper

function M:Init(gameNormal)
    self.lockCamera = gameNormal:GetLockCamera()
    self.gameTable = gameNormal:GetGameTable()
    self.componentOwner = gameNormal

    csharp.EventHandlerComp.s_onPointerDown = function(eventHandler, eventData)
        self:OnPointerDown(eventHandler, eventData)
    end
end

function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.on_global_point_down, self.OnGlobalPointDown)

    Event.AddSelfListener(self, InternalEvt.update_ting_info, self.OnUpdateTingInfo)

    Event.AddSelfListener(self, InternalEvt.recv_current_action_tips, self.OnRecvCurrentActionTips)
    Event.AddSelfListener(self, InternalEvt.recv_other_action_tips, self.OnRecvOtherActionTips)
    Event.AddSelfListener(self, InternalEvt.on_out_card, self.OnOutCard)
    Event.AddSelfListener(self, InternalEvt.show_game_end, self.OnShowGameEnd)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Release()
    csharp.EventHandlerComp.s_onPointerDown = nil
end

function M:OnPointerDown(eventHandler, eventData)
    local curCard = eventHandler.luaTable
    local localPlayer = self.gameTable:GetLocalPlayer()
    if self.selectCard ~= nil then
        self.selectCard:UnSelect()
        if self.selectCard ~= curCard then
            self.selectCard = curCard
            self.selectCard:OnClick()
        else
            self.selectCard = nil
        end
    else
        self.selectCard = curCard
        self.selectCard:OnClick()
    end
    
    Event.Brocast(InternalEvt.on_update_select_card, self.selectCard)
end


function M:OnClickEmpty()
    if self.selectCard ~= nil then
        self.selectCard:UnSelect()
        self.selectCard = nil
    end
    Event.Brocast(InternalEvt.on_update_select_card, self.selectCard)
end

--[[
    点击到了手牌也算是UI
]]
function M:OnGlobalPointDown(is_click_ui)
    if not is_click_ui then
        self:OnClickEmpty()
        GameModules.UIMgr:PlayClickEffect()
    else
        local selectGo = csharp.EventSystem.current.currentSelectedGameObject
        if not FunctionUtil.IsNil(selectGo) then
            if selectGo.tag == "MjTile" or selectGo.tag == "UnPlayClickEffect" then
                --logWarn("click mj tile")
            else
                --logWarn("click %s", selectGo.tag)
                self:OnClickEmpty()
                GameModules.UIMgr:PlayClickEffect()
            end
        end
    end
end

function M:OnUpdateTingInfo(data)
    --这里处理向听数
    --牌的向听列表
    if data.diff_ting_map then
        local player = self.componentOwner:GetLookPlayer()
        if player then
            player:SetXiangTingList(data.diff_ting_map)
        end
    end
end

function M:OnRecvCurrentActionTips(data)
    local player = self.componentOwner:GetLookPlayer()
    local is_in_card = true
    if data.in_card == 0 or data.in_card == nil then
        is_in_card = false
    end

    local actions = {}
    if data.is_zi_mo then
        table.insert(actions, {action = EMjActionType.ActionZiMo})
    end
    if data.gang_cards ~= nil and data.gang_cards ~= "" and #data.gang_cards > 0 then
        for _, flag in ipairs(data.gang_cards) do
            table.insert(actions, {action = EMjActionType.ActionAnGang})
        end
    end
    if data.bu_gang_cards ~= nil and data.bu_gang_cards ~= "" and #data.bu_gang_cards > 0 then
        for _, flag in ipairs(data.bu_gang_cards) do
            table.insert(actions, {action = EMjActionType.ActionBuGang})
        end
    end
    if data.in_ting_info ~= nil and data.in_ting_info ~= "" and #data.in_ting_info > 0 then
        self.in_ting_info = data.in_ting_info
        if data.is_can_lizhi then
            table.insert(actions, {action = EMjActionType.ActionLiZhi})
        end
        log("OnRecvCurrentActionTips in_ting_info:%s", TableUtil.ToString(self.in_ting_info))
    end
    if data.is_nine_cards then
        table.insert(actions, {action = EMjActionType.ActionEndGame})
    end

    Event.Brocast(InternalEvt.update_action_list, actions, true, true)
end

function M:OnRecvOtherActionTips(data)
    local player = self.componentOwner:GetLookPlayer()

    local actions = {}
    for _, action in ipairs(data.action_list) do
        if action == EMjActionType.ActionChiHu then
            table.insert(actions, {action = EMjActionType.ActionChiHu})
        elseif action == EMjActionType.ActionMingGang then
            table.insert(actions, {action = EMjActionType.ActionMingGang})
        elseif action == EMjActionType.ActionPeng then
            table.insert(actions, {action = EMjActionType.ActionPeng})
        elseif action == EMjActionType.ActionZuoChi then
            table.insert(actions, {action = EMjActionType.ActionZuoChi})
        elseif action == EMjActionType.ActionZhongChi then
            table.insert(actions, {action = EMjActionType.ActionZhongChi})
        elseif action == EMjActionType.ActionYouChi then
            table.insert(actions, {action = EMjActionType.ActionYouChi})
        else
            logError("OnRecvOtherActionTips unhandle action:%s", action)
        end
    end

    Event.Brocast(InternalEvt.update_action_list, actions, true, false)
end

function M:OnOutCard(cur_chair_id, card, action_data, out_card)
    if self.componentOwner.look_chair_id ~= cur_chair_id then
        return
    end
    local player = self.componentOwner:GetLookPlayer()
    local isLiZhi = player:GetIsLiZhi()
    local ting_list = player:GetTingList()
    if ting_list ~= nil then
        Event.Brocast(InternalEvt.show_ting_tips_after_out_card, true, {ting_list = ting_list}, isLiZhi)
    else
        Event.Brocast(InternalEvt.show_ting_tips_after_out_card, false)
    end
    if self.selectCard ~= nil then
        if self.selectCard ~= out_card then
            self.selectCard:UnSelect()
        end
        self.selectCard = nil
    end

    self.in_ting_info = nil
    self.chihu_info = nil
end

function M:OnShowGameEnd()
    if self.selectCard ~= nil then
        self.selectCard:UnSelect()
        self.selectCard = nil
    end
end

return M