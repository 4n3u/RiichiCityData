--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2023/04/06 10:43:08
    Comment:      梦狐活动
]]
---@class DreamFoxModel
local M = class()

--网络消息
local RSP = {}
--此模块使用到的事件定义
NetEvt.anniversary3Info             = "anniversary3Info"
NetEvt.anniversary3TaskProgress     = "anniversary3TaskProgress"
NetEvt.anniversary3ReceiveTaskAward = "anniversary3ReceiveTaskAward"
NetEvt.anniversary3ShopInfo         = "anniversary3ShopInfo"
NetEvt.anniversary3ShopBuy          = "anniversary3ShopBuy"
NetEvt.anniversary3LevelInfo        = "anniversary3LevelInfo"
NetEvt.anniversary3DoneLevel        = "anniversary3DoneLevel"
NetEvt.anniversary3UnlockLevel      = "anniversary3UnlockLevel"
NetEvt.anniversary3GameInfo         = "anniversary3GameInfo"
NetEvt.anniversary3GameRank         = "anniversary3GameRank"
NetEvt.anniversary3GameRankAll      = "anniversary3GameRankAll"
NetEvt.anniversary3GameResult       = "anniversary3GameResult"
NetEvt.anniversary3GameBuyAttr      = "anniversary3GameBuyAttr"


InternalEvt.roguelike_game_ctrl      = "roguelike_game_ctrl"
InternalEvt.roguelike_arm_update     = "roguelike_arm_update"
InternalEvt.roguelike_attr_update    = "roguelike_attr_update"
InternalEvt.roguelike_level_up       = "roguelike_level_up"
InternalEvt.roguelike_keep_going     = "roguelike_keep_going"
InternalEvt.roguelike_select_refresh = "roguelike_select_refresh"
InternalEvt.roguelike_select_item    = "roguelike_select_item"
InternalEvt.roguelike_player_die     = "roguelike_player_die"
InternalEvt.roguelike_game_pass      = "roguelike_game_pass"
InternalEvt.roguelike_game_pickfire  = "roguelike_game_pickfire"
InternalEvt.roguelike_player_upattr  = "roguelike_player_upattr"
InternalEvt.roguelike_boss_die       = "roguelike_boss_die"
InternalEvt.roguelike_boss_tip       = "roguelike_boss_tip"

local _instance
--初始化
function M:Init()
    _instance = self
    self:InitCfg()

    self.dreamFoxActId = 282001
    ---@type DreamFoxMainInfo
    self.dreamFoxMainInfo = nil
    ---@type TaskProgress[]
    self.dreamFoxTaskInfos = nil
    ---@type DreamFoxShopInfo[]
    self.dreamFoxShopInfos = nil
    ---@type DreamFoxPlotInfo[]
    self.dreamFoxPlotInfos = nil

    self.gameInfoData = nil
    self.friendRankData = {}
    self.serverRankData = {}

    self.send_to_net_plot_id = nil
    self.send_to_net_fires = nil
end

--清理
function M:Release()
    _instance = nil
end

function M:InitCfg()
    self.plotCfg = {
        [1] = { --序幕 花盆
            id = 1,             --唯一剧情ID
            preFixIds = {},     --前置剧情ID
            plotType = 1,       --剧情类型： -1.结局 1 普通剧情 2.战斗关卡  3.灵火
            plotCoverImgStr = "plot_icon_0",     --剧情封面图片
            storyId = 801001,   --剧情播放ID
            plotName = "act_3anniv_plot_level_name_001", --关卡名多语言
            plotDesc = "act_3anniv_plot_level_sug_001", --关卡名多语言
        },
        [2] = {--第1幕 烟火
            id = 2,
            preFixIds = {1},
            plotType = 1,
            plotCoverImgStr = "plot_icon_1",
            storyId = 801002,
            plotName = "act_3anniv_plot_level_name_002",
            plotDesc = "act_3anniv_plot_level_sug_002",
        },
        [3] = {--第2幕 圣物
            id = 3,
            preFixIds = {2},
            plotType = 1,
            plotCoverImgStr = "plot_icon_2",
            storyId = 801003,
            plotName = "act_3anniv_plot_level_name_003",
            plotDesc = "act_3anniv_plot_level_sug_003",
        },
        [4] = { --第3幕 鼓声
            id = 4,
            preFixIds = {3},
            plotType = 1,
            plotCoverImgStr = "plot_icon_3",
            storyId = 801004,
            plotName = "act_3anniv_plot_level_name_004",
            plotDesc = "act_3anniv_plot_level_sug_004",
        },
        [5] = { --战斗关卡
            id = 5,
            preFixIds = {4},
            plotType = 2,
            plotCoverImgStr = "",
            storyId = 0,
            plotName = "act_3anniv_mg_fight_name_001",
            plotDesc = "",
            stageLevel = 1,
        },
        [6] = { --第4幕 问答
            id = 6,
            preFixIds = {5},
            plotType = 1,
            plotCoverImgStr = "plot_icon_4",
            storyId = 801005,
            plotName = "act_3anniv_plot_level_name_005",
            plotDesc = "act_3anniv_plot_level_sug_005",
        },
        [7] = { --战斗关卡
            id = 7,
            preFixIds = {6},
            plotType = 2,
            plotCoverImgStr = "",
            storyId = 0,
            plotName = "act_3anniv_mg_fight_name_002",
            plotDesc = "",
            stageLevel = 2,
        },
        [8] = { --第5幕 话语
            id = 8,
            preFixIds = {7},
            plotType = 1,
            plotCoverImgStr = "plot_icon_5",
            storyId = 801006,
            plotName = "act_3anniv_plot_level_name_006",
            plotDesc = "act_3anniv_plot_level_sug_006",
        },
        [9] = { --战斗关卡
            id = 9,
            preFixIds = {8},
            plotType = 2,
            plotCoverImgStr = "",
            storyId = 0,
            plotName = "act_3anniv_mg_fight_name_003",
            plotDesc = "",
            stageLevel = 3,
        },
        [10] = { --第6幕 证言
            id = 10,
            preFixIds = {9},
            plotType = 1,
            plotCoverImgStr = "plot_icon_6",
            storyId = 801007,
            plotName = "act_3anniv_plot_level_name_007",
            plotDesc = "act_3anniv_plot_level_sug_007",
        },
        [11] = {--第7.2幕 约定
            id = 11,
            preFixIds = {10},
            plotType = 1,
            plotCoverImgStr = "plot_icon_7-2",
            storyId = 801021,
            plotName = "act_3anniv_plot_level_name_009",
            plotDesc = "act_3anniv_plot_level_sug_009",
        },
        [12] = {    --结局 永世之茧
            id = 12,
            preFixIds = {11},
            plotType = -1,
            plotCoverImgStr = "final_end_top_1",
            storyId = 800801,
            plotName = "",
            plotDesc = "",
        },
        [13] = { --战斗关卡
            id = 13,
            preFixIds = {10},
            plotType = 2,
            plotCoverImgStr = "",
            storyId = 0,
            plotName = "act_3anniv_mg_fight_name_004",
            plotDesc = "",
            stageLevel = 4,
        },
        [14] = {    --第7.1幕 决定
            id = 14,
            preFixIds = {13},
            plotType = 1,
            plotCoverImgStr = "plot_icon_7-1",
            storyId = 801011,
            plotName = "act_3anniv_plot_level_name_008",
            plotDesc = "act_3anniv_plot_level_sug_008",
        },
        [15] = { --战斗关卡
            id = 15,
            preFixIds = {14},
            plotType = 2,
            plotCoverImgStr = "",
            storyId = 0,
            plotName = "act_3anniv_mg_fight_name_005",
            plotDesc = "",
            stageLevel = 5,
        },
        [16] = { --灵火
            id = 16,
            preFixIds = {15},
            plotType = 3,
            plotCoverImgStr = "",
            storyId = 801081,
            plotName = "",
            plotDesc = "",
            stageLevel = 0,
        },
        [17] = { --灵火
            id = 17,
            preFixIds = {15},
            plotType = 3,
            plotCoverImgStr = "",
            storyId = 801082,
            plotName = "",
            plotDesc = "",
            stageLevel = 0,
        },
        [18] = { --第8幕 九尾
            id = 18,
            preFixIds = {16,17},
            plotType = 1,
            plotCoverImgStr = "plot_icon_8",
            storyId = 801012,
            plotName = "act_3anniv_plot_level_name_010",
            plotDesc = "act_3anniv_plot_level_sug_010",
        },
        [19] = { --战斗关卡
            id = 19,
            preFixIds = {18},
            plotType = 2,
            plotCoverImgStr = "",
            storyId = 0,
            plotName = "act_3anniv_mg_fight_name_006",
            plotDesc = "",
            stageLevel = 6,
        },
        [20] = { --灵火
            id = 20,
            preFixIds = {19},
            plotType = 3,
            plotCoverImgStr = "",
            storyId = 801083,
            plotName = "",
            plotDesc = "",
            stageLevel = 0,
        },
        [21] = { --灵火
            id = 21,
            preFixIds = {19},
            plotType = 3,
            plotCoverImgStr = "",
            storyId = 801084,
            plotName = "",
            plotDesc = "",
            stageLevel = 0,
        },
        [22] = { --灵火
            id = 22,
            preFixIds = {19},
            plotType = 3,
            plotCoverImgStr = "",
            storyId = 801085,
            plotName = "",
            plotDesc = "",
            stageLevel = 0,
        },
        [23] = {    --第9.1幕 异变
            id = 23,
            preFixIds = {20,21,22},
            plotType = 1,
            plotCoverImgStr = "plot_icon_9-1",
            storyId = 801013,
            plotName = "act_3anniv_plot_level_name_011",
            plotDesc = "act_3anniv_plot_level_sug_011",
        },
        [24] = {    --第10幕 礼物
            id = 24,
            preFixIds = {23},
            plotType = 1,
            plotCoverImgStr = "plot_icon_10",
            storyId = 801014,
            plotName = "act_3anniv_plot_level_name_013",
            plotDesc = "act_3anniv_plot_level_sug_013",
        },
        [25] = { --战斗关卡
            id = 25,
            preFixIds = {24},
            plotType = 2,
            plotCoverImgStr = "",
            storyId = 0,
            plotName = "act_3anniv_mg_fight_name_007",
            plotDesc = "",
            stageLevel = 7,
        },
        [26] = {    --第11幕 宿命
            id = 26,
            preFixIds = {25},
            plotType = 1,
            plotCoverImgStr = "plot_icon_11",
            storyId = 801015,
            plotName = "act_3anniv_plot_level_name_014",
            plotDesc = "act_3anniv_plot_level_sug_014",
        },
        [27] = {    --第12幕 永远
            id = 27,
            preFixIds = {26},
            plotType = 1,
            plotCoverImgStr = "plot_icon_12",
            storyId = 801016,
            plotName = "act_3anniv_plot_level_name_015",
            plotDesc = "act_3anniv_plot_level_sug_015",
        },
        [28] = {    --结局  她所期待的
            id = 28,
            preFixIds = {27},
            plotType = -1,
            plotCoverImgStr = "final_end_top_4",
            storyId = 800801,
            plotName = "",
            plotDesc = "",
        },
        [29] = {    --结局  狐嫁女
            id = 29,
            preFixIds = {27},
            plotType = -1,
            plotCoverImgStr = "final_end_top_3",
            storyId = 800801,
            plotName = "",
            plotDesc = "",
        },
        [30] = {    --后日读 余音
            id = 30,
            preFixIds = {29},
            plotType = 1,
            plotCoverImgStr = "plot_icon_13",
            storyId = 801099,
            plotName = "act_3anniv_plot_level_name_016",
            plotDesc = "act_3anniv_plot_level_sug_016",
        },
        [31] = {    --结局  勿忘我
            id = 31,
            preFixIds = {30},
            plotType = -1,
            plotCoverImgStr = "final_end_top_5",
            storyId = 800801,
            plotName = "",
            plotDesc = "",
        },
        [32] = {    --第9.2幕 等待
            id = 32,
            preFixIds = {18},
            plotType = 1,
            plotCoverImgStr = "plot_icon_9-2",
            storyId = 801022,
            plotName = "act_3anniv_plot_level_name_012",
            plotDesc = "act_3anniv_plot_level_sug_012",
        },
        [33] = {    --结局  未尽的等待
            id = 33,
            preFixIds = {32},
            plotType = -1,
            plotCoverImgStr = "final_end_top_2",
            storyId = 800801,
            plotName = "",
            plotDesc = "",
        },
    }


    self.battleDataMap = {
        [1] = {
            roleId = 1,
            level = 1,
            map_idx = 1,
            difficulty = 1,
            shop_addition_list = {},
            plotId = 5,
        },
        [2] = {
            roleId = 1,
            level = 2,
            map_idx = 2,
            difficulty = 1,
            shop_addition_list = {},
            plotId = 7,
        },
        [3] = {
            roleId = 1,
            level = 3,
            map_idx = 2,
            difficulty = 1,
            shop_addition_list = {},
            plotId = 9,
        },
        [4] = {
            roleId = 1,
            level = 4,
            map_idx = 2,
            difficulty = 1,
            shop_addition_list = {},
            plotId = 13,
        },
        [5] = {
            roleId = 3,
            level = 5,
            map_idx = 2,
            difficulty = 1,
            shop_addition_list = {},
            plotId = 15,
        },
        [6] = {
            roleId = 2,
            level = 6,
            map_idx = 2,
            difficulty = 1,
            shop_addition_list = {},
            plotId = 19,
        },
        [7] = {
            roleId = 4,
            level = 7,
            map_idx = 1,
            difficulty = 1,
            shop_addition_list = {},
            plotId = 25,
        },
    }

end

--公用方法
--%@modle_public_fun

function M:GetBattlePlotCfg(level)
    return self.battleDataMap[level]
end

function M:GetPlotCfg(cfgId)
    return self.plotCfg[cfgId]
end

function M:GetDreamFoxMainInfo()
    return self.dreamFoxMainInfo
end

function M:GetDreamFoxTaskInfos()
    return self.dreamFoxTaskInfos
end

function M:GetDreamFoxShopInfos()
    return self.dreamFoxShopInfos
end

function M:GetDreamFoxPlotInfos()
    return self.dreamFoxPlotInfos
end

function M:GetPlotLockIdCache()
    return self.lockPlotId
end

function M:SetPlotLockIdCache(lockPlotId)
    self.lockPlotId = lockPlotId
end

function M:GetGameInfoData()
    return self.gameInfoData
end

function M:GetFriendRankData()
    return self.friendRankData
end

function M:GetServerRankData()
   return self.serverRankData 
end

function M:GetDreamFoxFireDesc(fireNum)
    if fireNum == nil then
        return
    end
    local fireStr = ""
    local greyNum = 6
    if fireNum <= 0 then
        greyNum = 5
    else
        for i=1,6 do
            if fireNum <= 10^i then
                greyNum = 6 - i
                break
            end
        end
    end
    for i=1,greyNum do
        fireStr = fireStr .. "0"
    end
    local finalFireNum = string.format("<color=#4B566E>%s</color><color=#C8B284>%s</color>",fireStr,fireNum)
    return finalFireNum
end

function M:OnActivityEnd()
    --CommonHelper.ShowTips(i18NStr.error_code_702)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:CloseAllPanel()
end

function M:DoneFirstEnter()
    csharp.PlayerPrefs.SetInt(PrefsKey.roguelike_game_enter,1)
end

function M:GetIsFirstEnter()
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.roguelike_game_enter,0)
    return state == 0
end


function M:CloseAllPanel()
    UIHelper.HideView(UIViewDef.DreamFoxMain)
    UIHelper.HideView(UIViewDef.DreamFoxPlot)
    UIHelper.HideView(UIViewDef.DreamFoxEndPic)
    UIHelper.HideView(UIViewDef.DreamFoxRule)
    UIHelper.HideView(UIViewDef.DreamFoxShop)

    UIHelper.HideView(UIViewDef.DreamFoxTask)
    UIHelper.HideView(UIViewDef.DreamFoxTips)
end

function M:OnPickFire(level)
    self.pickFireNum = self.pickFireNum or 0
    self.pickFireNum = self.pickFireNum + 1
end

function M:OnPassGame(level)
    --前七关属于剧情关卡
    if level > 7 then
        return
    end

    --剧情解锁
    --self:anniversary3DoneLevel()
    local battleCfg = self:GetBattlePlotCfg(level)
    local dreamFoxPlotInfos = self:GetDreamFoxPlotInfos()
    local plotData = dreamFoxPlotInfos[battleCfg.plotId]
    if plotData and plotData.status == EnumDefine.DreamFoxPlotStatu.Doing then
        self.send_to_net_plot_id = battleCfg.plotId
        self:anniversary3DoneLevel(battleCfg.plotId)
    end

    if plotData then
        print("plotData.status为 ："..plotData.status)
    else
        print("plotData为空！！！")
    end
    --灵火解锁
    self.pickFireNum = self.pickFireNum or 0
    local fireIds = {}
    if level == 5 then
        for i=1,self.pickFireNum do
            if i == 1 then
                table.insert(fireIds,16)
            elseif i == 2 then
                table.insert(fireIds,17)
            end
        end
    elseif level == 6 then
        for i=1,self.pickFireNum do
            if i == 1 then
                table.insert(fireIds,20)
            elseif i == 2 then
                table.insert(fireIds,21)
            elseif i == 3 then
                table.insert(fireIds,22)
            end
        end
    end
    if #fireIds > 0 then
        self.send_to_net_fires = fireIds
        self:anniversary3UnlockLevel(fireIds)
    end
    self.pickFireNum = 0
end

--endregion--------------------------------------REQ---------------------------

---@class DreamFoxMainInfo
---@field redPointTask boolean  红点-任务-日行不怠
---@field redPointLevel boolean  红点-入梦
---@field redPointShop boolean  红点-残魄净化
---@field redPointGame boolean  红点-小游戏
---@field doneRealEnding boolean  是否通关真结局

---@class DreamFoxShopInfo
---@field id number  商品id
---@field product Award  商品内容
---@field payment Award  支付物品
---@field leftNum number  剩余可购买数量
---@field effectiveTime number  可以兑换的时间 0：时间不限制

---@class DreamFoxPlotInfo
---@field id number  关卡id
---@field type number  关卡类型  1,剧情  2,战斗  3,灵火
---@field status TaskStatus  状态 -1 全黑 0 锁定 1 进行中，已解锁 2 已完成未领奖 3 已完成已领奖
---@field openAt number  开放时间
---@field awardList Award[]  关卡奖励

function M:anniversary3Info()
    local data = { activityId = self.dreamFoxActId}
    HttpUtil.MjGamePost("activity/anniversary3Info", data, RSP.anniversary3Info, data)
end

function M:anniversary3TaskProgress(category)
    local data = { activityId = self.dreamFoxActId,category = category}
    HttpUtil.MjGamePost("activity/anniversary3TaskProgress", data, RSP.anniversary3TaskProgress, data)
end

function M:anniversary3ReceiveTaskAward(id,category,rewards)
    local data = { activityId = self.dreamFoxActId,id = id,category = category}
    local req_data = {rewards = rewards,id = id}
    HttpUtil.MjGamePost("activity/anniversary3ReceiveTaskAward", data, RSP.anniversary3ReceiveTaskAward, req_data)
end

function M:anniversary3ShopInfo()
    local data = { activityId = self.dreamFoxActId}
    HttpUtil.MjGamePost("activity/anniversary3ShopInfo", data, RSP.anniversary3ShopInfo, data)
end

function M:anniversary3ShopBuy(id,num,rewards)
    local data = { activityId = self.dreamFoxActId,id = id,num = num}
    HttpUtil.MjGamePost("activity/anniversary3ShopBuy", data, RSP.anniversary3ShopBuy, rewards)
end

function M:anniversary3LevelInfo()
    local data = { activityId = self.dreamFoxActId}
    HttpUtil.MjGamePost("activity/anniversary3LevelInfo", data, RSP.anniversary3LevelInfo, data)
end

--关卡id 解锁分支关卡id 章节id 剧情id 完成剧情方式  2-跳过 3-正常完成
function M:anniversary3DoneLevel(levelId,unlockLevelId,chapterId,storyId,storyDoneType)
    local data = { activityId = self.dreamFoxActId,levelId = levelId,unlockLevelId = unlockLevelId,chapterId = chapterId,storyId = storyId,storyDoneType = storyDoneType}
    HttpUtil.MjGamePost("activity/anniversary3DoneLevel", data, RSP.anniversary3DoneLevel, data)
end

function M:anniversary3UnlockLevel(levelIds)
    local data = { activityId = self.dreamFoxActId,levelIds = levelIds}
    HttpUtil.MjGamePost("activity/anniversary3UnlockLevel", data, RSP.anniversary3UnlockLevel, data)
end

function M:anniversary3GameInfo()
    local data = { activityId = self.dreamFoxActId}
    HttpUtil.MjGamePost("activity/anniversary3GameInfo", data, RSP.anniversary3GameInfo, data)
end

function M:anniversary3GameRank()
    local data = { activityId = self.dreamFoxActId}
    HttpUtil.MjGamePost("activity/anniversary3GameRank", data, RSP.anniversary3GameRank, data)
end

function M:anniversary3GameRankAll()
    local data = { activityId = self.dreamFoxActId}
    HttpUtil.MjGamePost("activity/anniversary3GameRankAll", data, RSP.anniversary3GameRankAll, data)
end

function M:anniversary3GameResult(score,verify,costTime,levelId,difficulty,pass,gainCoins)
    
    local data = { activityId = self.dreamFoxActId,score = score,verify = verify,costTime = costTime,levelId = levelId,difficulty = difficulty,pass = pass,gainCoins = gainCoins}
    HttpUtil.MjGamePost("activity/anniversary3GameResult", data, RSP.anniversary3GameResult, data)
end

function M:anniversary3GameBuyAttr(isReset,attrList)
    local data = { activityId = self.dreamFoxActId,isReset = isReset,attrList = attrList}
    HttpUtil.MjGamePost("activity/anniversary3GameBuyAttr", data, RSP.anniversary3GameBuyAttr, data)
end

function M:anniversary3ReceiveLevelDone()
    local data = { activityId = self.dreamFoxActId}
    HttpUtil.MjGamePost("activity/anniversary3ReceiveLevelDone", data, RSP.anniversary3ReceiveLevelDone, data)
end

--region-----------------------------------------RSP----------------------------
function RSP.anniversary3Info(ret_data,req_data)
    ---@type DreamFoxModel
    local self = _instance
    ---@type DreamFoxMainInfo
    local data = ret_data.data

    --TODO
    self.dreamFoxMainInfo = data

    Event.Brocast(NetEvt.anniversary3Info, ret_data.data, req_data)
    --刷新外部红点
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
end

function RSP.anniversary3TaskProgress(ret_data,req_data)
    ---@type DreamFoxModel
    local self = _instance
    ---@type TaskProgress[]
    local data = ret_data.data

    --TODO
    self.dreamFoxTaskInfos = data

    Event.Brocast(NetEvt.anniversary3TaskProgress, ret_data, req_data)
end

function RSP.anniversary3ReceiveTaskAward(ret_data,req_data)
    local ret_rewards = ret_data.data
    ---@type Award[]
    local rewards  = {}
    ---@param v Award
    for i,v in pairs(ret_rewards or {}) do
        if v.category ~= EnumDefine.Category.Title then
            local reward = {}
            reward.itemID = v.itemId
            reward.num = v.count
            table.insert(rewards,reward)
        end
    end
    if #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
    Event.Brocast(NetEvt.anniversary3ReceiveTaskAward, ret_data, req_data)
    --刷新外部红点
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
end

function RSP.anniversary3ShopInfo(ret_data,req_data)
    ---@type DreamFoxModel
    local self = _instance
    ---@type DreamFoxShopInfo[]
    local data = ret_data.data.products

    --TODO
    self.dreamFoxShopInfos = data

    Event.Brocast(NetEvt.anniversary3ShopInfo, ret_data, req_data)
end

function RSP.anniversary3ShopBuy(ret_data,req_data)
    ---@type DreamFoxModel
    local self = _instance
    if req_data then
        CommonHelper.ShowReward(req_data)
    end
   --[[ local shopItemId = req_data.id
    local shopItemNum = req_data.num
    CommonHelper.ShowReward({[1] = {itemID = shopItemId, num = shopItemNum}})]]
    Event.Brocast(NetEvt.anniversary3ShopBuy, ret_data, req_data)

    --刷新外部红点
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
end

function RSP.anniversary3LevelInfo(ret_data,req_data)
    ---@type DreamFoxModel
    local self = _instance
    ---@type DreamFoxPlotInfo[]
    local data = ret_data.data.levelList
    self.isReceveEndReward = ret_data.data.received
    self.dreamFoxPlotInfos = data

    Event.Brocast(NetEvt.anniversary3LevelInfo, ret_data, req_data)
end

function RSP.anniversary3DoneLevel(ret_data,req_data)
    ---@type DreamFoxModel
    local self = _instance
    self.send_to_net_plot_id = nil
    local newDatas = ret_data.data
    if newDatas then
        for i,data in pairs(newDatas) do
            self.dreamFoxPlotInfos[data.id] = data
        end
    end

    Event.Brocast(NetEvt.anniversary3DoneLevel, ret_data, req_data)
end

--
function RSP.anniversary3UnlockLevel(ret_data,req_data)
    ---@type DreamFoxModel
    local self = _instance

    local levelId = req_data.levelId
    self.send_to_net_fires = nil
    Event.Brocast(NetEvt.anniversary3UnlockLevel, ret_data, req_data)
end

function RSP.anniversary3GameInfo(ret_data,req_data)

    _instance.gameInfoData = ret_data.data
    Event.Brocast(NetEvt.anniversary3GameInfo, ret_data.data, req_data)
end

function RSP.anniversary3GameRank(ret_data,req_data)
    _instance.friendRankData = ret_data.data
    Event.Brocast(NetEvt.anniversary3GameRank, ret_data.data, req_data)
end

function RSP.anniversary3GameRankAll(ret_data,req_data)
    _instance.serverRankData = ret_data.data
    Event.Brocast(NetEvt.anniversary3GameRankAll, ret_data.data, req_data)
end


function RSP.anniversary3GameResult(ret_data,req_data)

    local data = ret_data.data
    if data then
        _instance.gameInfoData.unlockRoles = data.unlockRoles 
    end
    Event.Brocast(NetEvt.anniversary3GameResult, ret_data.data, req_data)
end

function RSP.anniversary3GameBuyAttr(ret_data,req_data)
    _instance.gameInfoData.coins = ret_data.data.coins
    Event.Brocast(NetEvt.anniversary3GameBuyAttr, ret_data.data, req_data)  
end

function RSP.anniversary3ReceiveLevelDone(ret_data,req_data)
    ---@type DreamFoxModel
    local self = _instance
    local reward = ret_data.data
    if reward then
        CommonHelper.ShowReward(reward)
    end
end

--endregion--------------------------------------RSP----------------------------
return M
