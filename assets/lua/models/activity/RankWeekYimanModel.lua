--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/6/12 20:46:47
    Comment: 
]]
---@class RankWeekYimanModel
local M = class()

--网络消息
local RSP = {}
--此模块使用到的事件定义
NetEvt.rankYiMan = "rankYiMan"  --申请播放数据列表
NetEvt.rankYiManLike = "rankYiManLike" --点赞成功
NetEvt.rankYiManSendCoins = "rankYiManSendCoins" --投币成功

InternalEvt.refershVideoData = "refershVideoData"
InternalEvt.forceCloseVideoPanel = "forceCloseVideoPanel"
InternalEvt.playLikeEff = "playLikeEff"
InternalEvt.playCoinEff = "playCoinEff"

---@type RankWeekYimanModel
local _instance
--初始化
function M:Init()
    _instance = self
    ---@type RankYiManInfo[] 役满信息列表
    self.infoList = {}
    self.infoList[3] = {}
    self.infoList[4] = {}
    self.weekEndAt = 0
    self.now = 0
    self.sendCoinsMax = 0
    self.curRankType = 1
    self.contentIDs = {}
    self.curRankData = {}
    self.weekly_report_video = nil
    self:InitData()
end

function M:InitData()
    self.fanTypeToPriority =
    {
        [EMjFangType.fangTypeChunaJiuLianBaoDeng] = 1,
        [EMjFangType.fangTypeDaSiXi] = 2,
        [EMjFangType.fangTypeGuoShiWuShuang13] = 3,
        [EMjFangType.fangTypeSiAnKeDan] = 4,
        [EMjFangType.fangTypeTianHe] = 5,
        [EMjFangType.fangTypeDiHe] = 6,
        [EMjFangType.fangTypeRenHe] = 7,
        [EMjFangType.fangTypeGuoShiWuShuang] = 8,
        [EMjFangType.fangTypeJiuLianBaoDeng] = 9,
        [EMjFangType.fangTypeSiGangZi] = 10,
        [EMjFangType.fangTypeQingLaoTou] = 11,
        [EMjFangType.fangTypeLvYiSe] = 12,
        [EMjFangType.fangTypeXiaoSiXi] = 13,
        [EMjFangType.fangTypeZiYiSe] = 14,
        [EMjFangType.fangTypeDaSanYuan] = 15,
        [EMjFangType.fangTypeSiAnKe] = 16,
    }

    self.fanTypeToImgStr =
    {
        [EMjFangType.fangTypeChunaJiuLianBaoDeng] = {coverImgStr = "rankings_yiman_fengmian_jiubaoliandeng",nameImagStr = "rankings_yiman_paixing_jiulianbaodengcz"},
        [EMjFangType.fangTypeDaSiXi] = {coverImgStr = "rankings_yiman_fengmian_dasixi",nameImagStr = "rankings_yiman_paixing_dasixi"},
        [EMjFangType.fangTypeGuoShiWuShuang13] = {coverImgStr = "rankings_yiman_fengmian_guoshiwushuang",nameImagStr = "rankings_yiman_paixing_guoshiwushuang13"},
        [EMjFangType.fangTypeSiAnKeDan] = {coverImgStr = "rankings_yiman_fengmian_sianke",nameImagStr = "rankings_yiman_paixing_sianke2"},
        [EMjFangType.fangTypeTianHe] = {coverImgStr = "rankings_yiman_fengmian_tianhe",nameImagStr = "rankings_yiman_paixing_tianhe"},
        [EMjFangType.fangTypeDiHe] = {coverImgStr = "rankings_yiman_fengmian_dihe",nameImagStr = "rankings_yiman_paixing_dihe"},
        [EMjFangType.fangTypeGuoShiWuShuang] = {coverImgStr = "rankings_yiman_fengmian_guoshiwushuang",nameImagStr = "rankings_yiman_paixing_guoshiwushuang"},
        [EMjFangType.fangTypeJiuLianBaoDeng] = {coverImgStr = "rankings_yiman_fengmian_jiubaoliandeng",nameImagStr = "rankings_yiman_paixing_jiubaoliandeng"},
        [EMjFangType.fangTypeSiGangZi] = {coverImgStr = "rankings_yiman_fengmian_sigangzi",nameImagStr = "rankings_yiman_paixing_sigangzi"},
        [EMjFangType.fangTypeQingLaoTou] = {coverImgStr = "rankings_yiman_fengmian_qinglaotou",nameImagStr = "rankings_yiman_paixing_qinglaotou"},
        [EMjFangType.fangTypeLvYiSe] = {coverImgStr = "rankings_yiman_fengmian_lvyise",nameImagStr = "rankings_yiman_paixing_lvyise"},
        [EMjFangType.fangTypeXiaoSiXi] = {coverImgStr = "rankings_yiman_fengmian_dasixi",nameImagStr = "rankings_yiman_paixing_xiaosixi"},
        [EMjFangType.fangTypeZiYiSe] = {coverImgStr = "rankings_yiman_fengmian_ziyise",nameImagStr = "rankings_yiman_paixing_ziyise"},
        [EMjFangType.fangTypeDaSanYuan] = {coverImgStr = "rankings_yiman_fengmian_dasanyuan",nameImagStr = "rankings_yiman_paixing_dasanyuan"},
        [EMjFangType.fangTypeSiAnKe] = {coverImgStr = "rankings_yiman_fengmian_sianke",nameImagStr = "rankings_yiman_paixing_sianke"},
    }

    self.likeContentData =
    {
        [100] = {titleImg = "rankings_dianzan_zi_1",emjImg = "rankings_qban_dianzan_1",likeDes = "RANK_YAKUMAN_LIKE_SELECT1"},
        [200] = {titleImg = "rankings_dianzan_zi_2",emjImg = "rankings_qban_dianzan_2",likeDes = "RANK_YAKUMAN_LIKE_SELECT2"},
        [300] = {titleImg = "rankings_dianzan_zi_3",emjImg = "rankings_qban_dianzan_3",likeDes = "RANK_YAKUMAN_LIKE_SELECT3"},
        [400] = {titleImg = "rankings_dianzan_zi_4",emjImg = "rankings_qban_dianzan_4",likeDes = "RANK_YAKUMAN_LIKE_SELECT4"},
    }

    self.yimanNumToImgStr =
    {
        [2] = "rankings_yiman_beishu_2",
        [3] = "rankings_yiman_beishu_3",
        [4] = "rankings_yiman_beishu_4",
        [5] = "rankings_yiman_beishu_5",
        [6] = "rankings_yiman_beishu_6",
    }

    self.likeContentTypeToStr =
    {
        [0] = "RANK_YAKUMAN_COIN_LIKE_TITLE_1",
        [100] = "RANK_YAKUMAN_COIN_LIKE_TITLE_1",
        [200] = "RANK_YAKUMAN_COIN_LIKE_TITLE_2",
        [300] = "RANK_YAKUMAN_COIN_LIKE_TITLE_3",
        [400] = "RANK_YAKUMAN_COIN_LIKE_TITLE_4",
    }
end

function M:GetLikeContentData(conentId)
    return self.likeContentData[conentId]
end

function M:GetFanTypeToPriority(fanType)
    return self.fanTypeToPriority[fanType]
end

function M:GetFanTypeToImgStr(fanType)
    return self.fanTypeToImgStr[fanType]
end

function M:GetYimanNumToImgStr(fanType)
    return self.yimanNumToImgStr[fanType]
end

function M:GetFanTypeByFanList(fanTypeList)
    local maxType
    local showFanType={}
    for i,fanType in pairs(fanTypeList) do
        local type = self.fanTypeToPriority[fanType]
        if maxType then
            if type ~= nil and type < maxType then
                maxType = type
                showFanType = fanType
            end
        else
            maxType = type
            showFanType = fanType
        end
    end
    return showFanType
end

function M:GetFanTypeBgImg(idnex)
    if idnex <= 3 then
        return "rankings_yiman_paiming_"..idnex
    else
        return "rankings_yiman_paiming_4"
    end
end

---@param data RankYiManInfo
function M:GetViedoHotConent(data)
    local maxConentId,maxLikeNum
    for i,rankYiManLikeInfo in pairs(data.likeInfoList) do
        if nil == maxLikeNum then
            maxConentId = rankYiManLikeInfo.contentID
            maxLikeNum = rankYiManLikeInfo.likeCnt
        else
            if rankYiManLikeInfo.likeCnt > maxLikeNum then
                maxConentId = rankYiManLikeInfo.contentID
                maxLikeNum = rankYiManLikeInfo.likeCnt
            end
        end
    end
    if maxLikeNum == 0 then
        maxConentId = 0
    end
    return i18NStr[self.likeContentTypeToStr[maxConentId]]
end

function M:ChangeCurPaipuCollectData(isCollect)
    local playerCount = self:GetCurRankType()
    ---@type RankYiManInfo
    local data = self.infoList[playerCount][self.curSelectPlayVideoIndex]
    data.isCollect = isCollect
    Event.Brocast(InternalEvt.refershVideoData)
end

function M:ChangeCurVideoCoinData(sendCoin)
    local playerCount = self:GetCurRankType()
    ---@type RankYiManInfo
    local data = self.infoList[playerCount][self.curSelectPlayVideoIndex]
    data.sendCoins = data.sendCoins + sendCoin
    data.gainCoins = data.gainCoins + sendCoin
    self.infoList[playerCount][self.curSelectPlayVideoIndex] = data
    Event.Brocast(InternalEvt.refershVideoData)
end

function M:ChangeCurVideoLikeData(cancel,listIndex,likeIndex)
    local playerCount = self:GetCurRankType()
    ---@type RankYiManInfo
    local data = self.infoList[playerCount][listIndex]
    local likeListData = data.likeInfoList[likeIndex]
    local isBeforeHaveLiked = data.likeContentID ~= 0
    --更新本地数据 不申请协议
    if cancel then
        likeListData.likeCnt = likeListData.likeCnt - 1
        data.likeCnt = data.likeCnt - 1
        data.likeContentID = 0
    else
        --如果之前有点赞的，那之前点赞的数据-1，总数量不变
        if isBeforeHaveLiked then
            for i,likeInfo in pairs(data.likeInfoList)do
                if likeInfo.contentID == data.likeContentID then
                    likeInfo.likeCnt = likeInfo.likeCnt - 1
                end
            end
        else
            data.likeCnt = data.likeCnt + 1
        end
        likeListData.likeCnt = likeListData.likeCnt + 1
        data.likeContentID = likeListData.contentID
    end
    self.infoList[playerCount][listIndex] = data
    Event.Brocast(InternalEvt.refershVideoData)
end

function M:GetInfoListData()
    local playerCount = self:GetCurRankType()
    return self.infoList and self.infoList[playerCount] or {}
end

--取得当前播放的是哪个视频Index
function M:GetCurSelectPlayVideoIndex()
    return self.curSelectPlayVideoIndex
end

---@return RankYiManInfo
function M:GetCurVideoData()
    if self.weekly_report_video then return self.weekly_report_video end
    local playerCount = self:GetCurRankType()
    return self.infoList[playerCount][self.curSelectPlayVideoIndex]
end

--周报播放使用独立快照，上榜列表、当前榜单模式和索引保持原有管理方式。
function M:SetWeeklyReportVideoData(data)
    self.weekly_report_video = data
end

---获得役满周榜当前时间戳
function M:GetNowTimer()
    return self.now
end

function M:SetCurRankType(type)
    if self.curRankType ~= type then
        self.load_yiman_infosend = false
    end
    self.curRankType = type
end

function M:GetCurRankType()
    if self.curRankType == 1 or self.curRankType == nil then
        return 4
    else
        return 3
    end
end

---获得役满周榜当前数据缓存
function M:GetCurRankData()
    local curRankType = self:GetCurRankType()
    return self.curRankData[curRankType]
end

function M:ClearCurRankData()
    self.curRankData = {}
end

function M:SetCurVideoData(rankYiManInfo,curSelectPlayVideoIndex)
    self.rankYiManInfo = rankYiManInfo
    self.curSelectPlayVideoIndex = curSelectPlayVideoIndex
end

function M:GetVideoRealNum(num)
    return FormatUtil.NewFormatAmout(num, "w", "y", 1)
end

function M:GetTimeStep(nTime)
    local d, h, m, s
    d = math.floor(nTime / 3600 / 24)
    nTime = nTime - 3600 * 24 * d
    h = math.floor(nTime / 3600)
    nTime = nTime - 3600 * h
    m = math.floor(nTime / 60)
    s = nTime - 60 * m
    return d,h,m,s
end

function M:GetSendRemainTime(endTime)
    --更新界面显示
    local d,h,m = self:GetTimeStep(endTime)
    local time_str = ""
    if d > 0  then
        --显示天数
        time_str = string.format(i18NStr.FR_TIME_DAY,d)
    else
        --显示小时
        if h > 0 then
            time_str = string.format(i18NStr.FR_TIME_HOUR,h)
        else
            --显示分钟
            time_str = string.format(i18NStr.FR_TIME_MIN,m)
        end
    end
    return time_str
end

function M:GetRemainTime(endTime)
    --更新界面显示
    local d,h,m,s = self:GetTimeStep(endTime)
    local time_str = ""
    if d > 0  then
        --显示天数
        time_str = string.format(i18NStr.SHOP_LESS_TIME_1,d,h,m)
    else
        --显示小时
        if m > 0 then
            time_str = string.format(i18NStr.SHOP_LESS_TIME_2,h,m)
        else
            --不足一分钟
            time_str = string.format(i18NStr.SHOP_LESS_TIME_2,h,1)
        end
    end
    return time_str
end

function M:GetRemainTimeTest(endTime)
    --更新界面显示
    local d,h,m,s = self:GetTimeStep(endTime)
    local time_str = ""
    if d > 0  then
        --显示天数
        time_str = string.format(i18NStr.SHOP_LESS_TIME_1,d,h,m)
    else
        --显示小时
        if m > 0 then
            time_str = string.format(i18NStr.SHOP_LESS_TIME_2,h,m)
        else
            --不足一分钟
            time_str = string.format(i18NStr.SHOP_LESS_TIME_2,h,1)
        end
    end
    return time_str..s.."秒"
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
function M:IsLoadYimanDataOver()
    if self.load_yiman_infosend == nil then
        return false
    end
    return self.load_yiman_infosend
end

--region-----------------------------------------REQ----------------------------

function M:rankYiMan(skip, limit,playerCount)
    local playerCount = self:GetCurRankType()
    local data = {skip = skip, limit = limit,playerCount = playerCount}
    HttpUtil.MjGamePost("activity/rankYiMan", data, RSP.rankYiMan, data)
end

---@param id number 视频ID
function M:rankYiManPlay(id)
    local data = {id = id}
    HttpUtil.MjGamePost("activity/rankYiManPlay", data, RSP.rankYiManPlay, data)
end

---@param id number 视频ID
---@param contentID number 内容ID
---@param cancel boolean 是否是取消点赞
---@param listIndex number 点赞的是视频里面的哪条数据
function M:rankYiManLike(id,contentID,cancel,listIndex)
    local data = {id = id,contentID = contentID,cancel = cancel,listIndex = listIndex}
    HttpUtil.MjGamePost("activity/rankYiManLike", data, RSP.rankYiManLike, data)
end

---@param id number 视频ID
---@param coins number 送的猫币数量
function M:rankYiManSendCoins(id,coins)
    local data = {id = id,coins = coins}
    HttpUtil.MjGamePost("activity/rankYiManSendCoins", data, RSP.rankYiManSendCoins, data)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------

---@class RankYiManLikeInfo
---@field contentID number 内容ID
---@field likeCnt number 点赞数

---@class RankYiManInfo
---@field id string 视频ID
---@field userID number 用户ID
---@field nickname string 昵称
---@field roleID number 角色ID
---@field skinID number 皮肤ID
---@field profileFrameId number 头像框ID
---@field model number 角色形态
---@field paiPuNotID string 匿名牌谱id
---@field handID string 小局id
---@field huFang number 胡牌总番数
---@field yiManTimes number 役满倍数
---@field fangList number[] 番型列表
---@field likeInfoList RankYiManLikeInfo[] 点赞详细
---@field likeCnt number 点赞次数
---@field playCnt number 观看次数
---@field gainCoins number 获得到的猫币
---@field gameSecs number 小局时间长 秒数
---@field createAt number 生成时间戳
---@field sendCoins number 玩家已送出的猫币数量
---@field likeContentID number 玩家的点赞内容
---@field hasPlayed boolean 玩家是否播放过，播放过再播放不用调用播放协议了

---@class RankYiManResult
---@field infoList RankYiManInfo[] 役满信息列表
---@field weekEndAt number 本周的结束时间戳
---@field now number 当前的时间戳
---@field sendCoinsMax number 玩家允许送出猫币的最大数量
---@field contentIDs number[] 点赞内容id


function RSP.rankYiMan(ret_data, req_data)
    local self = _instance
    ---@type RankYiManResult
    local rankData = ret_data.data
    self.weekEndAt = rankData.weekEndAt
    self.now = rankData.now
    self.sendCoinsMax = rankData.sendCoinsMax
    self.contentIDs = rankData.contentIDs
    local playerCount = self:GetCurRankType()
    if #self.infoList[playerCount] <= 0 or self.load_yiman_infosend == nil or req_data.skip == 0 or req_data.skip == nil then
        self.infoList[playerCount] = rankData.infoList
        self.load_yiman_infosend = false
    else
        for _, item_data in ipairs(rankData.infoList) do
            table.insert(self.infoList[playerCount], item_data)
        end
    end
    if req_data.limit ~= nil then
        self.load_yiman_infosend = req_data.limit > #rankData.infoList
    else
        self.load_yiman_infosend = true
    end
    local curRankType = self:GetCurRankType()
    self.curRankData[curRankType] = rankData
    Event.Brocast(NetEvt.rankYiMan, rankData, req_data)
end

function RSP.rankYiManPlay(ret_data,req_data)
    local self = _instance
    local isPlaySucess = ret_data.data
    --如果播放成功，此视频id播放不再发送协议
    local playerCount = self:GetCurRankType()
    if isPlaySucess then
        local videoId = req_data.id
        for i,infoData in pairs(self.infoList[playerCount]) do
            if videoId == infoData.id then
                infoData.hasPlayed = true
                infoData.playCnt = infoData.playCnt + 1
            end
        end
        Event.Brocast(InternalEvt.refershVideoData)
    end
end

---@param req_data
function RSP.rankYiManLike(ret_data,req_data)
    local self = _instance
    local isYiManLikeSucess = ret_data.data
    --如果点赞成功，刷新界面
    if isYiManLikeSucess then
        Event.Brocast(NetEvt.rankYiManLike, req_data)
    else
        --TODO

    end
end

---@param req_data RankYiManResult
function RSP.rankYiManSendCoins(ret_data,req_data)
    local self = _instance
    local isCoinsSucess = ret_data.data
    --如果点赞成功，刷新界面
    if isCoinsSucess then
        Event.Brocast(NetEvt.rankYiManSendCoins, ret_data, req_data)
    else
        --TODO

    end
end

--endregion--------------------------------------RSP----------------------------
return M
