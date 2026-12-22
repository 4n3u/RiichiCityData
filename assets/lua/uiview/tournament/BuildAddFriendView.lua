--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/9/1 16:18:22
    Comment: 自建赛 邀请好友
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.role_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.userItem, self.OnInitUserItem, self.OnUpdateUserItem, self)
end

function M:OnShow(idx)
    self.matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.idx = idx
    --self.timerTable = TimerTable.new()
    self.select_user_dic = {}
    local friendModel = GameModules.ModelMgr:GetModel(EModelType.Friend)
    self.friendModel = friendModel
    friendModel:friendList()
    self:OnFriendList()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.okBtn, self.OnClickOk)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)

    Event.AddSelfListener(self, NetEvt.manageSelfUser, self.OnManageSelfUser)
    Event.AddSelfListener(self, InternalEvt.friendList, self.OnFriendList)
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
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    local id_list = {}
    for user_id, is_select in pairs(self.select_user_dic) do
        if is_select then
            table.insert(id_list, user_id)
        end
    end
    if #id_list <= 0 then
        --self.uiElemsBinder.errorTips:SetActive(true)
        CommonHelper.ShowTips(i18NStr.BUILD_ADD_FRIEND_ERROR_TIPS)
        return
    end
    self.matchModel:manageSelfUser(self.idx, cur_enter_build_data.matchID, false, id_list, true)
end

function M:OnClickUserItem(go, item_info)
    local is_select = self.select_user_dic[item_info.data.userID]
    is_select = not is_select
    self.select_user_dic[item_info.data.userID] = is_select
    item_info.elemsBinder.select:SetActive(is_select)
    --隐藏错误提示
    --self.uiElemsBinder.errorTips:SetActive(false)
end

function M:OnInitUserItem(item_info)
    UITools.AddSelfButtonClick(self, item_info.elemsBinder.userItem, self.OnClickUserItem, item_info)
end

function M:OnUpdateUserItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.roleName.text = data.nickname
    elemsBinder.select:SetActive(false)

    local iconPath
    if data.isInvited then
        iconPath = "center_item1_playerspanel_item_1"
    else
        iconPath = "center_item1_playerspanel_item_2"
    end
    elemsBinder.roleIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentBuildCommon", iconPath)
    elemsBinder.roleIcon:SetNativeSize()
end

function M:OnManageSelfUser(data, req_data)
    self:Close()
end

function M:OnFriendList(data, req_data)
    local friend_data = self.friendModel:GetFriendData()
    if friend_data == nil then
        return 
    end
    local friend_list = friend_data.friendList or {}
    local PlayGameState = EnumDefine.PlayGameState
    --排序 空闲->游戏中->离线时间
    table.sort(friend_list,function(a,b)
        local state_a = a.currentStatus
        local state_b = b.currentStatus
        if state_a == PlayGameState.Leisure then
            if state_b == PlayGameState.OffLine then
                return true
            elseif state_b == PlayGameState.Playing then
                return true
            elseif state_b == PlayGameState.Leisure then
                if a.createTime > b.createTime then
                    return false
                elseif a.createTime < b.createTime then
                    return true
                else
                    return a.userID > b.userID
                end
            end
        elseif state_a == PlayGameState.Playing then
            if state_b == PlayGameState.OffLine then
                return true
            elseif state_b == PlayGameState.Playing then
                return a.statusTime < b.statusTime
            elseif state_b == PlayGameState.Leisure then
                return false
            end
        elseif state_a == PlayGameState.OffLine then
            if state_b == PlayGameState.OffLine then
                return a.statusTime < b.statusTime
            elseif state_b == PlayGameState.Playing then
                return false
            elseif state_b == PlayGameState.Leisure then
                return false
            end
        end
    end)

    self.role_list_view:UpdateListData(friend_list)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
