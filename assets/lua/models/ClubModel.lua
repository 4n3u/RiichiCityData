--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2026/8/26 14:26:42
    Comment: 
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
InternalEvt.club_mask_event_trigger = "club_mask_event_trigger"
InternalEvt.club_mask_mgr_trigger   = "club_mask_mgr_trigger"
InternalEvt.club_transfer_ledder    = "club_transfer_ledder"
InternalEvt.club_page_exit          = "club_page_exit"
InternalEvt.club_page_dismiss       = "club_page_dismiss"
InternalEvt.club_msg_send_emoji     = "club_msg_send_emoji"
InternalEvt.club_msg_send_text      = "club_msg_send_text"
InternalEvt.club_agree_some_body    = "club_agree_some_body"
InternalEvt.club_other_ctrl         = "club_other_ctrl"
InternalEvt.club_tab_change         = "club_tab_change"
InternalEvt.club_nav_expand         = "club_nav_expand"

NetEvt.clubEntryInfo                = "clubEntryInfo"
NetEvt.clubMyInfo                   = "clubMyInfo"
NetEvt.clubActivityInfo             = "clubActivityInfo"
NetEvt.clubList                     = "clubList"
NetEvt.clubSearch                   = "clubSearch"
NetEvt.clubCreate                   = "clubCreate"
NetEvt.clubAction                   = "clubAction"
NetEvt.clubInviteList               = "clubInviteList"
NetEvt.clubMemberList               = "clubMemberList"
NetEvt.clubApplyList                = "clubApplyList"
NetEvt.clubSetRole                  = "clubSetRole"
NetEvt.clubEditInfo                 = "clubEditInfo"

NetEvt.clubTaskList              = "clubTaskList"
NetEvt.clubTaskClaim             = "clubTaskClaim"
NetEvt.clubRankList              = "clubRankList"
NetEvt.clubRankMyInfo            = "clubRankMyInfo"
NetEvt.clubMemberRank            = "clubMemberRank"
NetEvt.clubShopList              = "clubShopList"
NetEvt.clubShopBuy               = "clubShopBuy"
NetEvt.clubChatHistory           = "clubChatHistory"
NetEvt.clubChatSend              = "clubChatSend"
NetEvt.clubMemberRole            = "clubMemberRole"
NetEvt.clubActionLog             = "clubActionLog"
NetEvt.clubBadgeList             = "clubBadgeList"
NetEvt.clubInviteSearch          = "clubInviteSearch"
NetEvt.clubMatchSearch           = "clubMatchSearch"
NetEvt.clubJoinPopupRead         = "clubJoinPopupRead"
NetEvt.clubChallengeReceiveAward = "clubChallengeReceiveAward"

NetEvt.clubSeasonInfo       = "clubSeasonInfo"
NetEvt.clubSeasonClubRank   = "clubSeasonClubRank"
NetEvt.clubSeasonUserRank   = "clubSeasonUserRank"
NetEvt.clubSeasonMemberRank = "clubSeasonMemberRank"
NetEvt.clubShareSetting     = "clubShareSetting"
NetEvt.clubShareSettingSet  = "clubShareSettingSet"
NetEvt.clubMemberOverview   = "clubMemberOverview"

local _instance
--初始化
function M:Init()
    _instance = self
    self.club_join_info   = nil
    self.my_club_data     = nil
    self.member_role_data = nil
    self.member_data      = nil
    self.chat_msg_data    = {}
    self.chat_cache_flags = {}
    self.club_list_data   = nil
    self.club_req_data    = nil
    self.rec_list_data    = nil
    self.level_up_info    = nil
    self.match_list_data  = nil
    self.club_season_data = nil
    self.club_season_rank_data = nil
    self.club_season_user_data = nil
    self.club_season_mb_data = nil
    self.share_data       = nil
    self.joinPopup        = false
    self.is_init_skin_info = false
    self.is_init_emoji_info = false
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun
function M:SetJoinPopup(flag)
    self.joinPopup = flag
end

function M:GetJoinPopup()
    return self.joinPopup
end

function M:GetClubJoinInfo()
    return self.club_join_info
end

function M:GetMyClubData()
    return self.my_club_data
end

function M:GetMemberRoleData()
    return self.member_role_data
end

function M:GetMemberData()
    return self.member_data
end

function M:GetChatMsg()
    return self.chat_msg_data
end

function M:CleanChatCacheMsg()
    
    self.chat_msg_data = {} 
    self.chat_cache_flags = {}
end


function M:PushNewMsg(data)
    if data == nil then
        return
    end
    table.insert(self.chat_msg_data,data)
end


function M:GetClubListData()
    return self.club_list_data,self.club_req_data
end

--用一个错误的办法去算一个正确的结果
function M:GetStrByte(str1) 
    local count = 0
    local i = 1 
    local char_count = 0
    while true do 
      local c = string.sub(str1,i,i)
      local b = string.byte(c)
      char_count = char_count + 1
     if b > 128 then
        i = i + 3
        count = count + 2
     else
         i = i + 1
         count = count + 1
     end

     if count > MaxChar then
        break
     end

     if i > #str1 then
         break
     end
    end
    return count,char_count
 end


 function M:SortTags(tags)   
    table.sort(tags,function (a,b)
        return a < b
    end)
 end

 function M:GetRecListData()
    return self.rec_list_data
 end

 function M:GetMatchListData()
    return self.match_list_data
 end

 function M:CacheLevelUpInfo(level_up_info)
    self.level_up_info = level_up_info
 end

 function M:GetLevelUpInfo()
    return self.level_up_info
 end

 function M:CleanLevelUpInfo()
    self.level_up_info = nil
 end
 
 function M:GetClubSeasonData()
    return self.club_season_data
 end

 function M:GetClubSeasonRankData()
    return self.club_season_rank_data
 end

 function M:GetClubSeasonUserData()
    return self.club_season_user_data
 end

 function M:GetClubSeasonMbData()
    return self.club_season_mb_data
 end

 function M:GetShareData()
    return self.share_data
 end

--region-----------------------------------------REQ----------------------------
function M:clubEntryInfo(levelUp)
    local data = nil
    local data2 = {levelUp = levelUp}
    HttpUtil.MjGamePost("mixed_client/clubEntryInfo", data, RSP.clubEntryInfo, data2)
end

function M:clubMyInfo(skipSeenLevel)
    if skipSeenLevel == nil then
        skipSeenLevel = true
    end
    local data = {skipSeenLevel = skipSeenLevel}
    HttpUtil.MjGamePost("mixed_client/clubMyInfo", data, RSP.clubMyInfo, data)
end

function M:clubActivityInfo()
    local data = nil
    HttpUtil.MjGamePost("mixed_client/clubActivityInfo", data, RSP.clubActivityInfo, data)
end

function M:clubList(page,joinFree,stageMatch,content,search)
    local data = {page = page,joinFree = joinFree,stageMatch = stageMatch,content = content,search = search}
    HttpUtil.MjGamePost("mixed_client/clubList", data, RSP.clubList, data)
end

function M:clubSearch(content,needApply,limitMatch,limit,offset)
    local data = {content = content,needApply = needApply,limitMatch = limitMatch,limit = limit,offset = offset}
    HttpUtil.MjGamePost("mixed_client/clubSearch", data, RSP.clubSearch, data)
end

function M:clubCreate(name,declaration,badgeId,tags,language,joinType,acceptApply,joinLimit,payItemId)
    if tags == nil or #tags <= 0 then
        tags = nil
    end
    local data = {name = name,declaration = declaration,badgeId = badgeId,tags = tags,language = language,joinType = joinType,acceptApply = acceptApply,joinLimit = joinLimit,payItemId = payItemId}
    HttpUtil.MjGamePost("mixed_client/clubCreate", data, RSP.clubCreate, data)
end

function M:clubAction(action,targetId,clubId,name,badgeId)
    local data = {action = action,targetId = targetId,clubId = clubId,name = name,badgeId = badgeId}
    HttpUtil.MjGamePost("mixed_client/clubAction", data, RSP.clubAction, data,true)
end

function M:clubInviteList()
    local data = nil
    HttpUtil.MjGamePost("mixed_client/clubInviteList", data, RSP.clubInviteList, data)
end

function M:clubMemberList(sortKind,asc)
    local data = {sortKind = sortKind,asc = asc}
    HttpUtil.MjGamePost("mixed_client/clubMemberList", data, RSP.clubMemberList, data)
end

function M:clubApplyList()
    local data = nil
    HttpUtil.MjGamePost("mixed_client/clubApplyList", data, RSP.clubApplyList, data)
end

function M:clubSetRole(userId,role)
    local data = {userId = userId,role = role}
    HttpUtil.MjGamePost("mixed_client/clubSetRole", data, RSP.clubSetRole, data)
end

function M:clubEditInfo(name,declaration,badgeId,tags,language,joinLimit,joinType,acceptApply,pageIdx)
    if tags == nil or #tags == 0 then
        tags = nil
    end
    local data = {name = name,declaration = declaration,badgeId = badgeId,tags = tags,language = language,joinLimit = joinLimit,joinType = joinType,acceptApply = acceptApply,pageIdx = pageIdx}
    HttpUtil.MjGamePost("mixed_client/clubEditInfo", data, RSP.clubEditInfo, data)
end

function M:clubTaskList()
    local data = nil
    HttpUtil.MjGamePost("mixed_client/clubTaskList", data, RSP.clubTaskList, data)
end

function M:clubTaskClaim(taskIds,claimAll,boxIds)
    local data = {taskIds = taskIds,claimAll = claimAll,boxIds = boxIds}
    HttpUtil.MjGamePost("mixed_client/clubTaskClaim", data, RSP.clubTaskClaim, data)
end

function M:clubRankList()
    local data = nil
    HttpUtil.MjGamePost("mixed_client/clubRankList", data, RSP.clubRankList, data)
end

function M:clubRankMyInfo()
    local data = nil
    HttpUtil.MjGamePost("mixed_client/clubRankMyInfo", data, RSP.clubRankMyInfo, data)
end


function M:clubMemberRank()
    local data = nil
    HttpUtil.MjGamePost("mixed_client/clubMemberRank", data, RSP.clubMemberRank, data)
end

function M:clubShopList()
    local data = nil
    HttpUtil.MjGamePost("mixed_client/clubShopList", data, RSP.clubShopList, data)
end


function M:clubShopBuy(goodsId,num)
    local data = {goodsId = goodsId,num = num}
    HttpUtil.MjGamePost("mixed_client/clubShopBuy", data, RSP.clubShopBuy, data)
end

function M:clubChatHistory(beforeMsgId,limit)
    local data = {beforeMsgId = beforeMsgId,limit = limit}
    HttpUtil.MjGamePost("mixed_client/clubChatHistory", data, RSP.clubChatHistory, data)
end

function M:clubChatSend(quickId,emojiId,speakerRoleId,speakerSkinId,speakerModel)
    local data = {quickId = quickId,emojiId = emojiId,speakerRoleId = speakerRoleId,speakerSkinId = speakerSkinId,speakerModel = speakerModel}
    HttpUtil.MjGamePost("mixed_client/clubChatSend", data, RSP.clubChatSend, data)
end

function M:clubMemberRole(content)
    local data = {content = content}
    HttpUtil.MjGamePost("mixed_client/clubMemberRole", data, RSP.clubMemberRole, data)
end

function M:clubActionLog()
    local data = nil
    HttpUtil.MjGamePost("mixed_client/clubActionLog", data, RSP.clubActionLog, data)
end

function M:clubBadgeList()
    local data = nil
    HttpUtil.MjGamePost("mixed_client/clubBadgeList", data, RSP.clubBadgeList, data)
end

function M:clubInviteSearch(content)
    local data = {content = content}
    HttpUtil.MjGamePost("mixed_client/clubInviteSearch", data, RSP.clubInviteSearch, data)
end

function M:clubMatchSearch()
    local data = nil
    HttpUtil.MjGamePost("mixed_client/clubMatchSearch", data, RSP.clubMatchSearch, data)
end

function M:clubJoinPopupRead()
    local data = nil
    HttpUtil.MjGamePost("mixed_client/clubJoinPopupRead", data, RSP.clubJoinPopupRead, data)
end

function M:clubChallengeReceiveAward(activityId,id,category,awards)
    local data = {activityId = activityId,id = id,category = category,awards = awards}
    HttpUtil.MjGamePost("activity/clubChallengeReceiveAward", data, RSP.clubChallengeReceiveAward, data)
end

function M:clubSeasonInfo()
    local data = nil
    HttpUtil.MjGamePost("mixed_client/clubSeasonInfo", data, RSP.clubSeasonInfo, data)
end

function M:clubSeasonClubRank()
    local data = nil
    HttpUtil.MjGamePost("mixed_client/clubSeasonClubRank", data, RSP.clubSeasonClubRank, data)
end

function M:clubSeasonUserRank(scoreType)
    local data = {scoreType = scoreType}
    HttpUtil.MjGamePost("mixed_client/clubSeasonUserRank", data, RSP.clubSeasonUserRank, data)
end

function M:clubSeasonMemberRank(scoreType)
    local data = {scoreType = scoreType}
    HttpUtil.MjGamePost("mixed_client/clubSeasonMemberRank", data, RSP.clubSeasonMemberRank, data)
end

function M:clubShareSetting()
    local data = nil
    HttpUtil.MjGamePost("mixed_client/clubShareSetting", data, RSP.clubShareSetting, data)
end

function M:clubShareSettingSet(roleID,skinID,model,backboardId)
    local args = {
        roleID      = roleID,
        skinID      = skinID,
        model       = model,
        backboardId = backboardId
    }
    local data = {setting = args}
    HttpUtil.MjGamePost("mixed_client/clubShareSettingSet", data, RSP.clubShareSettingSet, data)
end

function M:clubMemberOverview(clubId)
    local data = {clubId =clubId}
    HttpUtil.MjGamePost("mixed_client/clubMemberOverview", data, RSP.clubMemberOverview, data)
end

--endregion--------------------------------------REQ----------------------------


--region-----------------------------------------RSP----------------------------
function RSP.clubEntryInfo(ret_data,req_data)
    _instance.club_join_info = ret_data.data
    Event.Brocast(NetEvt.clubEntryInfo,ret_data.data,req_data)
end

function RSP.clubMyInfo(ret_data,req_data)
    _instance.my_club_data = ret_data.data
    _instance.joinPopup = ret_data.joinPopup
    --协议结构不一致改掉！
    Event.Brocast(NetEvt.clubMyInfo,ret_data.data,req_data,ret_data)
end

function RSP.clubActivityInfo(ret_data,req_data)
    Event.Brocast(NetEvt.clubActivityInfo,ret_data.data,req_data)
end

function RSP.clubList(ret_data,req_data)
    if _instance.club_req_data and _instance.club_req_data.page ~= req_data.page 
      and req_data.content  == _instance.club_req_data.content 
      and req_data.joinFree == _instance.club_req_data.joinFree 
      and req_data.stageMatch == _instance.club_req_data.stageMatch then  
        for k,v in pairs(ret_data.data.list or {}) do
            table.insert(_instance.club_list_data.list,v)
        end     
        _instance.club_list_data.hasMore = ret_data.data.hasMore
    else
        _instance.club_list_data = ret_data.data
    end
    _instance.club_req_data = req_data
    Event.Brocast(NetEvt.clubList,ret_data.data,req_data)
end

function RSP.clubSearch(ret_data,req_data)
    Event.Brocast(NetEvt.clubSearch,ret_data.data,req_data)
end

function RSP.clubCreate(ret_data,req_data)
    Event.Brocast(NetEvt.clubCreate,ret_data.data,req_data)
end

function RSP.clubAction(ret_data,req_data)

    if ret_data.code == 1412 or ret_data.code == 1402 
       or ret_data.code == 1415 or ret_data.code == 1409 
       or ret_data.code == 1406 or ret_data.code == 1417
       or ret_data.code == 1416 or ret_data.code == 1418  
       or ret_data.code == 1419 then
        Event.Brocast(InternalEvt.club_other_ctrl)
    end
    if not GameModules.CheckHttpCode(ret_data, true) then

        return
    end

    if req_data.action == 2 then
        --请离
        if _instance.member_data then
            for k,v in ipairs(_instance.member_data.list or {}) do
                if v.userId == req_data.targetId then
                    table.remove(_instance.member_data.list,k)
                    break
                end
            end
    
        end
 
        --赛季部分
        if _instance.club_season_mb_data then
            for k,v in ipairs(_instance.club_season_mb_data.items or {}) do
                if v.member.userId == req_data.targetId then
                    table.remove(_instance.club_season_mb_data.items,k)
                    break
                end
            end
        end
    end

    if req_data.action == 8 then
        --申请加入
        if _instance.club_list_data then
            for k,v in pairs(_instance.club_list_data.list or {}) do
                if v.clubId == req_data.clubId then
                    v.hasApplied = true
                    break
                end
            end
        end
    end

    if req_data.action == 1 or req_data.action == 11 then
        --邀请玩家进入社团
        if _instance.rec_list_data then
            for k,v in pairs(_instance.rec_list_data or {}) do
                if v.userId == req_data.targetId then
                    v.invited = true
                end
            end
        end
        
        if _instance.match_list_data then
            for k,v in pairs(_instance.match_list_data or {}) do
                if v.userId == req_data.targetId then
                    v.invited = true
                end
            end
        end
    end


    if req_data.action == 3 then
        --转让社长
        if _instance.my_club_data then
             --自己变成社员
            _instance.my_club_data.myRole = 4
        end
        --当前成员列表有自己的话修改自己的角色
        if _instance.member_data then
            --转换对方
            for k,v in pairs(_instance.member_data.list or {}) do
                if v.userId == req_data.targetId then
                    v.role = 1
                    break
                end
            end
            --转换自己成为社员
            local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
            for k,v in pairs(_instance.member_data.list or {}) do
                if v.userId == my_user_id then
                    v.role = 4
                    break
                end
            end
        end

        --赛季部分
        if _instance.club_season_mb_data then

            for k,v in pairs(_instance.club_season_mb_data.items or {}) do
                if v.member.userId == req_data.targetId then
                    v.member.role = 1
                    break
                end
            end

            local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
            for k,v in pairs(_instance.club_season_mb_data.items or {}) do
                if v.member.userId == my_user_id then
                    v.member.role = 4
                    break
                end
            end

        end

    end
    Event.Brocast(NetEvt.clubAction,ret_data,req_data)
end

function RSP.clubMemberList(ret_data,req_data)
    _instance.member_data = ret_data.data
    Event.Brocast(NetEvt.clubMemberList,ret_data.data,req_data)
end

function RSP.clubApplyList(ret_data,req_data)
    Event.Brocast(NetEvt.clubApplyList,ret_data.data,req_data)
end

function RSP.clubSetRole(ret_data,req_data)
    if _instance.member_role_data then
        for k,v in pairs(_instance.member_role_data.list or {}) do
            if v.userId == req_data.userId then
                v.role = req_data.role
                break
            end
        end
    end
    
    if _instance.member_data then 
        for k,v in pairs(_instance.member_data.list or {}) do
            if v.userId == req_data.userId then
                v.role = req_data.role
                break
            end
        end
    end

    --赛季部分
    if _instance.club_season_mb_data then
        for k,v in pairs(_instance.club_season_mb_data.items or {}) do
            if v.member.userId == req_data.userId then
                v.member.role = req_data.role
                break
            end
        end
    end

    Event.Brocast(NetEvt.clubSetRole,ret_data.data,req_data)
end

function RSP.clubEditInfo(ret_data,req_data)
    CommonHelper.ShowTips(i18NStr.ROOM_RULE_CHANGE_SUCCESS)
    Event.Brocast(NetEvt.clubEditInfo,ret_data.data,req_data)
end

function RSP.clubInviteList(ret_data,req_data)
    Event.Brocast(NetEvt.clubInviteList,ret_data.data,req_data)
end

function RSP.clubTaskClaim(ret_data,req_data)
    Event.Brocast(NetEvt.clubTaskClaim,ret_data,req_data)  
end


function RSP.clubRankList(ret_data,req_data)
    Event.Brocast(NetEvt.clubRankList,ret_data.data,req_data)  
end

function RSP.clubRankMyInfo(ret_data,req_data)
    Event.Brocast(NetEvt.clubRankMyInfo,ret_data.data,req_data)  
end

function RSP.clubMemberRank(ret_data,req_data)
    Event.Brocast(NetEvt.clubMemberRank,ret_data.data,req_data)  
end

function RSP.clubShopList(ret_data,req_data)
    Event.Brocast(NetEvt.clubShopList,ret_data.data,req_data)  
end

function RSP.clubShopBuy(ret_data,req_data)
    Event.Brocast(NetEvt.clubShopBuy,ret_data.data,req_data)  
end

function RSP.clubChatHistory(ret_data,req_data)

    local cache_key = req_data.beforeMsgId 
    local cache_flag = nil
    if cache_key ~= nil then
        cache_flag = _instance.chat_cache_flags[cache_key] 
    end
    local data = ret_data.data
    if cache_flag == nil and data and #data.list > 0 then
        if req_data.beforeMsgId ~= nil then
            for i = #data.list,1,-1 do
                local item = data.list[i]
                table.insert(_instance.chat_msg_data,1,item)
            end
        else
            for i = 1,#data.list do
                local item = data.list[i]
                table.insert(_instance.chat_msg_data,item)
            end
        end
        if cache_key then
            _instance.chat_cache_flags[cache_key] = true 
        end
    end
    Event.Brocast(NetEvt.clubChatHistory,ret_data.data,req_data)  
end

function RSP.clubChatSend(ret_data,req_data)
    Event.Brocast(NetEvt.clubChatSend,ret_data.data,req_data)  
end

function RSP.clubTaskList(ret_data,req_data)
    Event.Brocast(NetEvt.clubTaskList,ret_data.data,req_data)  
end

function RSP.clubMemberRole(ret_data,req_data)
    _instance.member_role_data = ret_data.data
    Event.Brocast(NetEvt.clubMemberRole,ret_data.data,req_data)  
end

function RSP.clubActionLog(ret_data,req_data)
    Event.Brocast(NetEvt.clubActionLog,ret_data.list,req_data)  
end

function RSP.clubBadgeList(ret_data,req_data)
    Event.Brocast(NetEvt.clubBadgeList,ret_data.list,req_data)  
end

function RSP.clubInviteSearch(ret_data,req_data)
    _instance.rec_list_data = ret_data.list
    Event.Brocast(NetEvt.clubInviteSearch,ret_data.list,req_data)  
end

function RSP.clubMatchSearch(ret_data,req_data)
    _instance.match_list_data = ret_data.list
    Event.Brocast(NetEvt.clubMatchSearch,ret_data.list,req_data)  
end

function RSP.clubJoinPopupRead(ret_data,req_data)
    Event.Brocast(NetEvt.clubJoinPopupRead,ret_data.data,req_data)     
end

function RSP.clubChallengeReceiveAward(ret_data,req_data)
    Event.Brocast(NetEvt.clubChallengeReceiveAward,ret_data.data,req_data)    
end

function RSP.clubSeasonInfo(ret_data,req_data)
    _instance.club_season_data = ret_data.data
    Event.Brocast(NetEvt.clubSeasonInfo,ret_data.data,req_data) 
end

function RSP.clubSeasonClubRank(ret_data,req_data)
    _instance.club_season_rank_data = ret_data.data
    Event.Brocast(NetEvt.clubSeasonClubRank,ret_data.data,req_data) 
end

function RSP.clubSeasonUserRank(ret_data,req_data)
    _instance.club_season_user_data = ret_data.data
    Event.Brocast(NetEvt.clubSeasonUserRank,ret_data.data,req_data) 
end

function RSP.clubSeasonMemberRank(ret_data,req_data)
    _instance.club_season_mb_data = ret_data.data
    Event.Brocast(NetEvt.clubSeasonMemberRank,ret_data.data,req_data) 
end

function RSP.clubShareSetting(ret_data,req_data)
    _instance.share_data = ret_data.data
    Event.Brocast(NetEvt.clubShareSetting,ret_data.data,req_data) 
end

function RSP.clubShareSettingSet(ret_data,req_data)
    _instance.share_data = req_data.setting
    Event.Brocast(NetEvt.clubShareSettingSet,ret_data.data,req_data) 
end

function RSP.clubMemberOverview(ret_data,req_data)
    Event.Brocast(NetEvt.clubMemberOverview,ret_data.data,req_data) 
end

--endregion--------------------------------------RSP----------------------------
return M
