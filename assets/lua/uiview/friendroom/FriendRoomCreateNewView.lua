--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/03/27 16:53:32
    Comment: 创建自建赛界面
]]
local UIViewBase     = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local PrimaryPage    = require "UIView/FriendRoom/PrimaryPage"
local AdvancedPage   = require "UIView/FriendRoom/AdvancedPage"
local TimerTable     = require "Common/TimerTable"
local FMAction       = EnumDefine.FriendMatchPlayerAction
local M = class(UIViewBase)
local menu_configs = {
    [1] = {
        tabTitle = "TOURNAMENT_CREATE_PREFAB_TAB2",
    },
    [2] = {
        tabTitle = "TOURNAMENT_CREATE_PREFAB_TAB3"
    },
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.friendRoomModel      = GameModules.ModelMgr:GetModel(EModelType.FriendRoom)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.primaryPage          = PrimaryPage.new(uiElemsBinder.page2,self)
    self.advancedPage         = AdvancedPage.new(uiElemsBinder.page3,self)
    self.select_page_idx      = 1
    self.tab_list_view        = SimpleListView.new(uiElemsBinder.tabCt, uiElemsBinder.tabItem, self.OnInitTabItem, self.OnUpdateTabItem, self)
    self.ok_call_back         = nil
    self.enter_rules          = nil
    self.is_disable           = false
    self.timerTable           = nil
    self.room_id              = nil
    self.is_change_rule       = false
    self.disable_edit         = false
    self.room_info            = nil
    self.enter_set_str        = ""
end

function M:OnShow(room_info,is_change_rule,room_id,disable_edit)
    --刷新tabs
    self.timerTable = TimerTable.new()
    self.room_info = room_info
    self.is_change_rule = is_change_rule
    self.disable_edit = disable_edit
    self.room_id = room_id
    local uiElemsBinder = self.uiElemsBinder
    self.tab_list_view:UpdateListData(menu_configs)
    self:ChangePage(self.select_page_idx)

    if room_info then
        --先设置mode
        self.primaryPage:SetPlayerCount(room_info.playerCount)
        self.advancedPage:SetPlayerCount(room_info.playerCount)
        self.primaryPage:SetMode(room_info.GameMode)
        self.advancedPage:SetMode(room_info.GameMode)
        self.primaryPage:SetSettings(room_info)
        self.advancedPage:SetSettings(room_info)
    else
        self.friendRoomModel:getFriendMatchRule()
    end

    --修改规则
    if self.is_change_rule then
        uiElemsBinder.ok_txt.text = i18NStr.TOURNAMENT_BUILD_MODIFY
        uiElemsBinder.title_txt.text = i18NStr.FRIEND_ROOM_CHANGE_RULE
        self.primaryPage:SetChangeRule(true,room_info.GameMode)
        self.enter_set_str = self:GetSettingStr()
    else
        uiElemsBinder.ok_txt.text = i18NStr.TOURNAMENT_CREATE_OK
        uiElemsBinder.title_txt.text = i18NStr.FRIEND_ROOM_CREATE_TITLE
    end

    --禁止编辑
    if self.disable_edit then
        self.primaryPage:SetDisable(true)
        self.advancedPage:SetDisable(true)
        uiElemsBinder.okBtn:SetActive(false)
        uiElemsBinder.resetBtn:SetActive(false)
    else
        self.primaryPage:SetDisable(false)
        if room_info.type == 4 then --段位战规则
            self.advancedPage:SetDisable(true)
            self.advancedPage:SetPlaySetDisable(false)
        else
            self.advancedPage:SetDisable(false)
        end
    end

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.createTipsBtn, self.OnClickCreateTips)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOK)
    UITools.AddSelfClickHandle(self, uiElemsBinder.resetBtn, self.OnClickReset)
    UITools.AddSelfClickHandle(self, uiElemsBinder.eventMask, self.OnClickClose)
    Event.AddSelfListener(self, InternalEvt.createFriendMatch, self.OnCreateFriendMatch)
    Event.AddSelfListener(self,NetEvt.cmd_friend_match_action,self.OnFriendMatchAction)
    Event.AddSelfListener(self,InternalEvt.getFriendMatchRule,self.OnGetFriendMatchRule)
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

function M:OnClickOK()

    local rule = {}
    local pass = self.primaryPage:GetSettings(rule)
    if not pass then
        return
    end

    pass = self.advancedPage:GetSettings(rule)
    if not pass then
        return
    end

    -- --设置
    if self.is_change_rule and self.room_id then
        --改规则
        self.friendRoomModel:friendPlayerAction(self.room_id,FMAction.ChangeRule,nil,rule)
    else
        self.friendRoomModel:createFriendMatch(rule)
    end
end

--设置转字符串
function M:GetSettingStr()
    local rule = {}
    self.primaryPage:GetSettings(rule)
    self.advancedPage:GetSettings(rule)
    return TableUtil.ToStr(rule)
end

function M:OnClickReset()

    local cur_play = self.primaryPage:GetCurPlayerCount()
    local cur_mode = self.primaryPage:GetCurMode()
    local rule = self.friendRoomModel:ResetRule(cur_play,cur_mode)
    if rule == nil then
        return
    end
    self.primaryPage:SetSettings(rule)
    self.advancedPage:SetSettings(rule)
    
    if rule.type == 5 then
        --自定义
        self.advancedPage:SetDisable(false)
    else
        self.advancedPage:SetDisable(true)
    end
end

function M:OnCloseSelf(go,refresh)
    self.timerTable:Append(function()
        self.uiElemsBinder.animator:Play("close_common")
        self:DelayClose(GameParam.NormalPopDelayTime)
    end,0,1)

    if refresh and self.is_reset then
        self.friendRoomModel:getFriendMatchRule()
    end
end

function M:OnCreateFriendMatch(room_id, req_data)
    self.friendRoomModel:enterFriendMatch(room_id)
    CommonHelper.ShowTips(i18NStr.ROOM_CREATE_SUCCESS)
    self:OnCloseSelf()
end

function M:OnFriendMatchAction(data)
    if data and data.action == FMAction.ChangeRule then
        CommonHelper.ShowTips(i18NStr.ROOM_RULE_CHANGE_SUCCESS)
        self:OnCloseSelf()
    end
end

function M:OnGetFriendMatchRule(rules,req_data)
    local rule = self.friendRoomModel:GetLastCreateRule()
    if rule == nil then
        return
    end
    --local cur_play = rule.playerCount
    --if cur_play == EnumDefine.PlayerCount.Two then
    --    rule.GameMode = EnumDefine.GameModeType.QingYiSeTrial
    --end
    self.primaryPage:SetPlayerCount(rule.playerCount)
    self.advancedPage:SetPlayerCount(rule.playerCount)
    self.primaryPage:SetMode(rule.GameMode)
    self.advancedPage:SetMode(rule.GameMode)
    self.primaryPage:SetSettings(rule)
    self.advancedPage:SetSettings(rule)
end

function M:OnClickCreateTips()
    CommonHelper.ShowNormalTips(i18NStr.FREND_ROOM_CREATE_TIP)
end

function M:OnClickClose()
    if self.is_change_rule then
        local str = self:GetSettingStr()
        if str ~= self.enter_set_str then
            local str = i18NStr.FREND_ROOM_CHANGE_RULE_TIPS
            CommonHelper.ShowConfirm(str,function ()
                self.uiElemsBinder.animator:Play("close_common")
                self:DelayClose(GameParam.NormalPopDelayTime)
            end)
            return
        end
    end
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.reset_txt.text = i18NStr.BUILD_MANAGE_PREFAB_NAME_4
end

return M
