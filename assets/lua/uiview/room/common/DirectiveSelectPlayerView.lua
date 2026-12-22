--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/3/12 14:47:37
    Comment     : 补牌
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(UIViewBase)

function M:OnInit(viewGo)
    self.directiveMiddleModel = GameModules.ModelMgr:GetModel(EModelType.DirectiveMiddleModel)
    self.normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    self.player_head_go = {}
    self.select_user_id = nil
    self.enter_room_data = nil
    self.bef_select_go = nil
    self.look_chair_id = nil
    self.call_back = nil
    self.player_ids = nil
    self.is_auto_select = false
end

function M:OnShow(enter_room_data,look_chair_id,player_ids,call_back)
    self.player_ids = player_ids
    self.look_chair_id = look_chair_id
    self.enter_room_data = enter_room_data
    self.call_back = call_back
    if #player_ids == 1 then
        self.is_auto_select = true
    end
    self:RefreshBaseInfo()
    self:RefreshBtnState()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancelBtn, self.OnClickCancel)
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

function M:RefreshBaseInfo()
    local head_info = self.directiveMiddleModel:GetRoomHeadInfo()
    if head_info == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    --copy每个节点
    for idx,user_id in pairs(self.player_ids or {}) do
        local player_data = self:GetPlayerData(user_id)
        if player_data then
            local chair_id = player_data.position_at + 1
            local seat = GameHelper.ChairIDToPosIdx(self.look_chair_id, chair_id, self.enter_room_data.options.player_count)
            local info = head_info[seat]
            local elemsBinder  = info.elemsBinder
            local head_go = elemsBinder.headGo
            local position = head_go.transform.position
            local copy_go = FunctionUtil.newObject(head_go, uiElemsBinder.players)
            copy_go.transform.position = position
            self.player_head_go[seat] = {
                go = copy_go,
                player_data = info.player_data 
            }
            UITools.AddSelfClickHandle(self, copy_go, self.OnClickHeadGo,seat)
            
            if self.is_auto_select then
                --自动选择一个玩家
                self:OnClickHeadGo(copy_go,seat)
            end
        end
    end
end

function M:GetPlayerData(user_id)
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if game then
        local data = game:GetPlayerData(user_id)
        return data
    end
    return nil
end


function M:OnClickOk()
    self:Close()
    if self.call_back then
        self.call_back(self.select_user_id)
    end
end

function M:RefreshBtnState()
    local uiElemsBinder = self.uiElemsBinder
    if self.select_user_id == nil then
        uiElemsBinder.okBtn:SetState(EnumDefine.ButtonState.Gray)
    else
        uiElemsBinder.okBtn:SetState(EnumDefine.ButtonState.Normal)
    end
end

function M:OnClickCancel()
    self:Close()
    if self.call_back then
        self.call_back(nil)
    end
end

function M:OnClickHeadGo(go,idx)
    local info = self.player_head_go[idx]
    if info == nil then
        return
    end
    if info.player_data then
        local aim_user_id = info.player_data.user.user_id
        if aim_user_id == self.select_user_id then
            --反选
            if self.bef_select_go then
                self.bef_select_go:SetActive(false)
            else
                local select_trans = go.transform:Find("Select")
                if select_trans then
                    select_trans.gameObject:SetActive(false)
                end
            end
            self.select_user_id = nil
        else
            if self.bef_select_go then
                self.bef_select_go:SetActive(false)
            end
            local select_trans = go.transform:Find("Select")
            if select_trans then
                select_trans.gameObject:SetActive(true)
                self.bef_select_go = select_trans.gameObject
            end
            self.select_user_id = info.player_data.user.user_id
        end
    end
    self:RefreshBtnState()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.command_card_text_select
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_QUEREN
    uiElemsBinder.cancelTxt.text = i18NStr.COMMON_NAME_QUXIAO


end

return M
