--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/10/17 14:47:37
    Comment     : 台麻入口
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local CommLeisureRankShow      = require "UIView/Common/CommLeisureRankShow"
local M          = class(UIViewBase)

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.taiwanMahjongModel = GameModules.ModelMgr:GetModel(EModelType.TaiwanMahjongModel)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type LobbyModel
    self.lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    self.commLeisureRankShow  = CommLeisureRankShow.new(uiElemsBinder.commLeisureRankShow,EnumDefine.LeisureModelType.Taiwan,self,self.uiResLoaderCmptCache)
    self.class_items = {}
    for k,go in ipairs(uiElemsBinder.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.class_items,ele)
    end
    self.topcurrencyView = nil
    self.is_receive_enter_room = false
    self.match_info = {}

    local root1 = uiElemsBinder.ruleTipsBtn.transform.parent:GetComponent("RectTransform")
    uiElemsBinder.cutout_list = {root1}

    local root2 = uiElemsBinder.currencyNode:GetComponent("RectTransform")
    uiElemsBinder.cutout_list_right = {root2}
    
end

function M:OnInitChildView()
    local uiElemsBinder = self.uiElemsBinder
    self.topcurrencyView = self:CreateChildView(nil, UISubViewDef.TopCurrency, uiElemsBinder.currencyNode)
end

function M:OnShow()
    self.topcurrencyView:Show()
    self.taiwanMahjongModel:taiwanGameConfig()
    UIHelper.ShowView(UIViewDef.MatchingStatus)
    CommonHelper.GameFlowLog("tai_mahjong_entrance_click")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.hallBtn, self.OnClickHall)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleTipsBtn, self.OnClickRuleTip)
    for idx,ele in pairs(self.class_items or {}) do
        UITools.AddSelfClickHandle(self, ele.startBtn, self.OnClickStart,idx)
    end
    Event.AddSelfListener(self, NetEvt.taiwanGameConfig, self.OnTaiwanGameConfig)
    Event.AddSelfListener(self, NetEvt.taiwanGameSign, self.OnTaiwanGameSign)
    Event.AddSelfListener(self, NetEvt.taiwanGameCancel, self.OnTaiwanGameCancle)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnS2CCMDEnterRoom)
    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnLoginBack)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.commLeisureRankShow then
        self.commLeisureRankShow:Destroy()
        self.commLeisureRankShow = nil
    end
end

--界面销毁
function M:OnDestroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil 
    end
end

function M:OnRefershMatchBtn()

end

function M:OnClickClose()
    self:Close()
end

function M:OnClickHall()
    CommonHelper.GameFlowLog("tai_mahjong_homeback_click")
    self:Close()    
    UIHelper.HideView(UIViewDef.LeisureGames)
end

function M:OnClickRuleTip()
   

    UIHelper.ShowView(UIViewDef.TaiwanMahjongRule,1)
end

function M:OnTaiwanGameConfig(data,req_data)
    local main_page_data = self.taiwanMahjongModel:GetMainPageData()
    if main_page_data == nil then
        return
    end

    for idx,ele in pairs(self.class_items or {}) do
        local cfg = main_page_data[idx]
        if cfg then
            ele.go:SetActive(true)
            local fm = i18NStr.TAI_MAHJONG_MATCH_DESCRIPTION2
            if cfg.roundType ==  3 then
                fm = i18NStr.TAI_MAHJONG_MATCH_DESCRIPTION1
            end
            local tai = cfg.taiScore
            local di = cfg.bottomScore
            if cfg.bottomScore >= 10000 then
                di = math.floor(cfg.bottomScore / 1000).."K"
            end
            if cfg.taiScore >= 10000 then
                tai = math.floor(cfg.taiScore / 1000).."K"
            end
            local game_name = string.format(fm,di,tai)
            ele.content.text = game_name
            local taiwanMajongMatchStatusDatas = self.lobbyModel:GetTaiwanMahjongStatus() or {}
            local statusData = taiwanMajongMatchStatusDatas[idx]
            if statusData and statusData.is_matching then
                ele.startTxt.text = i18NStr.MATCHING_VIEW_MATCHING
            else
                ele.startTxt.text = i18NStr.TAI_MAHJONG_MATCH_START
            end
        else
            ele.go:SetActive(false)
        end
    end
end

function M:OnS2CCMDEnterRoom()
    self.is_receive_enter_room = true
end

function M:OnLoginBack()
    if not UIHelper.IsViewShow(UIViewDef.MatchingStatus) then
        UIHelper.ShowView(UIViewDef.MatchingStatus)
        self:OnTaiwanGameCancle()
    end
    self.lobbyModel:ResetMatchingStatus()
    self.taiwanMahjongModel:taiwanGameConfig()
end

function M:OnTaiwanGameCancle(data,req_data)
    self:OnTaiwanGameConfig()
end

function M:OnTaiwanGameSign(data,req_data)
    self:OnTaiwanGameConfig()
    self.match_info.rule = { playerCount = 4 };
    --UIHelper.ShowView(UIViewDef.TaiwanMahjongMatching, self.match_info, true, self.is_receive_enter_room)
end

function M:OnClickStart(go,idx)

    local main_page_data = self.taiwanMahjongModel:GetMainPageData()
    if main_page_data == nil then
        return
    end
    local data = main_page_data[idx]
    local taiwanMajongMatchStatusDatas = self.lobbyModel:GetTaiwanMahjongStatus() or {}
    local statusData = taiwanMajongMatchStatusDatas[idx]
    if statusData and statusData.is_matching then
        --CommonHelper.ShowTips(i18NStr.MATCHING_VIEW_MATCHING)
        self.taiwanMahjongModel:taiwanGameCancel(statusData.matchID,statusData.configID)
        return
    end
    
    local has_count = self.bagpackModel:GetItemNum(data.chargeItemId)
    local enought = has_count >= data.chargeItemNum
    if not enought then
        local tip =  string.format(i18NStr.TAI_MAHJONG_MATCH_TIPS_1,data.chargeItemNum)
        CommonHelper.ShowConfirm(tip,function()
            --跳转到猫头鹰币兑换
            UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.owlCoin) 
        end)
        return
    end
    local log_key = string.format("tai_mahjong_coins_%s_match",idx)
    CommonHelper.GameFlowLog(log_key)
    GameModules.ModelMgr:GetModel(EModelType.Broadcast):ClearOfficeMatchingChangeData()
    self.taiwanMahjongModel:taiwanGameSign(data.id,idx)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    for idx,ele in pairs(self.class_items or {}) do
        ele.name.text = i18NStr.TAI_MAHJONG_MATCH_NAME
 
        --ele.startTxt.text = i18NStr.TAI_MAHJONG_MATCH_START
    end
    uiElemsBinder.title.text = i18NStr.TAI_MAHJONG_NAME
end

return M
