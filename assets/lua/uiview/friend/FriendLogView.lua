--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/5/23 10:53:58
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)
local rank_to_icon = {
    "log_mingci_1",
    "log_mingci_2",
    "log_mingci_3",
    "log_mingci_4"
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.friendModel = GameModules.ModelMgr:GetModel(EModelType.Friend)
    self.replayModel  = GameModules.ModelMgr:GetModel(EModelType.Replay)
    self.log_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.logItem, self.OnInitLogItem,self.OnUpdateLogItem, self)
    self.friend_data = nil
    self.friend_id = nil 
end

function M:OnShow(friend_data)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animator:Update(0)
    self.friend_data = friend_data or {}
    self.friend_id = self.friend_data.userID
    local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,friend_data)
    local name = string.format("<color=#FF8B7C>%s</color>",show_nick_name)
    uiElemsBinder.winTitle.text = string.format(i18NStr.FR_MATCHES_TITLE,name)
    self:OnFriendLogList()
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.eventMask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.getRoomData, self.OnGetRoomData)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

--界面销毁
function M:OnDestroy()
end

function M:OnClose()
end

function M:OnClickClose()

    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnInitLogItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.watchBtn, self.OnClickWatch, item_info)
end

function M:OnUpdateLogItem(item_info, data, data_idx)
    local ele = item_info.elemsBinder
    local rank,score = self:GetFriendRankAndScore(data)
    ele.rank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("LogNew", rank_to_icon[rank])
    local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,self.friend_data)
    local title_str = csharp.Util.GetLimitText( ele.name, show_nick_name, 224, "...")
    ele.name.text = title_str
    ele.score.text = score
    ele.gameName.text = CommonHelper.GetGameName(data)
    ele.time.text = DateUtil.FormatServerTime(data.endTime)
    ele.watchName.text = i18NStr.LOG_CHECK_BTN
end

function M:GetFriendRankAndScore(data)
    local rank = 4
    local score = 0
    for idx, player_data in ipairs(data.players) do
        if player_data.userId == self.friend_id then
            rank = idx
            score = player_data.points
            break
        end
    end
    return rank,score
end

function M:OnClickWatch(go,item_info)
    local data = item_info.data
    if data then
        self.replayModel:getRoomData(false, self:GetPaiPuID(item_info.data))
        self.replayModel:SetViewPaiPuData(item_info.data)
    end
end

function M:GetPaiPuID(data)
    if data.paiPuId == nil or data.paiPuId == "" then
        return data.paiPuNotId
    end
    return data.paiPuId
end

function M:OnGetRoomData(data, req_data)
    local replayModel = self.replayModel
    if req_data.isObserve then
        --观战
        logError("OnGetRoomData req_data = %s", TableUtil.ToString(req_data))
    else
        --牌谱
        replayModel:SetIsWatching(false)
        local cur_room_data = replayModel:GetCurRoomData()
        cur_room_data.options.viewDef = UIViewDef.Friend
        GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom, false, cur_room_data.options,self.friend_id)
    end
end

function M:OnFriendLogList(data,req_data)
    if self.friend_id == nil then
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    local log_datas = self.friendModel:GetFriendLogList(self.friend_id) or {}
    self.log_list_view:UpdateListData(log_datas)
    uiElemsBinder.empty:SetActive(#log_datas <= 0)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.emptyTxt.text = i18NStr.FR_MATCHES_NULL
end

return M
