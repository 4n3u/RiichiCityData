--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/08/5 14:31:59
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.sushiGameModel = GameModules.ModelMgr:GetModel(EModelType.SuShiGameModel)
    self.ranks = {}
    for k,go in pairs(uiElemsBinder.ranks or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        self.ranks[k] = ele
    end
    self.activityId = nil
end

function M:OnShow(income,activityId)
    self.activityId = activityId
    self:OnGameCanteenResult()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.endBtn, self.OnClickEndGame)
    UITools.AddSelfClickHandle(self, uiElemsBinder.againBtn, self.OnClickAgain)
    Event.AddSelfListener(self, NetEvt.gameCanteenResult, self.OnGameCanteenResult)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    Event.Brocast(InternalEvt.on_sushi_game_ctrl,5)
    self:Close()
end

function M:OnClose()

end

function M:OnClickEndGame()
    Event.Brocast(InternalEvt.on_sushi_game_ctrl,5)
    self:Close()
end

function M:OnClickAgain()
    Event.Brocast(InternalEvt.on_sushi_game_ctrl,3)
    self:Close()
end

function M:OnGameCanteenResult(data,req_data)
    if req_data == nil then
        return
    end
    local result_data = self.sushiGameModel:GetResultData()
    if result_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.score.text = result_data.score
    local rate_t = string.format("<color=#d96c00>%s</color>",result_data.beyondRatio.."%")
    uiElemsBinder.desc.text = string.format(i18NStr.act_gh_cook_over_02,rate_t)
    for k,ele in ipairs(self.ranks or {}) do
        local rank_data = result_data.itemList[k]
        if rank_data then
            ele.name.text  = rank_data.nickname
            ele.score.text = rank_data.score
            ele.go:SetActive(true)
        else
            ele.go:SetActive(false)
        end
    end
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end


return M