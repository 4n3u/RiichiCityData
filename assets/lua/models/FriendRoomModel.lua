--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/3/28 16:47:24
    Comment: 
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
InternalEvt.createFriendMatch         = "createFriendMatch"
InternalEvt.getFriendMatchRule        = "getFriendMatchRule"
InternalEvt.enterFriendMatch          = "enterFriendMatch"
InternalEvt.getFriendMatchInfo        = "getFriendMatchInfo"
InternalEvt.friendPlayerAction        = "friendPlayerAction"
InternalEvt.refreshRoomPlayer         = "refreshRoomPlayer"
InternalEvt.enter_friend_room_ready   = "enter_friend_room_ready"
InternalEvt.readPublicRoom            = "readPublicRoom"
InternalEvt.readPublicRoomInfo        = "readPublicRoomInfo"
InternalEvt.joinPublicRoom            = "joinPublicRoom"
InternalEvt.getFriendMatchDefaultRule = "getFriendMatchDefaultRule"

NetEvt.cpuFriends                     = "cpuFriends"
NetEvt.cpuFriendUpdate                = "cpuFriendUpdate"

-- 玩法规则的先后顺序
local KeySort = {
    "4_0",
    "3_0",
    "4_2",
    "2_1",
    "2_6",
    "3_6",
    "4_3",
}

local _instance
--初始化
function M:Init()
    _instance = self
    self.catch_rules = {}
    self.public_datas = {}
    self.last_refresh_time = 0
    self.default_rules = nil --默认规则
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:SetLastRefreshTime(time)
    self.last_refresh_time = time
end

function M:GetLastRefreshTime()
    return self.last_refresh_time
end

function M:CheckIsFirstEnter()
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.FRIEND_ROOM_FIRST_ENTER,0)
    return state == 0
end

function M:SetNotFirstEnter()
    csharp.PlayerPrefs.SetInt(PrefsKey.FRIEND_ROOM_FIRST_ENTER,1)
end

function M:CheckSeventeenIsFirstEnter()
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.SEVENTEEN_FRIEND_ROOM_FIRST_ENTER,0)
    return state == 0
end

function M:SetSeventeenRoomFirstEnterDone()
    csharp.PlayerPrefs.SetInt(PrefsKey.SEVENTEEN_FRIEND_ROOM_FIRST_ENTER,1)
end

function M:CheckIsDirectiveFirstEnter()
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.FRIEND_ROOM_DRIECTIVE_ENTER,0)
    return state == 0
end



function M:SetDirectiveFirstEnterDone()
    csharp.PlayerPrefs.SetInt(PrefsKey.FRIEND_ROOM_DRIECTIVE_ENTER,1)
end

function M:GetCatchRule(player_count,mode)
  
    local key = self:GetCacheKey(player_count,mode)
    return self.catch_rules[key]
end

function M:ResetRule(player_count,mode)
    local key = self:GetCacheKey(player_count,mode)   
    local default_value = TableUtil.CloneTable(self.default_rules[key])
    if default_value then
        local old_data = self.catch_rules[key]
        local IsMoreoptions = old_data.IsMoreoptions
        local IsAdvancedOptions = old_data.IsAdvancedOptions
        default_value.IsMoreoptions = IsMoreoptions
        default_value.IsAdvancedOptions = IsAdvancedOptions
        self.catch_rules[key] = default_value
    end
    return default_value
end

function M:GetDefaultRules()
    return self.default_rules
end

function M:GetLastCreateRule()
    local last_time = -1
    local last_rule = nil

    -- 优先级越高越靠后，如果时间都一样的情况下，最终拿到的是优先级最高的规则
    for i = #KeySort, 1, -1 do
        local key = KeySort[i]
        local rule = self.catch_rules[key]
        if rule and rule.UpdateTime >= last_time then
            last_time = rule.UpdateTime
            last_rule = rule
        end
    end

    return last_rule
end

function M:GetPopTwoPlayTip()
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.qing_yi_se_play_pop,0)
    return state == 0
end

function M:SetPopTwoPlayDone()
    csharp.PlayerPrefs.SetInt(PrefsKey.qing_yi_se_play_pop,1)
end

function M:GetPublicDatas()
    return self.public_datas
end

--region-----------------------------------------REQ----------------------------
function M:createFriendMatch(data)
    local data = {rule = data}
    HttpUtil.MjGamePost("lobbys/createFriendMatch", data, RSP.CreateFriendMatch, data)
end

function M:getFriendMatchRule()

    HttpUtil.MjGamePost("lobbys/getFriendMatchRuleV2", nil, RSP.GetFriendMatchRule, nil)
end

function M:getFriendMatchDefaultRule()
    HttpUtil.MjGamePost("lobbys/getFriendMatchDefaultRule", nil, RSP.GetFriendMatchDefaultRule, nil)
end

function M:enterFriendMatch(roomNum)

    local data = {roomNum = roomNum}
    HttpUtil.MjGamePost("lobbys/enterFriendMatch", data, RSP.EnterFriendMatch, data)
end

function M:getFriendMatchInfo(matchId)
   local data = {matchId = matchId}
   HttpUtil.MjGamePost("lobbys/getFriendMatchInfo", data, RSP.GetFriendMatchInfo, data)
end

--踢人
function M:friendPlayerAction(matchId,action,kickUserId,rule, operateID,moveLocation)
    local data = {matchId = matchId,action = action,kickUserId = kickUserId,rule = rule, operateID = operateID,moveLocation = moveLocation}
    HttpUtil.MjGamePost("lobbys/friendPlayerAction", data, RSP.FriendPlayerAction, data)
end

--记录被踢人信息
function M:remarkKickInfo(data)
    if self.be_kick_user_id == nil then
        self.be_kick_user_id = {}
    end
    table.insert(self.be_kick_user_id,data.userID)
end

function M:remarkTimeOutKick(data)
    if self.be_time_out_kick == nil then
        self.be_time_out_kick = {}
    end
    table.insert(self.be_time_out_kick,data.userID)
end

function M:resetKickInfo()
    self.be_kick_user_id = nil
end

function M:remarkLeaveInfo(data)
    if self.be_leave_info_list == nil then
        self.be_leave_info_list = {}
    end
    table.insert(self.be_leave_info_list,data.userID)
end

function M:resetLeaveInfo()
    self.be_leave_info_list = nil
end

function M:resetTimeOutKickInfo()
    self.be_time_out_kick = nil
end

function M:GetInRemarkLeave(user_id)
    for k,v in pairs(self.be_leave_info_list or {}) do
        if v == user_id then
            return true
        end
    end
    return false
end

function M:GetInRemarkKick(user_id)
    for k,v in pairs(self.be_kick_user_id or {}) do
        if v == user_id then
            return true
        end
    end
    return false
end

function M:GetInRemakTimeOut(user_id)
    for k,v in pairs(self.be_time_out_kick or {}) do
        if v == user_id then
            return true
        end
    end
    return false
end

function M:JumpFriendRoomReady(friend_number,my_user_id) 

  if self:GetInRemarkKick(my_user_id) then
      UIHelper.ShowView(UIViewDef.FriendRoomMain) 
      CommonHelper.ShowTips(i18NStr.YOU_BE_OUT)
  elseif self:GetInRemakTimeOut(my_user_id) then
      UIHelper.ShowView(UIViewDef.FriendRoomMain) 
      local msg = i18NStr.FRIEND_ROOM_PUBLIC_BAN_TIPS_3
      CommonHelper.ShowConfirm1(msg)
  elseif self:GetInRemarkLeave(my_user_id) then
      UIHelper.ShowView(UIViewDef.FriendRoomMain)
  else
      UIHelper.ShowView(UIViewDef.FriendRoomReady,friend_number,nil,true)  
  end
end

function M:readPublicRoom(playerCount,round)
    local data = {playerCount = playerCount,round = round}
    HttpUtil.MjGamePost("lobbys/readPublicRoom", data, RSP.readPublicRoom, data)

end

function M:readPublicRoomInfo(id)
    local data = {id = id}
    HttpUtil.MjGamePost("lobbys/readPublicRoomInfo", data, RSP.readPublicRoomInfo, data)
end

function M:joinPublicRoom(playerCount,round)
    local data = {playerCount = playerCount,round = round}
    HttpUtil.MjGamePost("lobbys/joinPublicRoom", data, RSP.joinPublicRoom, data)
end


function M:GetCacheKey(player_count,game_mode)
    if game_mode == nil then
        game_mode = 0
    end
    local key = string.format("%s_%s",player_count,game_mode)
    return key
end
--換位

function M:cpuFriends(matchId)
    local data = {matchId = matchId}
    HttpUtil.MjGamePost("lobbys/cpuFriends", data, RSP.cpuFriends, data)
end

function M:cpuFriendUpdate(matchId, robotUid, roleId, skinId, modelId)
    local data = {matchId = matchId, robotUid = robotUid, roleId = roleId, skinId = skinId, modelId = modelId}
    HttpUtil.MjGamePost("lobbys/cpuFriendUpdate", data, RSP.cpuFriendUpdate, data)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------

function RSP.CreateFriendMatch(ret_data, req_data)

   if not GameModules.CheckHttpCode(ret_data, true) then
      return 
   end

   local rule = req_data.rule
   if rule then
        local playerCount = rule.playerCount 
        rule.UpdateTime = CommonHelper.GetCurrSrvTime()
        local key =_instance:GetCacheKey(playerCount,rule.GameMode)
        _instance.catch_rules[key] =rule
   end

   Event.Brocast(InternalEvt.createFriendMatch, ret_data.data, req_data)
end

function RSP.GetFriendMatchRule(ret_data,req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return 
    end
    --缓存规则
    _instance.catch_rules = {}
    for k,v in pairs(ret_data.data or {}) do
        local key = _instance:GetCacheKey(v.playerCount,v.GameMode)
        _instance.catch_rules[key] = v 
    end
    Event.Brocast(InternalEvt.getFriendMatchRule, _instance.catch_rules, req_data)
end

function RSP.EnterFriendMatch(ret_data,req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return 
    end
    --fix version
    if ret_data.data.players ~= nil then
        for _, player in ipairs(ret_data.data.players) do
            Configuration.fix_version_role_and_skin(player, "roleId", "skinId")
        end
    end
    if UIHelper.IsViewShow(UIViewDef.FriendRoomReady) then
        UIHelper.HideView(UIViewDef.FriendRoomReady)
    end

    if UIHelper.IsViewShow(UIViewDef.FriendRoomPublic) then
        UIHelper.HideView(UIViewDef.FriendRoomPublic)
    end

    UIHelper.ShowView(UIViewDef.FriendRoomReady,nil,ret_data.data)
    Event.Brocast(InternalEvt.enterFriendMatch, ret_data.data, req_data)
end

function RSP.GetFriendMatchInfo(ret_data,req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return 
    end
    --fix version
    if ret_data.data.players ~= nil then
        for _, player in ipairs(ret_data.data.players) do
            Configuration.fix_version_role_and_skin(player, "roleId", "skinId")
        end
    end
    Event.Brocast(InternalEvt.getFriendMatchInfo, ret_data.data, req_data)
end

function RSP.FriendPlayerAction(ret_data,req_data)

    if not GameModules.CheckHttpCode(ret_data, true) then
        return 
    end
    if req_data.action == EnumDefine.FriendMatchPlayerAction.ChangeRule then
        local rule = req_data.rule
        if rule then
            rule.UpdateTime = CommonHelper.GetCurrSrvTime()
            local key = _instance:GetCacheKey(rule.playerCount,rule.GameMode)
            _instance.catch_rules[key] = rule
        end
    end
    Event.Brocast(InternalEvt.friendPlayerAction, ret_data, req_data)
end

function RSP.readPublicRoomInfo(ret_data,req_data)

    if _instance.public_datas then
        local data = ret_data.data
        if data then
            local find_id = data.Id
            local is_find = false
            for k,v in pairs(_instance.public_datas or {}) do
                for _, d in pairs(v or {}) do
                    if d.Id == find_id then
                        v[_] = data
                        is_find = true
                        break
                    end
                end
                if is_find then
                    break
                end
            end
        end
    end
    Event.Brocast(InternalEvt.readPublicRoomInfo, ret_data.data, req_data)
end

function RSP.readPublicRoom(ret_data,req_data)
    if ret_data and ret_data.data then
        local list = ret_data.data.list
        local idx = 1
        local count = 0
        local res = {}
        for k,v in pairs(list or {}) do
            count = count + 1
            if res[idx] == nil then
                res[idx] = {}
            end
            table.insert(res[idx],v)
            if count >= 2 then
                count = 0
                idx = idx + 1
            end
        end
        _instance.public_datas = res
    end
    Event.Brocast(InternalEvt.readPublicRoom, ret_data.data, req_data)
end

function RSP.joinPublicRoom(ret_data,req_data)
    
    if ret_data.data then
        --abc
        Event.Brocast(InternalEvt.joinPublicRoom, ret_data.data, req_data)
    end
end

function RSP.GetFriendMatchDefaultRule(ret_data,req_data)
    _instance.default_rules = {}
    for k,v in pairs(ret_data.data or {}) do
        local key = _instance:GetCacheKey(v.playerCount,v.GameMode)
        _instance.default_rules[key] = v 
    end
    Event.Brocast(InternalEvt.getFriendMatchDefaultRule, _instance.default_rules, req_data)
end

function RSP.cpuFriends(ret_data,req_data)
    for i, v in ipairs(ret_data.data) do
        if FunctionUtil.IsLuaNil(v.skins) then
            v.skins = {}
        end

        if #v.skins <= 0 then
            table.insert(v.skins, {
                roleId = v.roleId,
                skinId = 0,
                model = 0,
                starTime = 0,
                priority = 0,
                isHide = false,
            })
        end
    end

    Event.Brocast(NetEvt.cpuFriends, ret_data.data, req_data)
end

function RSP.cpuFriendUpdate(ret_data,req_data)
    Event.Brocast(NetEvt.cpuFriendUpdate, ret_data.data, req_data)
end

--endregion--------------------------------------RSP----------------------------
return M
