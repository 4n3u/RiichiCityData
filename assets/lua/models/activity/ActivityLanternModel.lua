---@class ActivityLanternModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.lanternQuizInfo = "lanternQuizInfo"
NetEvt.lanternStartQuiz = "lanternStartQuiz"
NetEvt.lanternQuizSubmit = "lanternQuizSubmit"
NetEvt.lanternQuizAwardFlow = "lanternQuizAwardFlow"

NetEvt.lanternGroupInfo = "lanternGroupInfo"
NetEvt.lanternGroupApplyList = "lanternGroupApplyList"
NetEvt.lanternGroupInvite = "lanternGroupInvite"
NetEvt.lanternGroupGetUser = "lanternGroupGetUser"
NetEvt.lanternGroupApply = "lanternGroupApply"
NetEvt.lanternGroupReceive = "lanternGroupReceive"

InternalEvt.Return_To_Main = "Return_To_Main"

local _instance

local activityId = 299001
--初始化
function M:Init()
    _instance = self
    ---活动一
    ---@type lanternQuizAwardFlow[]
    self.curRecordData = nil
    ---@type lanternQuizSubmitInfo
    self.lanternQuizSubmitData = nil
    ---@type lanternStartQuizInfo
    self.lanternStartQuizData = nil
    ---@type lanternQuizActivityInfo
    self.lanternQuizActivityInfo = nil

    ---活动二
    ---@type lanternGroupInfo
    self.lanternGroupInfoData = nil
    ---@type lanternGroupApply[]
    self.lanternGroupApplyDatas = nil
    ---@type lanternGroupGetUserInfo
    self.lanternGroupGetUserData = nil


    self.activityRoleRateCfg = {}
    self:InitActivityRoleRateCfg()
end

--清理
function M:Release()
    _instance = nil
end

function M:InitActivityRoleRateCfg()
    self.activityRoleRateCfg = {
        [1] = {
            20011,
            20010,
            20009,
            20008,
        },
        [2] = {
            10040,
            10036,
            10034,
            10030,
            10029,
            10023,
            10022,
            10021,
            10015,
            10014,
            10013,
            10011,
            10010,
            10009,
            10008,
            10007,
            10006,
            10005,
            10004,
            10003,
        }

    }
end

function M:GetActivityRoleRateCfg(isSpecial)
    if isSpecial then
        return self.activityRoleRateCfg[1]
    else
        return self.activityRoleRateCfg[2]
    end
end

--获取奖励记录页信息
---@return lanternQuizAwardFlow[]
function M:GetLanternQuizAwardFlow()
    return self.curRecordData
end

--获取答题信息
function M:GetLanternQuizSubmitData()
    return self.lanternQuizSubmitData
end

--开始答题 获取信息
---@return lanternStartQuizInfo
function M:GetLanternStartQuizData()
    return self.lanternStartQuizData
end

--获取活动信息
function M:GetLanternQuizActivityInfo()
    return self.lanternQuizActivityInfo
end

function M:GetLanternStartQuizCount()
    return self.lanternStartQuizData.answerList and #self.lanternStartQuizData.answerList or 0
end

function M:SetLanternGroupRed(red)
    if self.lanternGroupInfoData then
        self.lanternGroupInfoData.applyListRedPoint = red
    end
end

--获取活动信息
---@return lanternGroupInfo
function M:GetLanternGroupInfo()
    return self.lanternGroupInfoData
end

--获取待处理邀请列表
---@return lanternGroupApply[]
function M:GetLanternGroupApplyDatas()
    return self.lanternGroupApplyDatas
end

--搜索玩家
---@return lanternGroupGetUserInfo
function M:GetLanternGroupGetUserData()
    return self.lanternGroupGetUserData
end

function M:OnActivityEnd()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:CloseAllPanel()
end

function M:CloseAllPanel()
    UIHelper.HideView(UIViewDef.ActivityLantern)
    UIHelper.HideView(UIViewDef.ActivityLanternRule)
    UIHelper.HideView(UIViewDef.ActivityLanternInvite)
    UIHelper.HideView(UIViewDef.ActivityLanternShare)
end


function M:CheckSelfActivityEnd()
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activityData = activityModel:GetActivityData(EnumDefine.ActivityType.ActivityLantern)
    if activityData == nil then
        local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
        activityModel:activityList()
        self:CloseAllPanel()
        CommonHelper.ShowTips(i18NStr.error_code_702)
        return true
    end
    local serverTime = CommonHelper.GetCurrSrvTime()
    local endTime = activityData.endTime
    if serverTime >= endTime then
        local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
        activityModel:activityList()
        self:CloseAllPanel()
        CommonHelper.ShowTips(i18NStr.error_code_702)
        return true
    end
    return false
end
--[[function M:Update()
    --GM 自测
    if csharp.Input.GetKey(csharp.KeyCode.Y) then
        csharp.PlayerPrefs.SetInt("newxxxx",0)
    end
end]]
---活动一 灯谜竞猜
---@class lanternQuizActivityInfo
---@field activityId number 活动id
---@field startTime number 答题开始时间
---@field endTime number 答题结束时间
---@field receiveStartTime number 活动开始时间
---@field receiveEndTime number 活动结束时间
---@field quizList lanternQuizInfo[] 答题信息
---@field leftAwardTimes number 剩余领奖次数

---@class lanternQuizInfo
---@field quizId number id
---@field startSecond number 每天开始的秒数
---@field endSecond number 每天结束的秒数
---@field nextStartTime number 下一次开始的时间戳，只有state==0的时候才有值
---@field state lanternQuizState 状态

---@class lanternQuizState
---@field NotStart number 0 未开启
---@field Processing number 1 进行中（未答题）
---@field Quizing number 2 进行中（答题中）
---@field QuizEnd number 3 答题完成
---@field End number 4 已结束

---@class lanternStartQuizInfo
---@field questionId number 如果当前是可答题状态，这个返回值有效，返回题目id
---@field quizDay number 当前期数
---@field pass number 如果当前是可答题状态，这个返回值有效，返回当前答题正确的数量
---@field needPass number 如果当前是可答题状态，这个返回值有效，返回总共需要正确数量
---@field answerList lanternQuestionAnswer[] 如果当前是已完成答题状态，这个返回值有效 题目与答案
---@field state lanternQuizState 状态

---@class lanternQuestionAnswer
---@field id number 问题id
---@field answer number 答案

---@class lanternQuizSubmitInfo
---@field isFinish number 是否已经完成答题
---@field isRight number 是否答对
---@field pass number 答对数量
---@field awards Award[] 奖励，只有完成答题才可能有值
---@field nextQuestionId number 下一道题的题目id

---@class lanternQuizAwardFlow
---@field ItemId number
---@field Count number
---@field CreateTime number

---活动二 花灯接龙
---@class lanternGroupInfo
---@field activityId number 活动id
---@field startTime number 答题开始时间
---@field endTime number 答题结束时间
---@field receiveStartTime number 活动开始时间
---@field receiveEndTime number 活动结束时间
---@field group lanternGroupMember[] 当前团成员
---@field dailyInviteMax number 每日可邀请的上限
---@field dailyInvite number 今日已经邀请的人数
---@field applyUser number 组队玩家uid
---@field state LanternGroupUserState 玩家状态
---@field canAward boolean 是否能领取奖励
---@field awards Award[] 已领取的奖励(领取奖励之后会有值)
---@field applyListRedPoint boolean 受邀列表红点
---@field productInfo ProductInfo 商品信息
---@field applyUserNickname string

---@class lanternGroupMember
---@field userName string 玩家名
---@field userId string 用户id
---@field roleId string 角色Id
---@field skinId number 皮肤Id
---@field model number 角色形态
---@field headID number 个人头像id
---@field isGetRole boolean 是否赢得雀士


---@class lanternGroupApply
---@field id number 用户id
---@field nickname string 昵称
---@field roleId number 角色Id
---@field skinId number 皮肤Id
---@field profileFrameId number 头像框id
---@field model number 角色形态
---@field headID number 个人头像id
---@field userTag number 用户标签
---@field time number 申请时间

---@class lanternGroupGetUserInfo
---@field id number 用户id
---@field nickname string 昵称
---@field roleId number 角色Id
---@field skinId number 皮肤Id
---@field profileFrameId number 头像框id
---@field model number 角色形态
---@field headID number 个人头像id
---@field userTag number 用户标签
---@field hasInvite boolean 是否已邀请
---@field isMaxInvite boolean 该玩家是否受邀玩家列表已满


--region-----------------------------------------REQ----------------------------
---活动一 灯谜竞猜
--获取活动信息 灯谜竞猜
function M:lanternQuizInfo()
    local data = {activityId = activityId}
    local rspData = {activityId = activityId}
    HttpUtil.MjGamePost("activity/lanternQuizInfo", data, RSP.lanternQuizInfo, rspData)
end

--开始答题/获取答题记录
function M:lanternStartQuiz(quizId,isBack)
    local data = {activityId = activityId,quizId = quizId}
    local rspData = {activityId = activityId,quizId = quizId,isBack = isBack}
    HttpUtil.MjGamePost("activity/lanternStartQuiz", data, RSP.lanternStartQuiz, rspData)
end

--答题
function M:lanternQuizSubmit(quizId,questionId,answerId,quizDay)
    local verifyCode = quizId.."_"..questionId.."_"..quizDay.."_quiz#20250221"
    local verify = csharp.Util.md5(verifyCode)
    local data = {activityId = activityId,quizId = quizId,questionId = questionId,answerId = answerId,quizDay = quizDay,verify = verify}
    HttpUtil.MjGamePost("activity/lanternQuizSubmit", data, RSP.lanternQuizSubmit, data)
end

--奖励记录页
function M:lanternQuizAwardFlow(offset,limit)
    offset = 0
    limit = 50
    local data = {activityId = activityId,offset = offset,limit = limit}
    HttpUtil.MjGamePost("activity/lanternQuizAwardFlow", data, RSP.lanternQuizAwardFlow, data)
end

---活动二 花灯接龙
--获取活动信息 花灯接龙
function M:lanternGroupInfo()
    local data = {activityId = activityId}
    local rspData = {activityId = activityId}
    HttpUtil.MjGamePost("activity/lanternGroupInfo", data, RSP.lanternGroupInfo, rspData)
end

--获取待处理邀请列表
function M:lanternGroupApplyList()
    local data = {activityId = activityId}
    local rspData = {activityId = activityId}
    HttpUtil.MjGamePost("activity/lanternGroupApplyList", data, RSP.lanternGroupApplyList, rspData)
end

--邀请玩家
function M:lanternGroupInvite(inviteUser)
    local data = {activityId = activityId,inviteUser = inviteUser}
    local rspData = {activityId = activityId,inviteUser = inviteUser}
    HttpUtil.MjGamePost("activity/lanternGroupInvite", data, RSP.lanternGroupInvite, rspData)
end

--搜索玩家
function M:lanternGroupGetUser(userId)
    local data = {activityId = activityId,userId = userId}
    local rspData = {activityId = activityId,userId = userId}
    HttpUtil.MjGamePost("activity/lanternGroupGetUser", data, RSP.lanternGroupGetUser, rspData)
end

--处理邀请 applyState 0-拒绝，1-接受
function M:lanternGroupApply(applyUser,applyState)
    local data = {activityId = activityId,applyUser = applyUser,applyState = applyState}
    local rspData = {activityId = activityId,applyUser = applyUser,applyState = applyState}
    HttpUtil.MjGamePost("activity/lanternGroupApply", data, RSP.lanternGroupApply, rspData)
end

--领取待领取的奖励
function M:lanternGroupReceive()
    local data = {activityId = activityId}
    local rspData = {activityId = activityId}
    HttpUtil.MjGamePost("activity/lanternGroupReceive", data, RSP.lanternGroupReceive, rspData)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------

function RSP.lanternGroupInfo(data,req_data)
    ---@type ActivityLanternModel
    local self = _instance
    ---@type lanternGroupInfo
    local lanternGroupInfo = data.data
    ---@type lanternGroupInfo
    self.lanternGroupInfoData = lanternGroupInfo
    Event.Brocast(NetEvt.lanternGroupInfo, data.data, req_data)
end

function RSP.lanternGroupApplyList(data,req_data)
    ---@type ActivityLanternModel
    local self = _instance
    ---@type lanternGroupApply[]
    local lanternGroupApplys = data.data
    ---@type lanternGroupApply[]
    self.lanternGroupApplyDatas = lanternGroupApplys
    Event.Brocast(NetEvt.lanternGroupApplyList, data.data, req_data)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
end

function RSP.lanternGroupInvite(data,req_data)
    ---@type ActivityLanternModel
    local self = _instance


    Event.Brocast(NetEvt.lanternGroupInvite, data.data, req_data)
end

function RSP.lanternGroupGetUser(data,req_data)
    ---@type ActivityLanternModel
    local self = _instance
    ---@type lanternGroupGetUserInfo
    local lanternGroupGetUserInfo = data.data
    ---@type lanternGroupGetUserInfo
    self.lanternGroupGetUserData = lanternGroupGetUserInfo
    Event.Brocast(NetEvt.lanternGroupGetUser, data.data, req_data)
end

function RSP.lanternGroupApply(data,req_data)
    ---@type ActivityLanternModel
    local self = _instance
    Event.Brocast(NetEvt.lanternGroupApply, data.data, req_data)
end

function RSP.lanternGroupReceive(data,req_data)
    ---@type ActivityLanternModel
    local self = _instance
    ---@type Award[]
    local rewards = data.data

    local awardData = rewards[1]
    if awardData.category == EnumDefine.Category.Role then
        local args = {{role_id = awardData.itemId,skin_id = 0,model = 0,is_wake = false}}
        UIHelper.ShowView(UIViewDef.DrawCard,args)
    else
        CommonHelper.ShowReward(rewards)
    end
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:lanternGroupInfo()
    Event.Brocast(NetEvt.lanternGroupReceive, data.data, req_data)
end

function RSP.lanternQuizInfo(data,req_data)
    ---@type ActivityLanternModel
    local self = _instance
    ---@type lanternQuizActivityInfo
    local lanternQuizActivityInfo = data.data
    ---@type lanternQuizActivityInfo
    self.lanternQuizActivityInfo = lanternQuizActivityInfo
    Event.Brocast(NetEvt.lanternQuizInfo, data.data, req_data)
end

function RSP.lanternStartQuiz(data,req_data)
    ---@type ActivityLanternModel
    local self = _instance
    ---@type lanternStartQuizInfo
    local lanternStartQuizInfoData = data.data
    if lanternStartQuizInfoData.stateCode and lanternStartQuizInfoData.stateCode > 0 then
        Event.Brocast(InternalEvt.Return_To_Main)
        return
    end
    ---@type lanternStartQuizInfo
    self.lanternStartQuizData = lanternStartQuizInfoData
    Event.Brocast(NetEvt.lanternStartQuiz, data.data, req_data)
end

function RSP.lanternQuizSubmit(data,req_data)
    ---@type ActivityLanternModel
    local self = _instance
    ---@type lanternQuizSubmitInfo
    local lanternQuizSubmitData = data.data
    if lanternQuizSubmitData.stateCode and lanternQuizSubmitData.stateCode > 0 then
        Event.Brocast(InternalEvt.Return_To_Main)
        return
    end
    ---@type lanternQuizSubmitInfo
    self.lanternQuizSubmitData = lanternQuizSubmitData

    if self.lanternQuizSubmitData.isFinish then

    else

    end

    if self.lanternQuizSubmitData.awards and #self.lanternQuizSubmitData.awards > 0 then
        CommonHelper.ShowReward(self.lanternQuizSubmitData.awards)
        req_data.isGetReward = true
    end
    Event.Brocast(NetEvt.lanternQuizSubmit, data.data, req_data)

end

function RSP.lanternQuizAwardFlow(data,req_data)
    ---@type ActivityLanternModel
    local self = _instance
    ---@type lanternQuizAwardFlow[]
    local recordData = data.data
    ---@type lanternQuizAwardFlow[]
    self.curRecordData = recordData

    --[[if req_data.story ~= 2 then
        CommonHelper.ShowReward(rewards,function()
            UIHelper.ShowView(UIViewDef.MemoryRainMainChange)
        end)
    end]]
   --[[ CommonHelper.ShowReward({[1] = {itemID = 11002, num = 1}},function()
        UIHelper.ShowView(UIViewDef.MemoryRainMainChange)
    end)]]
    Event.Brocast(NetEvt.lanternQuizAwardFlow, data.data, req_data)
end


--endregion--------------------------------------RSP----------------------------
return M