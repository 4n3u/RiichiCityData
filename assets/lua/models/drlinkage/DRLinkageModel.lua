---@class DRLinkageModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.drInfo = "drInfo"
NetEvt.drTaskProgress = "drTaskProgress"
NetEvt.drReceiveTaskAward = "drReceiveTaskAward"
NetEvt.drDoneStory = "drDoneStory"
NetEvt.drBackRoomInfo = "drBackRoomInfo"
NetEvt.drSendGift = "drSendGift"
NetEvt.drStoryList = "drStoryList"
NetEvt.drDraw = "drDraw"
NetEvt.drChapterInfo = "drChapterInfo"
NetEvt.drDoneChapter = "drDoneChapter"
NetEvt.drDrawClick = "drDrawClick"

NetEvt.drGameInfo = "drGameInfo"
NetEvt.drGameRank = "drGameRank"
NetEvt.drGameRankAll = "drGameRankAll"
NetEvt.drGameResult = "drGameResult"

InternalEvt.redfershDRRed = "redfershDRRed"
InternalEvt.showBubble = "showBubble"
InternalEvt.showEnd = "showEnd"

InternalEvt.drMusicGameExit = "drMusicGameExit"
InternalEvt.drMusicGameRestart = "drMusicGameRestart"
InternalEvt.drMusicGameContinue = "drMusicGameContinue"
InternalEvt.drMusicGameStart = "drMusicGameStart"
InternalEvt.drMusicGameRefreshModRedPoint = "drMusicGameRefreshModRedPoint"
local _instance
local modelLockSocore ={
    [EnumDefine.DRModType.SuddenDeath]= {lockScore=250000,bonus=1.2},
    [EnumDefine.DRModType.EarlyBird]= {lockScore=330000,bonus=1.2,decay=0.5,outBeat=4},
    [EnumDefine.DRModType.Hidden]= {lockScore=380000,bonus=1.5},
}
--初始化
function M:Init()
    _instance = self
    --self.last_live_id = nil
    self.activityId = 477001

    ---@type drInfo
    self.drInfoData = nil
    ---@type drBackRoomInfo
    self.drBackRoomInfoData = nil
    ---@type drChapterInfo
    self.drChapterInfoData = nil

    self.giftList = {10063,10062,10061,10060}

    self.bulletMap = {10064,10065,10066,10067,10068,10069}

    self.stroyIdMap = {
        [1] = 800501,
        [101] = 800502,
        [103] = 800503,
        [201] = 800504,
        [203] = 800505,
        [301] = 800506,
        [303] = 800507,
        [401] = 800508,
        [403] = 800509,
        [501] = 800510,
        [503] = 800511,
        [601] = 800512,
        [603] = 800513,
        [701] = 800514,
        [10000] = 800515,
    }

    self.buttleStoryIdMap = {
        [10066] = "story_800516",
        [10067] = "story_800517",
        [10068] = "story_800518",
        [10069] = "story_800519",
    }
end

--清理
function M:Release()
    _instance = nil
end

function M:GetDrModUnlockCondition(type)
    return modelLockSocore[type];
end

function M:GetDrMusicEnableMods()
    local mods = {};
    for i, v in pairs(modelLockSocore) do
        if self:GetDrMusicMod(i)==1 then
            table.insert(mods,i);
        end
    end
    return mods;
end

function M:DrMusicModUnlockCheck(score)
    local needUpdate = false;
    for i, v in pairs(modelLockSocore) do
        if score >= v.lockScore and self:GetDrMusicModTips(i)==0 then
            self:SetDrMusicModTips(i,1);
            needUpdate = true;
        end
    end
    if needUpdate then
        Event.Brocast(InternalEvt.drMusicGameRefreshModRedPoint)
    end
end

function M:DrMusicCheckModRedPoint()
    for i, v in pairs(modelLockSocore) do
        if self:GetDrMusicModTips(i)==1 then
            return true
        end
    end
    return false
end

function M:DrMusicReadModRedPoint()
    local needUpdate = false;
    for i, v in pairs(modelLockSocore) do
        if self:GetDrMusicModTips(i)==1 then
            needUpdate = true;
            self:SetDrMusicModTips(i,2);
        end
    end
    if needUpdate then
        Event.Brocast(InternalEvt.drMusicGameRefreshModRedPoint)
    end
end

function M:GetDrMusicScoreRadio()
    local radio = 1
    for i, v in pairs(modelLockSocore) do
        if self:GetDrMusicMod(i)==1 then
            radio = radio*v.bonus;
        end
    end
    return radio
end

function M:GetDrMusicConfig(type)
    return modelLockSocore[type]
end

function M:SetDrMusicModTips(type,state)
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local key = "drMusicModTips_"..type..playerModel:GetUserID();
    csharp.CryptoPrefs.SetInt(key,state)
end

function M:GetDrMusicModTips(type)
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local key = "drMusicModTips_"..type..playerModel:GetUserID();
    return csharp.CryptoPrefs.GetInt(key,0)
end

function M:SetDrMusicMod(type,state)
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local key = "drMusicMod_"..type..playerModel:GetUserID();
    csharp.CryptoPrefs.SetInt(key,state)
end

function M:GetDrMusicMod(type)
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local key = "drMusicMod_"..type..playerModel:GetUserID();
    return csharp.CryptoPrefs.GetInt(key,0)
end

function M:GetStroyNameById(id)
    if self.stroyIdMap[id] then
        return "story_"..self.stroyIdMap[id]
    end
end

function M:GetBulletItemId(id)
    return self.bulletMap[id]
end

function M:GetBulletItemIdMap()
    return self.bulletMap
end

function M:IsBullet(itemId)
    for i,v in pairs(self.bulletMap) do
        if itemId == v then
            return true
        end
    end
    return false
end

function M:GetGiftList()
    return self.giftList
end

---@return drInfo
function M:GetdrInfoData()
    return self.drInfoData
end

---@return TaskProgress[]
function M:GetdrTaskInfoData()
    return self.drTaskInfoData
end

---@return drBackRoomInfo
function M:GetdrBackRoomInfoData()
    return self.drBackRoomInfoData
end

---@return drChapterInfo
function M:GetdrChapterInfoData()
    return self.drChapterInfoData
end

---@return drStoryItem[]
function M:GetDrStoryList()
    return self.drStoryListDatas
end

function M:GetSkipCardEffect()
    local skip_type =  csharp.PlayerPrefs.GetInt(PrefsKey.SKIP_DR_EFFECT, 0)
    return skip_type == 1
end

function M:SetSkipCardEffectType(skip_type)
    csharp.PlayerPrefs.SetInt(PrefsKey.SKIP_DR_EFFECT,skip_type)
end

function M:CancleDrawRed()
    self:drDrawClick()
    self.drInfoData.redPointBackRoom = false
    Event.Brocast(InternalEvt.redfershDRRed)
end

function M:CloseAllPanel()
    UIHelper.HideView(UIViewDef.DRLinkageDraw)
    UIHelper.HideView(UIViewDef.DRLinkageNewButtle)
    UIHelper.HideView(UIViewDef.DRLinkageButtleBag)
    UIHelper.HideView(UIViewDef.DRLinkageGameDiscuss)
    UIHelper.HideView(UIViewDef.DRLinkageGift)
    UIHelper.HideView(UIViewDef.DRLinkageSecretRoom)
    UIHelper.HideView(UIViewDef.DRLinkageGuide)
    UIHelper.HideView(UIViewDef.DRLinkageBack)
    UIHelper.HideView(UIViewDef.DRLinkageTask)
    UIHelper.HideView(UIViewDef.DRLinkageRule)
    UIHelper.HideView(UIViewDef.DRLinkageMain)
end

function M:IsBulletLockedByChapterId(chapterId)
    local bullteId = self.bulletMap[chapterId]
    if bullteId then
        ---@type BagpackModel
        local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
        local bullteNum = bagpackModel:GetItemNum(bullteId)
        if bullteNum and bullteNum > 0 then
            return true
        end
    end
    return false
end

function M:OnActivityEnd()
    --CommonHelper.ShowTips(i18NStr.error_code_702)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:CloseAllPanel()
end

function M:CheckIsActivityEnd(type,isShowTips,isRefesh)
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activityData =  activityModel:GetActivityData(EnumDefine.ActivityType.DRLinkage)
    local endTime
    local serverTime = CommonHelper.GetCurrSrvTime()
    if activityData then
        if type == 1 then
            endTime = activityData.endTime
        elseif type == 2 then
            endTime = activityData.receiveEndTime
        end
        if serverTime > endTime then
            if isShowTips then
                CommonHelper.ShowTips(i18NStr.error_code_702)
            end
            if isRefesh then
                --self:CloseAllFLHSPanel()
                local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
                activityModel:activityList()
            end
            return true
        else
            return false
        end
    else
        if isShowTips then
            CommonHelper.ShowTips(i18NStr.error_code_702)
        end
        if isRefesh then
            --self:CloseAllFLHSPanel()
            local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
            activityModel:activityList()
        end
        return true
    end
end

function M:CheckIsShowExraRole()
    ---@type drBackRoomInfo
    local drChapterInfoData = self:GetdrBackRoomInfoData()
    local roleDatas = drChapterInfoData.roleExploreList
    if roleDatas then
        local data = roleDatas[2]
        if data.roleId == 10021 then
            return false
        else
            return true
        end
    end
    return false
end

function M:ReturnBackActive(charptid)
    if charptid == 1 then

    else

    end
    local charptid = charptid
    local storyName = self:GetStroyNameById(charptid)
    if storyName then
        CommonHelper.PlayStoryByFileName(storyName,function()
            --4.重新打开界面
            --self.uiElemsBinder.animator:Play("打开动效", 0, 0)
        end,true)
    end
end

function M:IsInGmameScene()
    local isRace = false
    if CommonHelper.IsInGameScene() then
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        if game ~= nil then
            local enter_room_data = game:GetEnterRoomData()
            isRace = enter_room_data and (enter_room_data.options.game_play == EnumDefine.GamePlayType.Rank or enter_room_data.options.game_play == EnumDefine.GamePlayType.OneRoundFight or enter_room_data.options.game_play == EnumDefine.GamePlayType.OneRoundFightLobby)
        end
    end
    return isRace
end



---@class drStoryItem
---@field id number  id
---@field unlock boolean  是否解锁

---@class drInfo
---@field redPointTask boolean  红点-每日任务
---@field redPointBackRoom boolean  红点-密室
---@field redPointGame boolean  红点-小游戏
---@field redPointChapter boolean  红点-章节
---@field donestartstory boolean 序章PROLOGUE 是否完成
---@field doneEndstory boolean 结局EPILOGUE 是否完成

---@class drBackRoomInfo
---@field drawCost number  抽奖一次的消耗-黑白熊币
---@field exploreValueMax number  探索值上限-100
---@field explorePointsShowMax number  探索积分展示上限-100
---@field giftList drGift[]  礼物列表
---@field roleExploreList drRoleExplore[]  角色探索进度

---@class drGift
---@field itemId number  礼物id
---@field count number  当前拥有的数量
---@field exploreValue number  对应的探索值，%前面的数字
---@field explorePoints number  探索积分

---@class drRoleExplore
---@field id number  id
---@field roleId number  角色id
---@field progressList commonProgressInfo[]  探索进度
---@field pointsAwardList Award[]  探索积分奖励，为空表示未开启
---@field bulletItemId number  言弹道具id
---@field value number  探索值
---@field points number  探索积分，可能会超过explorePointsShowMax，展示时做处理

---@class commonProgressInfo
---@field id number  id
---@field rate number  进度，%号前面的数字
---@field awardTimes number  领取奖励所需次数/数量
---@field status TaskStatus  当前玩家，任务状态
---@field awardList Award[]  任务奖励

---@class drChapterInfo
---@field chapterList drChapter[]  章列表

---@class drChapter
---@field id number  章id，1-7
---@field status TaskStatus  状态
---@field sectionCount number  总小节数
---@field doneSectionCount number  已完成小节数量
---@field storyList drStoryItem[]
---@field bulletItemId number  言弹道具id，拥有言弹道具才能解锁第2，3小节
---@field awardList Award[]  章奖励


--活动信息主接口
function M:drInfo(activityId)
    activityId = activityId or self.activityId
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/drInfo", data, RSP.drInfo, data)
end

function RSP.drInfo(data,req_data)
    ---@type DRLinkageModel
    local self = _instance
    ---@type drInfo
    self.drInfoData = data.data


    Event.Brocast(NetEvt.drInfo, data.data, req_data)
    Event.Brocast(InternalEvt.redfershDRRed)
end




--每日任务进度, category: 0-每日任务 category:分类，0为每日任务，1-n代表其他分类，比如奇幻无语活动 1代表重要目标任务
function M:drTaskProgress(category,activityId)
    activityId = activityId or self.activityId
    category = category or 0
    local data = {activityId = activityId,category = category}
    HttpUtil.MjGamePost("activity/drTaskProgress", data, RSP.drTaskProgress, data)
end

function RSP.drTaskProgress(data,req_data)
    ---@type DRLinkageModel
    local self = _instance
    ---@type TaskProgress[]
    local taskProgressDatas = data.data
    self.drTaskInfoData = taskProgressDatas

    Event.Brocast(NetEvt.drTaskProgress, data.data, req_data)
end

--任务领取奖励, category: 0-每日任务 1-章节奖励 2-小游戏进度奖励
function M:drReceiveTaskAward(id,category,rewards,activityId)
    activityId = activityId or self.activityId
    local data = {activityId = activityId,id = id,category = category}
    local req_data = {rewards = rewards,id = id}
    HttpUtil.MjGamePost("activity/drReceiveTaskAward", data, RSP.drReceiveTaskAward, req_data)
end

function RSP.drReceiveTaskAward(data,req_data)
    ---@type DRLinkageModel
    local self = _instance
    ---@type Award[]
    local rewards  = {}
    ---@param v Award
    for i,v in pairs(data.data or {}) do
        local reward = {}
        reward.itemID = v.itemId
        reward.num = v.count
        table.insert(rewards,reward)
    end
    CommonHelper.ShowReward(rewards)

    Event.Brocast(NetEvt.drReceiveTaskAward, data.data, req_data)
    self:drInfo()
end

--DR联动活动 - 完成剧情 1.开始剧情  2.通关剧情
--story：剧情编号 如：1.开始剧情  2.通关剧情
function M:drDoneStory(story,activityId)
    activityId = activityId or self.activityId
    local data = {activityId = activityId,story = story}
    HttpUtil.MjGamePost("activity/drDoneStory", data, RSP.drDoneStory, data)
end

function RSP.drDoneStory(data,req_data)
    ---@type DRLinkageModel
    local self = _instance

    Event.Brocast(NetEvt.drDoneStory, data.data, req_data)
end



--DR联动活动 - 密室搜查信息
function M:drBackRoomInfo(activityId)
    activityId = activityId or self.activityId
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/drBackRoomInfo", data, RSP.drBackRoomInfo, data)
end

function RSP.drBackRoomInfo(data,req_data)
    ---@type DRLinkageModel
    local self = _instance
    ---@type drBackRoomInfo
    self.drBackRoomInfoData = data.data

    Event.Brocast(NetEvt.drBackRoomInfo, data.data, req_data)
end



--DR联动活动 - 密室搜查-赠送礼物
--itemId:礼物id   roleExploreId:探索id
function M:drSendGift(roleExploreId,itemId,activityId)
    activityId = activityId or self.activityId
    local data = {activityId = activityId,roleExploreId = roleExploreId,itemId = itemId}
    HttpUtil.MjGamePost("activity/drSendGift", data, RSP.drSendGift, data)
end

function RSP.drSendGift(data,req_data)
    ---@type DRLinkageModel
    local self = _instance

    local resultData = data.data
    local roleExploreId = resultData.roleExploreId --探索ID
    local value = resultData.value --探索值-最新
    local points = resultData.points --探索积分-最新
    local awardList = resultData.awardList --奖励，为空表示此次送礼没有奖励
    local nextPointsAwardList = resultData.nextPointsAwardList --下一次探索积分奖励，为空表示无变化

    local changeValue,changePoints
    ---@param roleExploreData drRoleExplore
    for i,roleExploreData in pairs(self.drBackRoomInfoData.roleExploreList) do
        if roleExploreData.id == roleExploreId then
            if roleExploreData.value ~= value then
                changeValue = value - roleExploreData.value
            end
            if roleExploreData.points ~= points then
                if roleExploreData.points > points then
                    changePoints = (100 - roleExploreData.points) + points
                else
                    changePoints = points - roleExploreData.points
                end
            end
            roleExploreData.value = value
            roleExploreData.points = points
            if nextPointsAwardList and #nextPointsAwardList > 0 then
                roleExploreData.pointsAwardList = nextPointsAwardList
            end
            for i,progressInfo in pairs(roleExploreData.progressList) do
                if value >= progressInfo.rate then
                    progressInfo.status = EnumDefine.TaskStatus.Received
                end
            end
        end
    end
    local isStopAudio = false
    if awardList and #awardList > 0 then
        local reward = awardList[1]
        local isBullet = self:IsBullet(reward.itemId)
        if isBullet then
            if reward.itemId and self.buttleStoryIdMap[reward.itemId] then
                local storyName = self.buttleStoryIdMap[reward.itemId]
                if storyName then
                    isStopAudio = true
                    CommonHelper.PlayStoryByFileName(storyName,function()
                        SoundManager.PlayBgMusic(EnumDefine.SoundName.DylinkageBgm)
                       --[[ local IsInGameScene = self:IsInGmameScene()
                        if IsInGameScene then
                            return
                        end]]
                        UIHelper.ShowView(UIViewDef.DRLinkageNewButtle,reward.itemId)
                    end)
                end
            end
        else
            CommonHelper.ShowReward({[1] = {itemID = awardList[1].itemId, num = awardList[1].count}})
        end

    end
    if changeValue or changePoints then
        if changeValue and changeValue > 0 then
            Event.Brocast(InternalEvt.showBubble,changeValue,1)
        elseif changePoints and changePoints > 0 then
            Event.Brocast(InternalEvt.showBubble,changePoints,2)
        end
    end
    Event.Brocast(NetEvt.drBackRoomInfo)
    Event.Brocast(NetEvt.drSendGift, data.data, req_data,isStopAudio)
    self:drInfo()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
end

--DR联动活动 - 剧情回顾
function M:drStoryList(activityId)
    activityId = activityId or self.activityId
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/drStoryList", data, RSP.drStoryList, data)
end

function RSP.drStoryList(data,req_data)
    ---@type DRLinkageModel
    local self = _instance
    ---@type drStoryItem[]
    self.drStoryListDatas = data.data
    Event.Brocast(NetEvt.drStoryList, data.data, req_data)
end



--DR联动活动 - 密室搜查-扭蛋机抽奖
--num:抽奖次数
function M:drDraw(num,activityId)
    activityId = activityId or self.activityId
    local data = {activityId = activityId,num = num}
    HttpUtil.MjGamePost("activity/drDraw", data, RSP.drDraw, data)
end

function RSP.drDraw(data,req_data)
    ---@type DRLinkageModel
    local self = _instance

    Event.Brocast(NetEvt.drDraw, data.data, req_data)
    self:drInfo()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
end




--DR联动活动 - 对局论破-章节信息
function M:drChapterInfo(activityId)
    activityId = activityId or self.activityId
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/drChapterInfo", data, RSP.drChapterInfo, data)
end

function RSP.drChapterInfo(data,req_data)
    ---@type DRLinkageModel
    local self = _instance
    ---@type drChapterInfo
    self.drChapterInfoData = data.data

    Event.Brocast(NetEvt.drChapterInfo, data.data, req_data)
end



--DR联动活动 - 对局论破-完成章节，每完成一小节请求一次
function M:drDoneChapter(chapterId,storyId,activityId)
    activityId = activityId or self.activityId
    local data = {activityId = activityId,storyId = storyId,chapterId = chapterId}
    HttpUtil.MjGamePost("activity/drDoneChapter", data, RSP.drDoneChapter, data)
end

--音游信息主接口
function M:drGameInfo(activityId)
    activityId = activityId or self.activityId
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/drGameInfo", data, RSP.drGameInfo, data)
end

function M:drGameRank(activityId)
    activityId = activityId or self.activityId
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/drGameRank", data, RSP.drGameRank, data)
end

function M:drGameRankAll(activityId)
    activityId = activityId or self.activityId
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/drGameRankAll", data, RSP.drGameRankAll, data)
end

function M:drGameResult(activityId,score)
    local verifyKey = "2D4vHohDNZ02L7NL5WGJ";
    activityId = activityId or self.activityId
    local verifyCode = csharp.Util.md5(score.."_"..verifyKey);
    local verify = score.."_"..csharp.Util.md5(verifyCode);
    local data = {activityId = activityId,verify=verify}
    HttpUtil.MjGamePost("activity/drGameResult", data, RSP.drGameResult, data)
end

---@class drGameInfo
---@field score number
---@field allTimes number
---@field progressList commonProgressInfo[]

function RSP.drGameInfo(data,req_data)
    ---@type DRLinkageModel
    local self = _instance
    ---@type drGameInfo
    self.drGameInfoData = data.data
    Event.Brocast(NetEvt.drGameInfo, data.data, req_data)
end

---@class DRcommonGameRankItem
---@field userId number
---@field nickname string
---@field rank number
---@field score number
---@field rawScore number
---@field roleId number

---@class DRcommonGameRank
---@field score number
---@field beyondRatio number
---@field friendList DRcommonGameRankItem[]

function RSP.drGameRank(data,req_data)
    ---@type DRLinkageModel
    local self = _instance
    ---@type DRcommonGameRank
    self.drGameRankData = data.data
    Event.Brocast(NetEvt.drGameRank, data.data, req_data)
end

function RSP.drGameRankAll(data,req_data)
    ---@type DRLinkageModel
    local self = _instance
    ---@type DRcommonGameRankItem[]
    self.drGameRankAllData = data.data
    Event.Brocast(NetEvt.drGameRankAll, data.data, req_data)
end

function RSP.drGameResult(data,req_data)
    ---@type DRLinkageModel
    local self = _instance
    Event.Brocast(NetEvt.drGameResult, data.data, req_data)
end



function RSP.drDoneChapter(data,req_data)
    ---@type DRLinkageModel
    local self = _instance
    local rewardData = data.data
    local rewardListData = {}
    if rewardData and #rewardData > 0 then
        for i,v in pairs(rewardData) do
            local isBullet = self:IsBullet(v.itemId)
            if not isBullet and v.category ~= EnumDefine.Category.Title then
                local rewardData = {}
                rewardData.itemID = v.itemId
                rewardData.num = v.count
                table.insert(rewardListData,rewardData)
            end
        end
    end
    if #rewardListData > 0 then
        CommonHelper.ShowReward(rewardListData)
    end
    self:drChapterInfo()
    Event.Brocast(NetEvt.drDoneChapter, data.data, req_data)
end

function M:drDrawClick(activityId)
    activityId = activityId or self.activityId
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/drDrawClick", data, RSP.drDoneChapter, data)
end

function RSP.drDrawClick(data,req_data)
    ---@type DRLinkageModel
    local self = _instance


    Event.Brocast(NetEvt.drDrawClick, data.data, req_data)
end

--endregion--------------------------------------RSP----------------------------
return M