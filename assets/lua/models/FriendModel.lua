--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/7/6 18:26:42
    Comment: 
]]
---@class FriendModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
InternalEvt.friendShowRed = "friendShowRed"
InternalEvt.refresh_friend_enter_redpoint = "refresh_friend_red_point"
InternalEvt.findFriendApply = "findFriendApply"
InternalEvt.findFriend = "findFriend"
InternalEvt.friendList = "friendList"
InternalEvt.delFriend = "delFriend"
InternalEvt.addBlacklistFriend = "addBlacklistFriend"
InternalEvt.friendApplyList = "friendApplyList"
InternalEvt.operateFriendApply = "operateFriendApply"
InternalEvt.latestGame = "latestGame"
InternalEvt.friendApply = "friendApply"
InternalEvt.friendBlacklistList = "friendBlacklistList"
InternalEvt.delFriendBlacklist = "delFriendBlacklist"
InternalEvt.inviteFriend = "inviteFriend"
InternalEvt.inviteAccept = "inviteAccept"
InternalEvt.addFriendRemark = "addFriendRemark"
InternalEvt.updateFriendList = "updateFriendList"
InternalEvt.friendLogList = "friendLogList"
local _instance
--初始化
function M:Init()
    _instance = self
    -----------------------
    self.friend_data = nil
    self.recently_data = nil
    self.black_data = nil
    self.find_data = {}
    self.req_data = nil
    self.apply_find_data = nil
    self.invite_list = {} --缓存的邀请列表
    self.show_enter_redpoint = false
    self.show_apply_redpoint = false
    self.is_to_watching = false
    self.friend_log_list = {}
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:IsMyFriend(user_id)

    if self.friend_data == nil then
        log("the friend_data is nil ,has not send request")
        return nil
    end
    local friend_list = self.friend_data.friendList or {}
    for k,v in pairs(friend_list) do
        if v and v.userID == user_id then
            return true
        end
    end
    return false
end

function M:IsInBlackList(user_id)

    if self.black_data == nil then
        log("the black_data is nil ,has not send request")
        return nil
    end
    local black_list = self.friend_data.friendList or {}
    for k,v in pairs(black_list) do
        if v and v.userID == user_id then
            return true
        end
    end
    return false
end


function M:GetReqData()

    return self.req_data
end

function M:GetRecentlyData()

    return self.recently_data
end

function M:GetBlackData()

    return self.black_data
end

function M:GetFriendData()
    return self.friend_data
end

function M:GetFindData(find_type)

    if find_type == nil or self.find_data == nil then
        return nil
    end
    return self.find_data[find_type]
end

function M:GetApplyFindData()

    return self.apply_find_data
end

function M:SomeOneInviteNotice(data)
    ---@type OVModel
    local ovModel = GameModules.ModelMgr:GetModel(EModelType.OVModel)
    if ovModel:IsPlayingGame() then
        return
    end

    table.insert(self.invite_list,data)
    UIHelper.ShowView(UIViewDef.FriendInviteNotice)
end

function M:PopInviteData()

    local item = self.invite_list[1]
    if item ~= nil then
        table.remove(self.invite_list,1)
    end
    return item
end

function M:CleanInviteList()
    self.invite_list = {}
end

function M:GetFriendEnterRedPoint()
    return self.show_enter_redpoint
end

function M:GetFriendApplyRedPoint()
    return self.show_apply_redpoint
end

function M:SetFriendEnterRedPoint(flag)
    self.show_enter_redpoint = flag
end

function M:SetFriendApplyRedPoint(flag)
    self.show_apply_redpoint = flag
end


function M:UpdateFriendShowGame(friend_id,showGameToFriend)

    local friend_data = self:GetFriendData()
    if friend_data == nil then
        return 
    end
    local friend_list = friend_data.friendList or {}
    for k,v in pairs(friend_list or {}) do
        if v.userID == friend_id then
            v.showGameToFriend = showGameToFriend
            break
        end
    end

    local find_data = self.find_data[1] or {}
    for k,v in pairs(find_data.friendList or {}) do
        if v.userID == friend_id then
            v.showGameToFriend = showGameToFriend
            break
        end
    end
end

function M:GetFriendLogList(friendID)

    return self.friend_log_list[friendID]
end

--region-----------------------------------------REQ----------------------------

function M:friendShowRed()
    local data = {}
    HttpUtil.MjGamePost("mixed_client/friendShowRed", data, RSP.friendShowRed, data)
end

function M:findFriend(content,findType)
    local data = {content = content,findType = findType}
    HttpUtil.MjGamePost("mixed_client/findFriend", data, RSP.findFriend, data)
end

function M:findFriendApply(content)
    local data = {content = content}
    HttpUtil.MjGamePost("mixed_client/findFriendApply", data, RSP.findFriendApply, data)
end

function M:friendList()
    local data = {}
    HttpUtil.MjGamePost("mixed_client/friendList", data, RSP.friendList, data)
end

function M:delFriend(friendID)
    local data = {friendID = friendID}
    HttpUtil.MjGamePost("mixed_client/delFriend", data, RSP.delFriend, data)
end

function M:addBlacklistFriend(friendID,menu_type)
    local data = {friendID = friendID}
    local data2 = {friendID = friendID,menu_type = menu_type}
    HttpUtil.MjGamePost("mixed_client/addBlacklistFriend", data, RSP.addBlacklistFriend, data2)
end

function M:friendApplyList()
    local data = {}
    HttpUtil.MjGamePost("mixed_client/friendApplyList", data, RSP.friendApplyList, data)
end

function M:operateFriendApply(friendID,isAgree)
    local data = {friendID = friendID,isAgree = isAgree}
    HttpUtil.MjGamePost("mixed_client/operateFriendApply", data, RSP.operateFriendApply, data)
end

function M:latestGame()
    local data = {}
    HttpUtil.MjGamePost("mixed_client/latestGame", data, RSP.latestGame, data)
end

function M:friendApply(friendID,menu_type,nickName)
    local name = string.format("<color=#FF8B7C>%s</color>",friendID)
    if nickName then
        name = string.format("<color=#FF8B7C>%s</color>",nickName)
    end
    local tip = string.format(i18NStr.FR_REQUEST_TIPS,name)
    CommonHelper.ShowConfirm(tip,function()
        local data = {friendID = friendID}
        local data2 = {friendID = friendID,menu_type = menu_type}
        HttpUtil.MjGamePost("mixed_client/friendApply", data, RSP.friendApply, data2)
        GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskActionServer.AddFriend);
    end)
end

function M:friendBlacklistList()
    local data = {}
    HttpUtil.MjGamePost("mixed_client/friendBlacklistList", data, RSP.friendBlacklistList, data)
end

function M:delFriendBlacklist(blackID)
    local data = {blackID = blackID}
    HttpUtil.MjGamePost("mixed_client/delFriendBlacklist", data, RSP.delFriendBlacklist, data)
end

function M:inviteFriend(friendID,roomNum,nickname,roleID,playerCount,stageType,gamePlay,round,gameMode,clubInvite)
    local data = {friendID = friendID,roomNum = roomNum,nickname = nickname,roleID = roleID,playerCount = playerCount,stageType = stageType,gamePlay = gamePlay,round = round, gameMode = gameMode,clubInvite = clubInvite}
    HttpUtil.MjGamePost("mixed_client/inviteFriend", data, RSP.inviteFriend, data)
end

--设置备注
function M:addFriendRemark(operateID,remark,remarkType)
    local data = {operateID = operateID,remark = remark,remarkType = remarkType}
    HttpUtil.MjGamePost("mixed_client/addFriendRemark", data, RSP.addFriendRemark, data)
end

function M:friendLogList(friendID,f_data)
    local data = {friendID = friendID}
    local data2 = {friendID = friendID,f_data = f_data}
    HttpUtil.MjGamePost("record/readPaiPuList", data, RSP.friendLogList, data2,true)
end

--endregion--------------------------------------REQ----------------------------


--region-----------------------------------------RSP----------------------------

function RSP.friendShowRed(ret_data,req_data)
    --红点返回
    Event.Brocast(InternalEvt.friendShowRed,ret_data.data,req_data)
end

function RSP.findFriend(ret_data,req_data)

    local find_type = req_data.findType
    if _instance.find_data == nil then
        _instance.find_data = {}
    end
    _instance.find_data[find_type] = {}
    _instance.find_data[find_type] = ret_data.data
    Event.Brocast(InternalEvt.findFriend,ret_data.data,req_data)
end

function RSP.findFriendApply(ret_data,req_data)

    _instance.apply_find_data = ret_data.data
    Event.Brocast(InternalEvt.findFriendApply,ret_data.data,req_data)
end

function RSP.friendList(ret_data,req_data)

    --记录收到的时间
    for k,data in pairs(ret_data.data.friendList or {}) do
        data.recv_time = Time.realtimeSinceStartup
    end
    _instance.friend_data= ret_data.data

    Event.Brocast(InternalEvt.friendList,ret_data.data,req_data)
end

function RSP.delFriend(ret_data,req_data)

    CommonHelper.ShowTips(i18NStr.FR_DEL_DONE)
    Event.Brocast(InternalEvt.friendList,ret_data.data,req_data)
    _instance:friendList()
end

function RSP.addBlacklistFriend(ret_data,req_data)

    CommonHelper.ShowTips(i18NStr.FR_BLACK_DONE)
    Event.Brocast(InternalEvt.addBlacklistFriend,ret_data.data,req_data)

    local menu_type = req_data.menu_type
    if menu_type == 2 then
        _instance:friendApplyList()
    elseif menu_type == 1 then
        _instance:friendList()
    end
    _instance:friendBlacklistList()
end

function RSP.friendApplyList(ret_data,req_data)

    _instance.req_data = ret_data.data
    Event.Brocast(InternalEvt.friendApplyList,ret_data.data,req_data)
end

function RSP.operateFriendApply(ret_data,req_data)

    if req_data.isAgree then
        CommonHelper.ShowTips(i18NStr.FR_ADD_SUCCESS)
    else
        CommonHelper.ShowTips(i18NStr.FR_REJECT)
    end
    Event.Brocast(InternalEvt.operateFriendApply,ret_data.data,req_data)
    _instance:friendApplyList()
end

function RSP.latestGame(ret_data,req_data)

    _instance.recently_data = ret_data.data
    Event.Brocast(InternalEvt.latestGame,ret_data.data,req_data)
end

function RSP.friendApply(ret_data,req_data)

    CommonHelper.ShowTips(i18NStr.FR_SEND_REQ)
    Event.Brocast(InternalEvt.friendApply,ret_data.data,req_data)
    _instance:friendApplyList()
end

function RSP.friendBlacklistList(ret_data,req_data)
    _instance.black_data = ret_data.data
    Event.Brocast(InternalEvt.friendBlacklistList,ret_data.data,req_data)
end

function RSP.delFriendBlacklist(ret_data,req_data)
    CommonHelper.ShowTips(i18NStr.FR_REMOVE_BLACK)
    Event.Brocast(InternalEvt.delFriendBlacklist,ret_data.data,req_data)
    --刷新列表
    _instance:friendBlacklistList()
end

function RSP.inviteFriend(ret_data,req_data)
    CommonHelper.ShowTips(i18NStr.FR_SEND_INVITE)
    Event.Brocast(InternalEvt.inviteFriend,ret_data.data,req_data)
end

function RSP.addFriendRemark(ret_data,req_data)

    local f_type = req_data.remarkType
    local friend_id = req_data.operateID
    local remark_name = req_data.remark
    local aim_friend_list = {}
    local aim_friend_list2 = {} --查找
    if f_type == 1 then
        --好友
        if _instance.friend_data then
            aim_friend_list = _instance.friend_data.friendList 
            aim_friend_list2 = _instance.find_data[1] or {}
        end
    else
        --黑名单
        if _instance.black_data then
            aim_friend_list = _instance.black_data.friendList 
            aim_friend_list2 = _instance.find_data[4] or {}
        end
    end
    
    for k,v in pairs(aim_friend_list) do
        if v and v.userID == friend_id then
            v.remark = remark_name
            break
        end
    end

    for k,v in pairs(aim_friend_list2.friendList or {}) do
        if v and v.userID == friend_id then
            v.remark = remark_name
            break
        end
    end

    Event.Brocast(InternalEvt.addFriendRemark,req_data.data,req_data)
end

function RSP.friendLogList(ret_data,req_data)

    local self = _instance
    self.friend_log_list[req_data.friendID] = ret_data.data
 

    if ret_data.code == 403 then 
        self:UpdateFriendShowGame(req_data.friendID,false)
        Event.Brocast(InternalEvt.updateFriendList)
    end

    if GameModules.CheckHttpCode(ret_data, true) then
        self.collect_list_data = ret_data.data
        Event.Brocast(InternalEvt.friendLogList,ret_data.data,req_data)
    end

  
end

--endregion--------------------------------------RSP----------------------------
return M
