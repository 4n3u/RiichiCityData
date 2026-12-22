--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/2/20 11:33:09
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIListView = require "UIView/Common/UIListView"
local SimpleListView = require "UIView.Common.SimpleListView"

local M = class(UIViewBase)

local tab_clolors = {
    Color.New(255/255, 255/255, 255/255, 1),
    Color.New(209/255, 225/255, 246/255, 1),
}

local CDTime = 5

local poster_cfg = {

}

--分类
local nav_list_cfg = {
    [1] = {
        name = "AVATAR_TAB_0",
        param = 0,
    },
    [2] = {
        name = "TOURNAMENT_CREATE_ROUND_2",
        param = 1,
    },
    [3] = {
        name = "TOURNAMENT_CREATE_ROUND_1",
        param = 2,
    },
    [4] = {
        name = "TOURNAMENT_CREATE_ROUND_3",
        param = 3,
    },
}

local nav_list_cfg2 = {
    [1] = {
        name = "AVATAR_TAB_0",
        param = 0,
    },
}

local round_2_cfg = {
    [1] = { --东风
        name = "friendroom2_pop_enter_east",
        bg = "friendroom2_pop_east_di"
    },
    [2] = { --半庄
        name = "friendroom2_pop_enter_hanchan",
        bg = "friendroom2_pop_hanchan_di"
    },
    [3] = { --一局
       name = "friendroom2_pop_enter_1Round",
       bg = "friendroom2_pop_1round_di"
    },
    [100] = { --清一色
        name = "friendroom2_pop_enter_Challenge",
        bg = "friendroom2_pop_Challenge_di"
    }
}

--idx对应的角色数量
local idx_2_player_count = {
    [1] = 4,
    [2] = 3,
    [3] = 2
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.navBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.navRoot)
    self.friendRoomModel = GameModules.ModelMgr:GetModel(EModelType.FriendRoom)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.player_tabs = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.public_list_view = UIListView.new(uiElemsBinder.publicListView, self.OnInitPublicItem,self.OnUpdatePublicItem, self)
    self.nav_list_view = SimpleListView.new(self.navBinder.layout, self.navBinder.item, self.OnInitNavItem, self.OnUpdateNavItem, self)
    self.cur_select_idx = 0
    self.timerTable = nil
    self.count_down_timer = nil
    self.nav_select_cache = {
        [4] = {idx = 1,name = nav_list_cfg[1].name },
        [3] = {idx = 1,name = nav_list_cfg[1].name},
        [2] = {idx = 1,name = nav_list_cfg[1].name}
    }
    self.refresh_aim_count = 0
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    CommonHelper.GameFlowLog("friendly_match_public_list_open")
    self:OnTabChange(1)
    self.nav_list_view:UpdateListData(nav_list_cfg)
    local last_time = self.friendRoomModel:GetLastRefreshTime()
    if last_time > Time.realtimeSinceStartup then
        local less_time = last_time - Time.realtimeSinceStartup
        self:RefreshCD(CDTime - less_time)
    else
        self.friendRoomModel:SetLastRefreshTime(0)
    end
    self.navBinder.navHeaderTxt.text = i18NStr.AVATAR_TAB_0
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfButtonClick(self,uiElemsBinder.fasterJoinBtn,self.OnClickFasterJoin)
    UITools.AddSelfClickHandle(self,uiElemsBinder.refreshBtn,self.OnClickRefresh)
    UITools.AddSelfClickHandle(self,uiElemsBinder.refreshBtnGray,self.OnClickRefreshGray)
    
    local navBinder = self.navBinder
    UITools.AddSelfClickHandle(self,navBinder.navEventMask,self.OnClickNavMask)
    UITools.AddSelfClickHandle(self,navBinder.go,self.OnClickNav)

    Event.AddSelfListener(self,InternalEvt.readPublicRoom,self.OnReadPublicRoom)
    Event.AddSelfListener(self,InternalEvt.readPublicRoomInfo,self.OnReadPublicRoomInfo)
    Event.AddSelfListener(self,InternalEvt.joinPublicRoom,self.OnJoinPublicRoom)
    Event.AddSelfListener(self,InternalEvt.getFriendMatchInfo,self.OnGetFriendMatchInfo)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopCountDownTimer()
end

function M:StopCountDownTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end

end
--界面销毁
function M:OnDestroy()

end

function M:OnTabChange(idx,pre_idx)
    if self.cur_select_idx == idx then
        return
    end
    self.cur_select_idx = idx
    CommonHelper.GameFlowLog("friendly_match_public_first_label",idx_2_player_count[self.cur_select_idx])
    --请求数据
    local play_count = idx_2_player_count[self.cur_select_idx]
    local nav_id = self.nav_select_cache[play_count].idx
    local round = nav_list_cfg[nav_id].param
    self.friendRoomModel:readPublicRoom(play_count,round)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickFasterJoin()

    local play_count = idx_2_player_count[self.cur_select_idx]
    local nav_id = self.nav_select_cache[play_count].idx
    local round = nav_list_cfg[nav_id].param
    self.friendRoomModel:joinPublicRoom(play_count,round)
end

function M:OnClickRefresh()
    local play_count = idx_2_player_count[self.cur_select_idx]
    local nav_id = self.nav_select_cache[play_count].idx
    local round = nav_list_cfg[nav_id].param
 
    self.friendRoomModel:readPublicRoom(play_count,round)
    self.friendRoomModel:SetLastRefreshTime(Time.realtimeSinceStartup + CDTime)
    self:RefreshCD(0)
end

function M:RefreshCD(time)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.refreshBtn:SetActive(false)
    uiElemsBinder.refreshBtnGray:SetActive(true)
    local now = Time.realtimeSinceStartup
    self:StopCountDownTimer()

    self.count_down_timer = self.timerTable:Append(function()
        local precent =  (Time.realtimeSinceStartup - now + time) / CDTime
        if uiElemsBinder.refreshFill then
            uiElemsBinder.refreshFill.fillAmount = precent
        end
        if precent >= 1 then
            uiElemsBinder.refreshBtn:SetActive(true)
            uiElemsBinder.refreshBtnGray:SetActive(false)
            self.friendRoomModel:SetLastRefreshTime(0)
            self:StopCountDownTimer()
        end
    end,0,-1)
end

function M:StopCD()


end

function M:OnClickRefreshGray()
    CommonHelper.ShowTips(i18NStr.WATCH_VIEW_BUTTON_REFRESH_ERROR)
end

function M:OnClickNav()
    local navBinder = self.navBinder
    navBinder.navDropDownList:SetActive(true)
    navBinder.arrow:SetActive(false)
    navBinder.arrow_up:SetActive(true)
end

function M:OnClickNavMask()
    local navBinder = self.navBinder
    navBinder.navDropDownList:SetActive(false)
    navBinder.arrow:SetActive(true)
    navBinder.arrow_up:SetActive(false)
end

function M:OnInitPublicItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    local leftBinder = CommonHelper.GetUIElemBinder(elemsBinder.leftNode)
    local rightBinder = CommonHelper.GetUIElemBinder(elemsBinder.rightNode)
    item_info.elemsBinder = elemsBinder
    item_info.leftBinder = leftBinder
    item_info.rightBinder = rightBinder
    UITools.AddSelfButtonClick(self, leftBinder.enterBtn, self.OnClickEnter, item_info,1)
    UITools.AddSelfButtonClick(self, rightBinder.enterBtn, self.OnClickEnter, item_info,2)
    UITools.AddSelfClickHandle(self, leftBinder.bg.gameObject, self.OnClickRule, item_info,1)
    UITools.AddSelfClickHandle(self, rightBinder.bg.gameObject, self.OnClickRule, item_info,2)
    return item_info
end

function M:OnUpdatePublicItem(item_info, data, data_idx)
    local leftBinder = item_info.leftBinder
    local rightBinder = item_info.rightBinder
    self:RefreshDisplay(leftBinder,data[1],data_idx,1)
    self:RefreshDisplay(rightBinder,data[2],data_idx,2)
end

function M:OnInitNavItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, elemsBinder.item)
    UITools.AddSelfClickHandle(self, elemsBinder.item, self.OnClickNavItem, item_info)
end

function M:OnUpdateNavItem(item_info, data)
    local data_idx = item_info.data_idx
    local data = item_info.data
    local elemsBinder = item_info.elemsBinder
    local player_count = idx_2_player_count[self.cur_select_idx]
    local is_select = data_idx == self.nav_select_cache[player_count].idx
    elemsBinder.select:SetActive(is_select)
    elemsBinder.name.text = i18NStr[data.name]
end

function M:OnClickNavItem(go,item_info)

    local data_idx = item_info.data_idx
    local data = item_info.data
    local navBinder = self.navBinder
    local play_count = idx_2_player_count[self.cur_select_idx]
    local c_data = self.nav_select_cache[play_count] 
    if c_data and c_data.idx == data_idx then
        self:OnClickNavMask()
        return
    end
    self.nav_select_cache[play_count] = {idx = data_idx,name = data.name}
    self.nav_list_view:ReloadDatas()
    navBinder.navHeaderTxt.text = i18NStr[data.name]
    self:OnClickNavMask()
    local send_id = self:GetSendParams(data.param)
    CommonHelper.GameFlowLog("friendly_match_public_filter",idx_2_player_count[self.cur_select_idx],send_id)
    local play_count = idx_2_player_count[self.cur_select_idx]
    local round = nav_list_cfg[data_idx].param
    self.friendRoomModel:readPublicRoom(play_count,round)
end

function M:GetSendParams(param)

    local send_id = 1
    if param == 0 then
        send_id = 1
    elseif param == 1 then
        send_id = 2
    elseif param == 2 then
        send_id = 3
    elseif param == 3 then
        send_id = 4
    end
    return send_id
end

function M:RefreshDisplay(elemBinder,data,data_idx,idx)
    if elemBinder == nil or data == nil then
        elemBinder.go:SetActive(false)
        return
    end
    local is_full = data.roomPlayerCount >= data.playerCount 
    local state = is_full and EnumDefine.ButtonState.Gray or EnumDefine.ButtonState.Normal 
    elemBinder.go:SetActive(true)
    elemBinder.roomMasterName.text = data.ownerName
    if is_full then
        elemBinder.playerCount.text = string.format("<color=#FFACE1>%s/%s</color>",data.roomPlayerCount,data.playerCount)
    else
        elemBinder.playerCount.text = string.format("<color=#FFACE1>%s</color>/%s",data.roomPlayerCount,data.playerCount)
    end
    
    elemBinder.geMu:SetActive(data.IsGeMu)
    elemBinder.zhuYi:SetActive(data.isLuck)
    elemBinder.shaoJi:SetActive(data.isShaoJi)
    elemBinder.enterBtn:SetState(state)
    elemBinder.enterTxt.text = i18NStr.TOURNAMENT_VIEW_BTN_ENTER
    
    local cfg = nil
    if data.playerCount == EnumDefine.PlayerCount.Two then
        cfg = round_2_cfg[100]
    else
        cfg = round_2_cfg[data.round]
    end
    if cfg then
        local spr = LocalizationUtil.GetLanSprite(cfg.name, "FriendRoomPublic", self.uiResLoaderCmptCache)
        elemBinder.gameName.sprite = spr
        elemBinder.gameName:SetNativeSize()
        elemBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("FriendRoomPublic",cfg.bg)
    end
    if self.refresh_aim_count > 0 then
        elemBinder.animator:Update(-0.2 * data_idx - idx* 0.2)
        elemBinder.animator:Play("")
        elemBinder.animator:Play("ACTP_TaskItem")
        self.refresh_aim_count = self.refresh_aim_count - 1
    end

end

function M:OnClickEnter(go,item_info,idx)

    local data = item_info.data
    local aim_data = data[idx]
    if aim_data then 
        local cfg = nil
        if data.playerCount == EnumDefine.PlayerCount.Two then
            CommonHelper.GameFlowLog("friendly_match_public_enter",idx_2_player_count[self.cur_select_idx],4)
        else
            CommonHelper.GameFlowLog("friendly_match_public_enter",idx_2_player_count[self.cur_select_idx],aim_data.round)
        end
      
        self.friendRoomModel:enterFriendMatch(aim_data.roomNum)
        self.friendRoomModel:readPublicRoomInfo(aim_data.Id)
    end 
end

function M:OnClickRule(go,item_info,idx)
    local data = item_info.data
    local aim_data = data[idx]
    if aim_data then 
        self.friendRoomModel:getFriendMatchInfo(aim_data.Id)
    end
end

function M:OnReadPublicRoom(data,req_data)
    local p_datas = self.friendRoomModel:GetPublicDatas()
    p_datas = p_datas or {}
    local uiElemsBinder = self.uiElemsBinder
    local navBinder = self.navBinder
    local state = #p_datas <= 0 and EnumDefine.ButtonState.Gray or EnumDefine.ButtonState.Normal
    self.refresh_aim_count = math.min(#p_datas * 2,10)
    self.public_list_view:UpdateListData(p_datas)
    uiElemsBinder.emptyNode:SetActive(#p_datas <= 0)
    if uiElemsBinder.scrollbarVertical then
        uiElemsBinder.scrollbarVertical:SetActive(#p_datas > 0)
    end
    uiElemsBinder.fasterJoinBtn:SetState(state)

    if req_data.playerCount then
        if req_data.playerCount == EnumDefine.PlayerCount.Two then
            self.nav_list_view:UpdateListData(nav_list_cfg2)
            local name = self.nav_select_cache[req_data.playerCount].name
            navBinder.navHeaderTxt.text = i18NStr[name]
        else
            self.nav_list_view:UpdateListData(nav_list_cfg)
            local name = self.nav_select_cache[req_data.playerCount].name
            navBinder.navHeaderTxt.text = i18NStr[name]
        end
    end
end

function M:OnReadPublicRoomInfo(data,req_data)
    self.public_list_view:ReloadDatas()
end

function M:OnJoinPublicRoom(data,req_data)
    if data then
        UIHelper.ShowView(UIViewDef.FriendRoomReady,nil,data)
        self:OnClickClose()
    end
end

function M:OnGetFriendMatchInfo(data,req_data)
    self.timerTable:Append(function()
        local rule = data.rule
        if rule then
            UIHelper.ShowView(UIViewDef.FriendRoomCreate,rule,true,data.Id,true)
        end
    end,0,1)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder,self.uiResLoaderCmptCache)
    uiElemsBinder.fasterJoinTxt.text = i18NStr.FRIEND_ROOM_PUBLIC_QUICN_JOIN
    uiElemsBinder.emptyTxt.text = i18NStr.FRIEND_ROOM_PUBLIC_NULL
    local names  = {
        i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_4,
        i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_3,
        i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_2
    }
    self.player_tabs:UpdateName(names)
end

return M
