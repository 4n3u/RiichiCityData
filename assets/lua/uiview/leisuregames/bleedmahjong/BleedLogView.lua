--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/5/29 14:47:37
    Comment     : 流血麻将玩法
]]
local UIViewBase     = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M              = class(UIViewBase)

local ZiMoColor  = Color.New(74 / 255, 223 / 255, 148 / 255, 1)
local ChongColor = Color.New(181 / 255, 101 / 255, 239 / 255, 1)
local RongColor  = Color.New(233 / 255, 90 / 255, 156 / 255, 1)
local LiuJuColor = Color.New(132 / 255, 146 / 255, 222 / 255, 1)

function M:OnInit(viewGo)
    local uiElemsBinder  = self.uiElemsBinder
    self.normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    self.info_list_view  = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitInfoItem, self.OnUpdateInfoItem, self)
    self.room_enter_data = nil
    self.game_start_data = nil
    self.my_user_id      = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.log_data        = {}
end

function M:OnShow(room_enter_data,game_start_data)
    self.room_enter_data = room_enter_data
    self.game_start_data = game_start_data
    self:OnBleedHuUpdateState()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    Event.AddSelfListener(self, InternalEvt.on_enter_room, self.OnEnterRoom)
    Event.AddSelfListener(self, InternalEvt.on_game_start, self.OnGameStart)
    Event.AddSelfListener(self,InternalEvt.on_bleed_hu_update_state,self.OnBleedHuUpdateState)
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
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.animator then
        uiElemsBinder.animator:Play("DirectiveLog_Close")
        self:DelayClose(0.25)
    end
end

function M:OnInitInfoItem(item_info)
    local elemsBinder = item_info.elemsBinder

end

function M:OnUpdateInfoItem(item_info, data, data_idx)

    local elemsBinder = item_info.elemsBinder
    if data.header then
        elemsBinder.header:SetActive(true)
        elemsBinder.tag:SetActive(false)
        elemsBinder.infoLayout:SetActive(false)
        elemsBinder.gameName.text = data.title
        elemsBinder.leftBtn:SetActive(false)
        elemsBinder.rightBtn:SetActive(false)
    else
        elemsBinder.header:SetActive(false)
        elemsBinder.tag:SetActive(true)
        elemsBinder.infoLayout:SetActive(true)
        elemsBinder.singleResName.text = ""
        elemsBinder.tagName.text = string.format(i18NStr.Fury_Waves_Result_Log_Text_1,data_idx - 1)
        if data.hu_type == 1 then
            --自摸
            for k,go in pairs(elemsBinder.list or {}) do
                if k == 1 then
                    go:SetActive(true)
                    local ele = CommonHelper.GetUIElemBinder(go)
                    ele.resultName.text = ""
                    local hu_user = data.users[1]
                    ele.name.text = self:GetNickName(hu_user.user_id)
                    ele.point.text = string.format("+%s",hu_user.point) 
                else
                    go:SetActive(false)
                end
            end

            elemsBinder.singleResName.text = i18NStr.GAME_END_TYPE_NAME_1
            elemsBinder.singleResName2.text = ""
            elemsBinder.singleResName.color = ZiMoColor
        elseif data.hu_type == 0 then
            --荣和
            for k,go in pairs(elemsBinder.list or {}) do
                go:SetActive(false)
            end
            
            for k,v in pairs(data.users or {}) do
                local go = elemsBinder.list[k]
                go:SetActive(true)
                local ele = CommonHelper.GetUIElemBinder(go)
                if v.win then
                    ele.resultName.text = ""
                    ele.name.text = self:GetNickName(v.user_id)
                    ele.point.text = string.format("+%s",v.point) 
                else
                    ele.resultName.text = i18NStr.GAME_END_TYPE_NAME_CHONG
                    ele.resultName.color = ChongColor
                    ele.name.text = self:GetNickName(v.user_id)
     
                    if v.point == 0 then
                        ele.point.text = "-0"
                    else
                        ele.point.text = v.point      
                    end
                end
            end
            elemsBinder.singleResName.text = ""
            elemsBinder.singleResName2.text = i18NStr.GAME_END_TYPE_NAME_0
            elemsBinder.singleResName2.color = RongColor
        else
            --流局
            for k,go in pairs(elemsBinder.list or {}) do
                go:SetActive(false)
            end
            for k,v in pairs(data.users or {}) do
                local go = elemsBinder.list[k]
                go:SetActive(true)
                local ele = CommonHelper.GetUIElemBinder(go)
                ele.resultName.text = ""
                ele.name.text = self:GetNickName(v.user_id)
                ele.point.text = v.point
            end
            elemsBinder.singleResName2.text = ""
            elemsBinder.singleResName.text = i18NStr.GAME_END_TYPE_NAME_7
            elemsBinder.singleResName.color = LiuJuColor
        end
    end
end

function M:GetNickName(user_id)
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local player_data = game:GetPlayerData(user_id)
    return player_data.user.nickname
end

--断线重连再进来
function M:OnEnterRoom()
    if self.hand_record_num == self.max_record_num then
        self.normalGameModel:ReqCommandGameEventLog(self.max_record_num)
    end
end

function M:OnGameStart(game_start_data)
    if game_start_data then
        self.game_start_data = game_start_data
    end
end

--胡牌记录刷新
function M:OnBleedHuUpdateState(pos_idx,hu_list)
    local lookPlayer = self:GetLookPlayer()
    if lookPlayer == nil then
        return
    end
    local hu_list = lookPlayer:GetBleedHuData()
    if hu_list == nil then
        return
    end
    local copy_List = TableUtil.CloneTable(hu_list)
    -- 叠加一次开局信息
    local game_start_data = self.game_start_data
    local roundIdx = GameHelper.GetRoundIdx(game_start_data.quan_feng, game_start_data.chang_ci)
    local name_1 = i18NStr["REPLAY_VIEW_GAME_IDX_"..roundIdx]
    local name_2 = string.format("%s %s", game_start_data.ben_chang_num, i18NStr.GAME_COMMON_BENCHANG)
    local title  = string.format("%s",name_1)
    local header_data = {header = true, title =  title}
    table.insert(copy_List,1,header_data)
    self.info_list_view:UpdateListData(copy_List)
    self.info_list_view:ScrollTo(#copy_List)
end

function M:GetLookPlayer()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local lockCamera = game:GetLockCamera()
    local uiCamera = self.uiCamera
    local lookPlayer = game.gameTable:GetLookPlayer()
    return lookPlayer
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.Fury_Waves_Match_Log_Title
end

return M
