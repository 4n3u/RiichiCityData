--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/6/15 11:30:19
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)

local role_infos = {
    [10013] = {roleId = 10013,skinId = 1001303},
    [10014] = {roleId = 10014,skinId = 1001402},
    [10015] = {roleId = 10015,skinId = 1001502},
    [10009] = {roleId = 10009,skinId = 1000904},
}

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.summerLiveModel = GameModules.ModelMgr:GetModel(EModelType.SummerLiveModel)
    self.aim_cor = nil
end

function M:OnShow(activity_data)

    self.can_close = false
    self.activity_data = activity_data
    local activity_id =  activity_data.activityId
    self.summerLiveModel:liveRank(activity_id)
    self.rank_no_list= {}
    self.no1_live = nil
    self.timerTable = TimerTable.new()
    self.timerTable:Append(function()
        self.can_close = true
    end,3,1)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    Event.AddSelfListener(self, InternalEvt.liveRank, self.liveRank)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.aim_cor then
        coroutine.stop(self.aim_cor)
        self.aim_cor = nil
    end
end

function M:OnClickClose()

    if self.can_close then
        self:Close()
        if self.no1_live then
            UIHelper.ShowView(UIViewDef.SummerLiveChampion,self.activity_data,self.no1_live)
        end
    end
end

function M:liveRank(data,req_data)

    local live_rank_data = self.summerLiveModel:GetLiveRankData()
    local uiElemsBinder = self.uiElemsBinder
    local rank_info = {
        [1] = 1,
        [2] = 2,
        [3] = 3,
        [4] =  4
    }
    for idx,v in pairs(live_rank_data.ranks or {} ) do
        local go = uiElemsBinder.role_list[idx]
        local ele = CommonHelper.GetUIElemBinder(go)
        local txt = v.point
        if v.point > 1000000 then
            txt = math.floor(v.point / 10000 + 0.5).."w"
        end
        ele.score.text = txt
        if v.rank == 1 then
            self.no1_live = v
            self.timerTable:Append(function()
                ele.winIcon:SetActive(true)
            end,2,1)
        else
            ele.winIcon:SetActive(false)
        end
        rank_info[idx] = ele.rank_list[v.rank]
        local live = role_infos[v.id]
        UIHelper.LoadRoleImg(live.roleId, live.skinId,nil, self.uiResLoaderCmptCache, ele.roleImg,EnumDefine.ShowRolePanel.SummerSettleMent)
    end

    self.aim_cor = coroutine.start(self.AimCor,self,rank_info)
    self.can_close = true
    self.timerTable:Append(function()
        self:OnClickClose()
    end,4,1)
end

function M:AimCor(rank_info)
    local uiElemsBinder = self.uiElemsBinder
    coroutine.wait(0.5)
    for i = 4,1,-1 do
        local bg = uiElemsBinder.name_bgs[i]
        bg:SetActive(true)
        coroutine.wait(0.1)
    end

    for i = 4,1,-1 do
        local bg = rank_info[i]
        bg:SetActive(true)
        coroutine.wait(0.1)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
