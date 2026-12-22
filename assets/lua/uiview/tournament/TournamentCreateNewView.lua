--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/24 16:53:32
    Comment: 创建自建赛界面
]]

local UIToggleComp = require "UIView/Common/UIToggleComp"
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local InfomationPage = require "UIView/Tournament/InfomationPage"
local PrimaryPage = require "UIView/Tournament/PrimaryPage"
local AdvancedPage = require "UIView/Tournament/AdvancedPage"
local TimerTable = require "Common/TimerTable"


local M = class(UIViewBase)
local menu_configs = {
    [1] = {
        tabTitle = "TOURNAMENT_CREATE_PREFAB_TAB1",
    },
    [2] = {
        tabTitle = "TOURNAMENT_CREATE_PREFAB_TAB2"
    },
    [3] = {
        tabTitle = "TOURNAMENT_CREATE_PREFAB_TAB3"
    }
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.infomationPage = InfomationPage.new(uiElemsBinder.page1,self)
    self.primaryPage = PrimaryPage.new(uiElemsBinder.page2,self)
    self.advancedPage = AdvancedPage.new(uiElemsBinder.page3,self)
    self.select_page_idx = 1
    self.tab_list_view = SimpleListView.new(uiElemsBinder.tabCt, uiElemsBinder.tabItem, self.OnInitTabItem, self.OnUpdateTabItem, self)
    self.ok_call_back = nil
    self.enter_rules = nil
    self.is_disable = false
    self.timerTable = nil
    self.match_info = nil
    self.room_id = nil
end

function M:OnShow(ok_cb, match_info, disable_editor,roomId)
    --刷新tabs
    self.room_id = roomId
    local uiElemsBinder = self.uiElemsBinder
    self.ok_call_back = ok_cb
    self.tab_list_view:UpdateListData(menu_configs)
    self:ChangePage(self.select_page_idx)
    if match_info then
        self.infomationPage:SetSettings(match_info)
        self.enter_rules = match_info
        if match_info.playerCount == 2 or match_info.GameMode == EnumDefine.GameModeType.TaiWan  then
            self.primaryPage:SetModeRule(match_info)
        else
            self.primaryPage:SetModeDef(match_info.GameMode)
            self.primaryPage:SetPlayerCountRule(match_info)
        end
        uiElemsBinder.ok_txt.text = i18NStr.TOURNAMENT_BUILD_MODIFY
        uiElemsBinder.title_txt.text = i18NStr.FRIEND_ROOM_BTN_CHANGE_RULE
    else
        uiElemsBinder.title_txt.text = i18NStr.TOURNAMENT_CREATE_TITLE_1
        uiElemsBinder.ok_txt.text = i18NStr.TOURNAMENT_CREATE_OK
        --获取设置
        self.matchModel:getSelfMatchRule()
    end

    --禁止编辑
    if disable_editor then
        self.infomationPage:SetDisable(true)
        self.primaryPage:SetDisable(true)
        self.advancedPage:SetDisable(true)
        uiElemsBinder.readBtn:SetActive(false)
        uiElemsBinder.okBtn:SetActive(false)
        uiElemsBinder.title_txt.text = i18NStr.TOURNAMENT_CREATE_TITLE_2
        self.is_disable = true
    else
        uiElemsBinder.readBtn:SetActive(true)
        uiElemsBinder.okBtn:SetActive(true)
    end
    self.timerTable = TimerTable.new()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOK)
    UITools.AddSelfClickHandle(self, uiElemsBinder.readBtn, self.OnClickRead)
    UITools.AddSelfClickHandle(self, uiElemsBinder.eventMask, self.OnClickClose)
    Event.AddSelfListener(self,NetEvt.getSelfMatchRule,self.OnGetSelfMatchRule)
    Event.AddSelfListener(self,NetEvt.createSelfBuild,self.OnCreateSelfBuild)
    Event.AddSelfListener(self,NetEvt.changeSelfCfg,self.OnChangeSelfCfg)
    Event.AddSelfListener(self,NetEvt.selfMatchRuleByID,self.OnSelfMatchRuleByID)
end

function M:OnInitTabItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, elemsBinder.item)
    UITools.AddSelfClickHandle(self, elemsBinder.item, self.OnClickTabItem, item_info)
end

function M:OnUpdateTabItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local is_select = self.select_page_idx == data_idx
    local color_format = is_select and "<color=#274c75>%s</color>" or "<color=#ffffff>%s</color>"
    local tab_title = i18NStr[data.tabTitle or ""]
    elemsBinder.name_txt.text = string.format(color_format,tab_title) 
    elemsBinder.select:SetActive(is_select)
end

function M:OnClickTabItem(go,item_info)
    if self.select_page_idx ~= item_info.data_idx then
        self.select_page_idx = item_info.data_idx
        self.tab_list_view:ReloadDatas()
        self:ChangePage(self.select_page_idx)
    end
end

function M:ChangePage(page_idx)
    local uiElemsBinder = self.uiElemsBinder
    for idx,page in pairs(uiElemsBinder.pages or {}) do
        if idx == page_idx then
            page:SetActive(true)
        else
            page:SetActive(false)
        end
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOK()
    self.timerTable:Append(function()
        self:GetRuleAndSend()
    end,0.3,1)
end

function M:OnClickRead()


    UIHelper.ShowView(UIViewDef.TournamentInput,i18NStr.TOURNAMENT_CREATE_MATCH_COPY,i18NStr.TOURNAMENT_CREATE_MATCH_COPY_TEXT_1,i18NStr.TOURNAMENT_CREATE_MATCH_COPY_TEXT_2,0,"",function (msg)
        if msg == "" then
            CommonHelper.ShowTips(i18NStr.error_code_232)
            return
        end
        self.matchModel:selfMatchRuleByID(msg)
    end)
end

function M:GetRuleAndSend()

    local rule = {}
    local pass = self.infomationPage:GetSettings(rule)
    if not pass then
        return
    end
    pass = self.primaryPage:GetSettings(rule)
    if not pass then
        return
    end
    pass = self.advancedPage:GetSettings(rule)
    if not pass then
        return
    end


    if self.ok_call_back then 
        self.ok_call_back(rule)
    end
end

function M:OnGetSelfMatchRule(data,req_data)

    local last_rule = self.matchModel:GetLastCreateRule()
    if last_rule then
        self.primaryPage:SetPlayerCountRule(last_rule)
    else
        --设置默认值
        local def_set = self.primaryPage:GetDefault(4)
        self.primaryPage:SetPlayerCountRule(def_set)
    end
end

function M:OnCreateSelfBuild(ret_data)

    if ret_data and (ret_data.code == ErrorCode.ErrSelfNameReuse or ret_data.code == ErrorCode.ErrBadWord) then
        CommonHelper.ShowTips(i18NStr["error_code_"..ret_data.code])
        return
    end
    if GameModules.CheckHttpCode(ret_data,true) then
        self:Close()
        CommonHelper.ShowTips(i18NStr.ROOM_CREATE_SUCCESS)
    end
end

function M:OnChangeSelfCfg(ret_data)
    if ret_data and (ret_data.code == ErrorCode.ErrSelfNameReuse or ret_data.code == ErrorCode.ErrBadWord) then
        CommonHelper.ShowTips(i18NStr["error_code_"..ret_data.code])
        return
    end
    if GameModules.CheckHttpCode(ret_data,true) then
        self:Close()
        CommonHelper.ShowTips(i18NStr.ROOM_RULE_CHANGE_SUCCESS)
    end
end

--获取规则
function M:OnSelfMatchRuleByID(data,req_data)
    if data == nil then
        return
    end

    local info_data = {}
    self.infomationPage:GetSettings(info_data)

    if info_data.fightType ~= data.fightType and self.room_id ~= nil then
        CommonHelper.ShowTips(i18NStr.TOURNAMENT_MODIFY_MATCH_COPY_ERROR)
        return
    end
    CommonHelper.ShowTips(i18NStr.TOURNAMENT_CREATE_MATCH_COPY_SUCCESS)
    UIHelper.HideView(UIViewDef.TournamentInput)
    --新的规则
    self.infomationPage:SetSettings(data,true)
    self.enter_rules = data
    self.primaryPage:SetModeRule(data)
    self.primaryPage:SetPlayerCountRule(data)
    --查看目前的页面
    self:OnClickTabItem(nil,{data_idx = 1})
    self.infomationPage:ToTop()
end

function M:UpdateLanguage()
    local uiElemsBinder         = self.uiElemsBinder
    uiElemsBinder.ok_txt.text   = i18NStr.TOURNAMENT_CREATE_OK
    uiElemsBinder.read_txt.text = i18NStr.TOURNAMENT_CREATE_MATCH_COPY
end

return M
