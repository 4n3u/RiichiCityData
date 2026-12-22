---@class AK2PModel
local M = class()

---@type AK2PModel
local _instance

--网络消息
local RSP = {}

NetEvt.akGameConfig = "akGameConfig"
NetEvt.akGameSign = "akGameSign"
NetEvt.akGameCancel = "akGameCancel"
NetEvt.createAkFriendRoom = "createAkFriendRoom"
NetEvt.enterAkFriendRoom = "enterAkFriendRoom"
NetEvt.getAkFriendRoomInfo = "getAkFriendRoomInfo"
NetEvt.friendAkPlayerAction = "friendAkPlayerAction"
NetEvt.akGameUserTotalInfo = "akGameUserTotalInfo"
NetEvt.akGameRank = "akGameRank"

NetEvt.akInfo = "akInfo"
NetEvt.akTaskInfo = "akTaskInfo"
NetEvt.akReceiveTaskAward = "akReceiveTaskAward"
NetEvt.akStoryInfo = "akStoryInfo"
NetEvt.akUnlockStory = "akUnlockStory"
NetEvt.akDoneStory = "akDoneStory"
NetEvt.akShopInfo = "akShopInfo"
NetEvt.akShopBuy = "akShopBuy"
NetEvt.akGameProgress = "akGameProgress"
NetEvt.akChangeRole = "akChangeRole"

local ActivityId = 283001

local MainStoryConfig = {
    [1] = {
        storyId = 801101,
        showOpening = true,
    },
    [2] = {
        storyId = 801102,
        unlockConditions = {
            EnumDefine.AKStoryUnlockType.Time,
            EnumDefine.AKStoryUnlockType.Last,
        },
    },
    [3] = {
        storyId = 801103,
        unlockConditions = {
            EnumDefine.AKStoryUnlockType.Time,
            EnumDefine.AKStoryUnlockType.Last,
        },
    },
    [4] = {
        storyId = 801104,
        unlockConditions = {
            EnumDefine.AKStoryUnlockType.Time,
            EnumDefine.AKStoryUnlockType.Last,
            EnumDefine.AKStoryUnlockType.Side,
        },
        isAutoPlayNext = true,
    },
    [5] = {
        storyId = 801105,
        unlockConditions = {
            EnumDefine.AKStoryUnlockType.Last,
        },
    },
    [6] = {
        storyId = 801106,
        showConditions = {
            EnumDefine.AKStoryUnlockType.Last,
        },
        showEnding = true,
    },
}

local SideStoryConfig = {
    [1] = {
        storyId = 801111,
    },
    [2] = {
        storyId = 801112,
    },
    [3] = {
        storyId = 801113,
    },
    [4] = {
        storyId = 801114,
    },
    [5] = {
        storyId = 801115,
    },
}

--初始化
function M:Init()
    _instance = self

    self.gameConfig = nil
    self.akInfo = nil
    self.beKickDict = nil
    self.beTimeOutKickDict = nil
    self.beLeaveDict = nil
end

--清理
function M:Release()
    _instance = nil
end

function M:GetGameConfig()
    return self.gameConfig
end

function M:GetAKInfoData()
    return self.akInfoData
end

function M:SetKickUser(userID)
    if not self.beKickDict then
        self.beKickDict = {}
    end
    self.beKickDict[userID] = true
end

function M:SetTimeOutKickUser(userID)
    if not self.beTimeOutKickDict then
        self.beTimeOutKickDict = {}
    end
    self.beTimeOutKickDict[userID] = true
end

function M:SetLeaveUser(userID)
    if not self.beLeaveDict then
        self.beLeaveDict = {}
    end
    self.beLeaveDict[userID] = true
end

function M:IsKickUser(userID)
    return self.beKickDict ~= nil and self.beKickDict[userID] == true
end

function M:IsTimeOutKickUser(userID)
    return self.beTimeOutKickDict ~= nil and self.beTimeOutKickDict[userID] == true
end

function M:IsLeaveUser(userID)
    return self.beLeaveDict ~= nil and self.beLeaveDict[userID] == true
end

function M:ClearBeKickUser()
    self.beKickDict = nil
end

function M:ClearBeTimeOutKickUser()
    self.beTimeOutKickDict = nil
end

function M:ClearBeLeaveUser()
    self.beLeaveDict = nil
end

function M:ClearAllRoomUserFlag()
    self:ClearBeKickUser()
    self:ClearBeTimeOutKickUser()
    self:ClearBeLeaveUser()
end

function M:JumpFriendRoomReady(roomId)
    UIHelper.ShowView(UIViewDef.AK2PMain)
    local myUserId = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()

    if self:IsKickUser(myUserId) then
        UIHelper.ShowView(UIViewDef.AK2PFriendCreate)
        CommonHelper.ShowTips(i18NStr.YOU_BE_OUT)
    elseif self:IsTimeOutKickUser(myUserId) then
        UIHelper.ShowView(UIViewDef.AK2PFriendCreate)
        local msg = i18NStr.FRIEND_ROOM_PUBLIC_BAN_TIPS_3
        CommonHelper.ShowConfirm1(msg)
    elseif self:IsLeaveUser(myUserId) then
        UIHelper.ShowView(UIViewDef.AK2PFriendCreate)
    else
        UIHelper.ShowView(UIViewDef.AK2PFriendReady, roomId)
    end
end

function M:GetStoryConfig(id, isSide)
    local def = isSide and SideStoryConfig or MainStoryConfig
    return def[id]
end

function M:PlayStory(isSide, id, isSetDone)
    SoundManager.StopAudioByType(SoundType.Voice)
    local config = self:GetStoryConfig(id, isSide)
    local storyFileName = "story_" .. config.storyId
    CommonHelper.PlayStoryByFileName(storyFileName,function (chapter_id, is_skip)
        if isSetDone then
            local doneType = is_skip and 2 or 3
            self:akDoneStory(isSide, id, chapter_id, config.storyId, doneType)
        end
        self:PlayActivityBgMusic()
    end)

    local log
    if isSide then
        log = isSetDone and "activity_ak_story_main_view_click" or "activity_ak_story_main_review_click"
    else
        log = isSetDone and "activity_ak_story_side_view_click" or "activity_ak_story_side_review_click"
    end
    CommonHelper.GameFlowLog(log, id)
end

function M:OpenCurrencyTips(go, itemId)
    if itemId == EnumDefine.ItemID.AKStakes then
        CommonHelper.GameFlowLog("activity_ak_home_token_info_click", 1)
    elseif itemId == EnumDefine.ItemID.AKFragment then
        CommonHelper.GameFlowLog("activity_ak_home_token_info_click", 2)
    end

    local tips = i18NStr["item_des_" .. itemId]
    UIHelper.ShowView(UIViewDef.AK2PDirectTips, go, tips)
end

function M:PlayActivityBgMusic()
    local bgName = EnumDefine.SoundName.BgmHallAK
    if not SoundManager.IsPlayActBgMusic(bgName) then
        SoundManager.PlayActBgMusic(bgName)
    end
end

function M:OnActivityEnd()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:CloseAllPanel()
end

function M:CloseAllPanel()
    UIHelper.HideView(UIViewDef.AK2PMain)
    UIHelper.HideView(UIViewDef.AK2PFriendReady)
    UIHelper.HideView(UIViewDef.AK2PFriendCreate)
    UIHelper.HideView(UIViewDef.AK2PMatching)
    UIHelper.HideView(UIViewDef.AK2PRank)

    UIHelper.HideView(UIViewDef.AK2PActivityMain)
    UIHelper.HideView(UIViewDef.AK2PTask)
    UIHelper.HideView(UIViewDef.AK2PShop)
    UIHelper.HideView(UIViewDef.AK2PStory)
    UIHelper.HideView(UIViewDef.AK2PDirectTips)
    UIHelper.HideView(UIViewDef.AK2POpening)
end

--region-----------------------------------------REQ----------------------------

function M:akGameConfig()
    local data = nil
    HttpUtil.MjGamePost("lobbys/akGameConfig", data, RSP.akGameConfig, data)
end

function M:akGameSign(id)
    local data = {id = id}
    HttpUtil.MjGamePost("lobbys/akGameSign", data, RSP.akGameSign, data)
end

function M:akGameCancel(matchID, configID)
    local data = {matchID = matchID,configID = configID}
    HttpUtil.MjGamePost("lobbys/akGameCancel", data, RSP.akGameCancel, data)
end

function M:createAkFriendRoom(rule)
    local data = { rule = rule, public = true }
    HttpUtil.MjGamePost("lobbys/createAkFriendRoom", data, RSP.createAkFriendRoom, data)
end

function M:enterAkFriendRoom(roomNum)
    local data = { roomNum = roomNum }
    HttpUtil.MjGamePost("lobbys/enterAkFriendRoom", data, RSP.enterAkFriendRoom, data)
end

function M:getAkFriendRoomInfo(roomId)
    local data = { roomId = roomId }
    HttpUtil.MjGamePost("lobbys/getAkFriendRoomInfo", data, RSP.getAkFriendRoomInfo, data)
end

function M:friendAkPlayerAction(roomId, action, kickUserId, rule)
    local data = { roomId = roomId, action = action, kickUserId = kickUserId, rule = rule }
    HttpUtil.MjGamePost("lobbys/friendAkPlayerAction", data, RSP.friendAkPlayerAction, data)
end

function M:akGameUserTotalInfo(gameplay)
    local data = { gameplay = gameplay }
    HttpUtil.MjGamePost("lobbys/akGameUserTotalInfo", data, RSP.akGameUserTotalInfo, data)
end

function M:akGameRank(gameplay, rankTag)
    local data = { gameplay = gameplay, rankTag = rankTag }
    HttpUtil.MjGamePost("lobbys/akGameRank", data, RSP.akGameRank, data)
end

function M:akInfo()
    local data = {activityId = ActivityId}
    HttpUtil.MjGamePost("activity/akInfo", data, RSP.akInfo, data)
end

function M:akTaskInfo()
    local data = {activityId = ActivityId}
    HttpUtil.MjGamePost("activity/akTaskInfo", data, RSP.akTaskInfo, data)
end

function M:akReceiveTaskAward(id, category)
    local data = {activityId = ActivityId, id = id, category = category}
    HttpUtil.MjGamePost("activity/akReceiveTaskAward", data, RSP.akReceiveTaskAward, data)
end

function M:akStoryInfo()
    local data = {activityId = ActivityId}
    HttpUtil.MjGamePost("activity/akStoryInfo", data, RSP.akStoryInfo, data)
end

function M:akUnlockStory(id)
    local data = {activityId = ActivityId, id = id}
    HttpUtil.MjGamePost("activity/akUnlockStory", data, RSP.akUnlockStory, data)
end

function M:akDoneStory(isSide, id, chapterId, storyId, storyDoneType)
    local data = {activityId = ActivityId, isSide = isSide, id = id, chapterId = chapterId, storyId = storyId, storyDoneType = storyDoneType}
    HttpUtil.MjGamePost("activity/akDoneStory", data, RSP.akDoneStory, data)
end

function M:akShopInfo()
    local data = {activityId = ActivityId}
    HttpUtil.MjGamePost("activity/akShopInfo", data, RSP.akShopInfo, data)
end

function M:akShopBuy(id, num)
    local data = {activityId = ActivityId, id = id, num = num}
    HttpUtil.MjGamePost("activity/akShopBuy", data, RSP.akShopBuy, data)
end

function M:akGameProgress()
    local data = {activityId = ActivityId}
    HttpUtil.MjGamePost("activity/akGameProgress", data, RSP.akGameProgress, data)
end

function M:akChangeRole(roleId)
    local data = {activityId = ActivityId, roleId = roleId}
    HttpUtil.MjGamePost("activity/akChangeRole", data, RSP.akChangeRole, data)
end

--endregion--------------------------------------REQ---------------------------


--region-----------------------------------------RSP----------------------------

function RSP.akGameConfig(ret_data, req_data)
    _instance.gameConfig = ret_data.data[1]
    Event.Brocast(NetEvt.akGameConfig, ret_data.data[1], req_data)
end

function RSP.akGameSign(ret_data, req_data)
    ---@type LobbyModel
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:AddAK2PMatch(ret_data.data,req_data.id)
    if not UIHelper.IsViewShow(UIViewDef.MatchingStatus) then
        UIHelper.ShowView(UIViewDef.MatchingStatus,true)
    end
    Event.Brocast(NetEvt.akGameSign, ret_data.data, req_data)
end

function RSP.akGameCancel(ret_data, req_data)
    ---@type LobbyModel
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:CancelAK2PMatch(req_data)
    Event.Brocast(NetEvt.akGameCancel, ret_data.data, req_data)
end

function RSP.createAkFriendRoom(ret_data, req_data)
    Event.Brocast(NetEvt.createAkFriendRoom, ret_data.data, req_data)
end

function RSP.enterAkFriendRoom(ret_data, req_data)
    if not UIHelper.IsViewShow(UIViewDef.AK2PMain) then
        UIHelper.ShowView(UIViewDef.AK2PMain)
    end

    UIHelper.HideView(UIViewDef.AK2PFriendReady)
    UIHelper.HideView(UIViewDef.AK2PFriendCreate)
    UIHelper.HideView(UIViewDef.AK2PRoomSetting)

    UIHelper.ShowView(UIViewDef.AK2PFriendReady, nil, ret_data.data)
    Event.Brocast(NetEvt.enterAkFriendRoom, ret_data.data, req_data)
end

function RSP.getAkFriendRoomInfo(ret_data, req_data)
    Event.Brocast(NetEvt.getAkFriendRoomInfo, ret_data.data, req_data)
end

function RSP.friendAkPlayerAction(ret_data, req_data)
    Event.Brocast(NetEvt.friendAkPlayerAction, ret_data.data, req_data)
end

function RSP.akGameUserTotalInfo(ret_data, req_data)
    Event.Brocast(NetEvt.akGameUserTotalInfo, ret_data.data, req_data)
end

function RSP.akGameRank(ret_data, req_data)
    Event.Brocast(NetEvt.akGameRank, ret_data.data, req_data)
end

function RSP.akInfo(ret_data, req_data)
    local self = _instance
    self.akInfoData = ret_data.data
    Event.Brocast(NetEvt.akInfo, ret_data.data, req_data)
end

function RSP.akTaskInfo(ret_data, req_data)
    Event.Brocast(NetEvt.akTaskInfo, ret_data.data, req_data)
end

function RSP.akReceiveTaskAward(ret_data, req_data)
    Event.Brocast(NetEvt.akReceiveTaskAward, ret_data.data, req_data)
end

function RSP.akStoryInfo(ret_data, req_data)
    Event.Brocast(NetEvt.akStoryInfo, ret_data.data, req_data)
end

function RSP.akUnlockStory(ret_data, req_data)
    Event.Brocast(NetEvt.akUnlockStory, ret_data.data, req_data)
end

function RSP.akDoneStory(ret_data, req_data)
    local self = _instance
    local config = self:GetStoryConfig(req_data.id, req_data.isSide)

    if config.showOpening then
        UIHelper.ShowView(UIViewDef.AK2POpening, true)
    elseif config.showEnding then
        UIHelper.ShowView(UIViewDef.AK2POpening, false)
    elseif config.isAutoPlayNext then
        local nextId = req_data.id + 1
        local nextConfig = self:GetStoryConfig(nextId, req_data.isSide)
        if nextConfig then
            self:PlayStory(req_data.isSide, nextId, true)
        end
    end

    Event.Brocast(NetEvt.akDoneStory, ret_data.data, req_data)
end

function RSP.akShopInfo(ret_data, req_data)
    Event.Brocast(NetEvt.akShopInfo, ret_data.data, req_data)
end

function RSP.akShopBuy(ret_data, req_data)
    Event.Brocast(NetEvt.akShopBuy, ret_data.data, req_data)
end

function RSP.akGameProgress(ret_data, req_data)
    Event.Brocast(NetEvt.akGameProgress, ret_data.data, req_data)
end

function RSP.akChangeRole(ret_data, req_data)
    local self = _instance
    if self.akInfoData then
        self.akInfoData.roleId = req_data.roleId
    end
    Event.Brocast(NetEvt.akChangeRole, ret_data.data, req_data)
end

--endregion--------------------------------------RSP----------------------------

return M