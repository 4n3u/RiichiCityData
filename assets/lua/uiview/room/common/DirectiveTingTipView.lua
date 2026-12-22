--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/3/12 14:47:37
    Comment     : 指令听牌提示
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local TingType2Str = {
    [1] = "command_card_text_card_4001_2",
    [2] = "command_card_text_card_4001_3",
    [3] = "command_card_text_card_4001_1",
    [4] = "command_card_text_card_4001_4"
}

function M:OnInit(viewGo)
    self.normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
end

function M:OnShow(look_user_id,states)
    self.normalGameModel:ReqCommandGameOtherTingInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.rsp_command_game_other_ting_info, self.OnRspCommandGameOtherTingInfo)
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
    self:AnimClose()
end

function M:AnimClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnRspCommandGameOtherTingInfo(data)
    if data == nil then
        return
    end
    local res_str = ""
    for k,v in pairs(data.Data or {}) do
        local user_id = v.UserID
        local player_data = self:GetPlayerData(user_id)
        if player_data then
            local ting_str = ""
            local ting_list = self:SortTingCard(v.TingCategoryList)
            for _,item in ipairs(ting_list or {}) do
                local key = TingType2Str[item.ting_type] or ""
                local end_str = _ < #ting_list and "," or ""
                ting_str = ting_str..(i18NStr[key] or "")..end_str
            end
            local ct = string.format(i18NStr.command_card_text_card_4001,player_data.user.nickname,ting_str)
            res_str = res_str..ct.."\n"
        end
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.content_txt.text = res_str
end

--排序
function M:SortTingCard(ting_data)
    local ting_list = {}
    for k,ting_type in pairs(ting_data or {}) do
        local item = {ting_type = ting_type,sort_idx = 10}
        if ting_type == 3 then --万
            item.sort_idx = 50
        end
        if ting_type == 1 then --筒
            item.sort_idx = 40
        end

        if ting_type == 2 then --条
            item.sort_idx = 30
        end
        table.insert(ting_list,item)
    end
    table.sort(ting_list,function(a,b)
        return a.sort_idx > b.sort_idx
    end)
    return ting_list
end


function M:GetPlayerData(user_id)
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if game then
        local data = game:GetPlayerData(user_id)
        return data
    end
    return nil
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.ok_txt.text = i18NStr.COMMON_NAME_QUEREN
    uiElemsBinder.title.text = i18NStr.PROMPT_TITLE
end

return M
