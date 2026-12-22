---@class OVModel
local M = class()

---@type OVModel
local _instance

--网络消息
local RSP = {}

local StoryConfig = {
    [1] = 801201,
    [2] = 801202,
    [3] = 801203,
}

NetEvt.ovActivityInfo = "ovActivityInfo" -- 获取活动信息
NetEvt.ovTaskInfo = "ovTaskInfo" -- 获取任务信息
NetEvt.ovLevelInfo = "ovLevelInfo" -- 获取关卡信息
NetEvt.ovReceiveTask = "ovReceiveTask" -- 领取任务奖励
NetEvt.ovGameInfo = "ovGameInfo" -- 获取游戏信息
NetEvt.ovGameRank = "ovGameRank" -- 获取个人游戏排名
NetEvt.ovGameRankAll = "ovGameRankAll" -- 获取游戏排名
NetEvt.ovReceiveGameProgress = "ovReceiveGameProgress" -- 领取游戏进度奖励
NetEvt.ovFight = "ovFight" -- 关卡战斗
NetEvt.ovGameResult = "ovGameResult" -- 游戏结果
NetEvt.ovGameStart = "ovGameStart" -- 开始游戏
NetEvt.ovStory = "ovStory" -- 剧情状态
NetEvt.ovStoryDone = "ovStoryDone" -- 剧情完成
NetEvt.ovChangeRole = "ovChangeRole" -- 切换角色
NetEvt.loginSkinPage = "loginSkinPage"
NetEvt.loginSkinReceive = "loginSkinReceive"

InternalEvt.webShareMarkJump  = "webShareMarkJump"

local BgmConfig = {
    {
        view = UIViewDef.OVBattle,
        bgm = EnumDefine.SoundName.BgmLiZhiOV,
    },
    {
        view = UIViewDef.OVBattleMap,
        bgm = EnumDefine.SoundName.BgmRankOV,
    },
    {
        view = UIViewDef.OVFlappyBirdGame,
        bgm = EnumDefine.SoundName.BgmRankOV,
    },
    {
        view = UIViewDef.OVActivityMain,
        bgm = EnumDefine.SoundName.BgmHallOV,
    },
}

local H5ActivityId = 310001
local ActivityId = 309001
local LoginActivityId = 328001
local verifyKey = "OADISNHY@2GY@RHZ"

--初始化
function M:Init()
    _instance = self

    self.activityData = nil
end

--清理
function M:Release()
    _instance = nil
end

function M:IsPlayingGame()
    local view = UIHelper.FindView(UIViewDef.OVFlappyBirdGame)
    return view ~= nil and view:IsPlaying()
end

function M:PlayStory(id, isSetDone, onPlayDone)
    SoundManager.StopAudioByType(SoundType.Voice)
    local storyFileName = "story_" .. StoryConfig[id]
    CommonHelper.PlayStoryByFileName(storyFileName,function (chapter_id, is_skip)
        if isSetDone then
            local doneType = is_skip and 2 or 3
            self:ovStoryDone(id, doneType)
        end
        self:RefreshBGM()
        if onPlayDone then
            onPlayDone()
        end
    end)
end

function M:RefreshBGM()
    for i, v in ipairs(BgmConfig) do
        if UIHelper.IsViewShow(v.view) then
            local bgName = v.bgm
            if not SoundManager.IsPlayActBgMusic(bgName) then
                SoundManager.PlayActBgMusic(bgName)
            end
            return
        end
    end

    GameHelper.PlayDefaultBGM()
end

function M:GetActivityData()
    return self.activityData
end

function M:IsShowLoginAwardPop()
    local key = self:GetNotShowLoginAwardPopKey()
    return csharp.PlayerPrefs.GetInt(key, 0) == 0
end

function M:SetNotShowLoginAwardPop(isNotShow)
    local key = self:GetNotShowLoginAwardPopKey()
    csharp.PlayerPrefs.SetInt(key, isNotShow and 1 or 0)
end

function M:GetNotShowLoginAwardPopKey()
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    return "NotShowOVLoginAwardPop_" .. playerModel:GetUserID()
end

function M:IsFirstOpenLoginAwardPop()
    local key = self:GetFirstOpenLoginAwardPopKey()
    return csharp.PlayerPrefs.GetInt(key, 0) == 0
end

function M:SetNotFirstOpenLoginAwardPop()
    local key = self:GetFirstOpenLoginAwardPopKey()
    csharp.PlayerPrefs.SetInt(key, 1)
end

function M:GetFirstOpenLoginAwardPopKey()
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    return "FirstOpenLoginAwardPop_" .. playerModel:GetUserID()
end

function M:OnActivityEnd()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:CloseAllPanel()
end

function M:CloseAllPanel(ignoreTips)
    if UIHelper.IsViewShow(UIViewDef.OVFlappyBirdGame) then
        GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, nil, nil, nil, function()
            if not ignoreTips then
                CommonHelper.ShowTips(i18NStr.error_code_702)
            end
            GameHelper.PlayDefaultBGM()
        end)
        return
    end

    UIHelper.HideView(UIViewDef.OVActivityMain)
    UIHelper.HideView(UIViewDef.OVHelp)
    UIHelper.HideView(UIViewDef.OVRule)
    UIHelper.HideView(UIViewDef.OVStory)
    UIHelper.HideView(UIViewDef.OVTask)
    UIHelper.HideView(UIViewDef.OVBattleMap)
    UIHelper.HideView(UIViewDef.OVBattleLevelInfo)
    UIHelper.HideView(UIViewDef.OVBattle)

    UIHelper.HideView(UIViewDef.OVFlappyBirdGameOver)
    UIHelper.HideView(UIViewDef.OVFlappyBirdMenu)
    UIHelper.HideView(UIViewDef.OVFlappyBirdRank)

    UIHelper.HideView(UIViewDef.OVLoginAward)
end

--region-----------------------------------------REQ----------------------------

function M:ovActivityInfo()
    local data = {activityId = ActivityId}
    HttpUtil.MjGamePost("activity/ovActivityInfo", data, RSP.ovActivityInfo, data)
end

function M:ovTaskInfo()
    local data = {activityId = ActivityId}
    HttpUtil.MjGamePost("activity/ovTaskInfo", data, RSP.ovTaskInfo, data)
end

function M:ovLevelInfo()
    local data = {activityId = ActivityId}
    HttpUtil.MjGamePost("activity/ovLevelInfo", data, RSP.ovLevelInfo, data)
end

function M:ovReceiveTask(taskType)
    local data = {activityId = ActivityId, type = taskType}
    HttpUtil.MjGamePost("activity/ovReceiveTask", data, RSP.ovReceiveTask, data)
end

function M:ovGameInfo()
    local data = {activityId = ActivityId}
    HttpUtil.MjGamePost("activity/ovGameInfo", data, RSP.ovGameInfo, data)
end

function M:ovGameRank()
    local data = {activityId = ActivityId}
    HttpUtil.MjGamePost("activity/ovGameRank", data, RSP.ovGameRank, data)
end

function M:ovGameRankAll()
    local data = {activityId = ActivityId}
    HttpUtil.MjGamePost("activity/ovGameRankAll", data, RSP.ovGameRankAll, data)
end

function M:ovReceiveGameProgress(id, category)
    local data = {activityId = ActivityId, id = id, category = category}
    HttpUtil.MjGamePost("activity/ovReceiveGameProgress", data, RSP.ovReceiveGameProgress, data)
end

function M:ovFight(level)
    local data = {activityId = ActivityId, level = level}
    HttpUtil.MjGamePost("activity/ovFight", data, RSP.ovFight, data)
end

function M:ovGameResult(score, scoreItemCnt, sprintItemCnt, jumpCount, time)
    time = math.ceil(time)
    local userId = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    local formatStr = "%s_%s_%s_%s,%s_%s_%s_%s"
    local verifyStr = string.format(formatStr, userId, ActivityId, score, scoreItemCnt, sprintItemCnt, jumpCount, time, verifyKey)
    local verify = csharp.Util.md5(verifyStr)
    local data = {activityId = ActivityId, score = score, items = {scoreItemCnt, sprintItemCnt}, jumpCount = jumpCount, time = time, verify = verify}
    HttpUtil.MjGamePost("activity/ovGameResult", data, RSP.ovGameResult, data, true, false, true)
end

function M:ovGameStart()
    local data = {activityId = ActivityId}
    HttpUtil.MjGamePost("activity/ovGameStart", data, RSP.ovGameStart, data)
end

function M:ovStory()
    local data = {activityId = ActivityId}
    HttpUtil.MjGamePost("activity/ovStory", data, RSP.ovStory, data)
end

function M:ovStoryDone(id, doneType)
    local data = {activityId = ActivityId, id = id, status = doneType}
    HttpUtil.MjGamePost("activity/ovStoryDone", data, RSP.ovStoryDone, data)
end

function M:ovChangeRole(roleId)
    local data = {activityId = ActivityId, roleId = roleId}
    HttpUtil.MjGamePost("activity/ovChangeRole", data, RSP.ovChangeRole, data)
end

function M:webShareMarkJump()
    local data = {activityID = H5ActivityId, lang = LocalizationUtil.GetLanguageCode()}
    HttpUtil.MjGamePost("activity/webShareMarkJump", data, RSP.webShareMarkJump, data)
end

function M:loginSkinPage()
    local data = {activityId = LoginActivityId}
    HttpUtil.MjGamePost("activity/loginSkinPage", data, RSP.loginSkinPage, data)
end

function M:loginSkinReceive()
    local data = {activityId = LoginActivityId}
    HttpUtil.MjGamePost("activity/loginSkinReceive", data, RSP.loginSkinReceive, data)
end

--endregion--------------------------------------REQ---------------------------


--region-----------------------------------------RSP----------------------------

function RSP.ovActivityInfo(ret_data, req_data)
    local self = _instance
    self.activityData = ret_data.data
    Event.Brocast(NetEvt.ovActivityInfo, ret_data.data, req_data)
end

function RSP.ovTaskInfo(ret_data, req_data)
    Event.Brocast(NetEvt.ovTaskInfo, ret_data.data, req_data)
end

function RSP.ovLevelInfo(ret_data, req_data)
    -- 服务器从0开始
    ret_data.data.currentIndex = ret_data.data.currentIndex + 1
    Event.Brocast(NetEvt.ovLevelInfo, ret_data.data, req_data)
end

function RSP.ovReceiveTask(ret_data, req_data)
    Event.Brocast(NetEvt.ovReceiveTask, ret_data.data, req_data)
end

function RSP.ovGameInfo(ret_data, req_data)
    Event.Brocast(NetEvt.ovGameInfo, ret_data.data, req_data)
end

function RSP.ovGameRank(ret_data, req_data)
    Event.Brocast(NetEvt.ovGameRank, ret_data.data, req_data)
end

function RSP.ovGameRankAll(ret_data, req_data)
    Event.Brocast(NetEvt.ovGameRankAll, ret_data.data, req_data)
end

function RSP.ovReceiveGameProgress(ret_data, req_data)
    Event.Brocast(NetEvt.ovReceiveGameProgress, ret_data.data, req_data)
end

function RSP.ovFight(ret_data, req_data)
    Event.Brocast(NetEvt.ovFight, ret_data.data, req_data)
end

function RSP.ovGameResult(ret_data, req_data, isTimeOut)
    Event.Brocast(NetEvt.ovGameResult, ret_data, req_data, isTimeOut)
end

function RSP.ovGameStart(ret_data, req_data)
    Event.Brocast(NetEvt.ovGameStart, ret_data.data, req_data)
end

function RSP.ovStory(ret_data, req_data)
    Event.Brocast(NetEvt.ovStory, ret_data.data, req_data)
end

function RSP.ovStoryDone(ret_data, req_data)
    Event.Brocast(NetEvt.ovStoryDone, ret_data.data, req_data)
end

function RSP.ovChangeRole(ret_data, req_data)
    local self = _instance
    if self.activityData then
        self.activityData.roleId = req_data.roleId
    end
    Event.Brocast(NetEvt.ovChangeRole, ret_data.data, req_data)
end

function RSP.webShareMarkJump(data,req_data)
    Event.Brocast(InternalEvt.webShareMarkJump, data.token, req_data)
end

function RSP.loginSkinPage(ret_data,req_data)
    Event.Brocast(NetEvt.loginSkinPage, ret_data.data, req_data)
end

function RSP.loginSkinReceive(ret_data,req_data)
    CommonHelper.ShowReward(ret_data.data)
    Event.Brocast(NetEvt.loginSkinReceive, ret_data.data, req_data)

    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
end

--endregion--------------------------------------RSP----------------------------

return M