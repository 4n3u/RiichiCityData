---@class PassRewardModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.battlePassActivityInfo = "battlePassActivityInfo"
NetEvt.battlePassTaskInfo = "battlePassTaskInfo"
NetEvt.battlePassReceiveTaskAward = "battlePassReceiveTaskAward"
NetEvt.battlePassReceiveLevelAward = "battlePassReceiveLevelAward"
NetEvt.BattlePassCanBuyProduct = "BattlePassCanBuyProduct"
NetEvt.battlePassPackProductInfo = "battlePassPackProductInfo"

InternalEvt.hide_taskRedxx = "hide_taskRedxx"

local curActivityId = 514001

local _instance
--初始化
function M:Init()
    _instance = self
    --self.last_live_id = nil
    self.battlePassTaskInfoData =  {}
    ---@type BattlePassActivityInfo
    self.battlePassActivityInfoData =  {}
    self.passRewardConfigs = {}
    self.curBattlePassTimes = 1 --当前通行证开放期数 目前就是1期
    self.passCollectionRewardLockData = {
        {itemID = 1000706,category = 1,num = 1},
        {itemID = 15218,category = 0,num = 1},
        {itemID = 14352,category = 0,num = 1},
    }

    self.passRewardLockData = {
        {itemID = 10007,category = 0,num = 11},
        {itemID = 32003,category = 0,num = 20},
        {itemID = 32001,category = 0,num = 19},
        {itemID = 10005,category = 0,num = 10},
        {itemID = 10003,category = 0,num = 3},

        {itemID = 10007,category = 0,num = 11},
        {itemID = 32003,category = 0,num = 20},
        {itemID = 32001,category = 0,num = 19},
        {itemID = 10005,category = 0,num = 10},
        {itemID = 10003,category = 0,num = 3},

        {itemID = 1000706,category = 1,num = 1},
        {itemID = 15218,category = 0,num = 1},
        {itemID = 14352,category = 0,num = 1},

        {itemID = 37009,category = 5,num = 1},
        {itemID = 17022,category = 0,num = 1},
        {itemID = 31071,category = 0,num = 10000},
    }
end

--清理
function M:Release()
    _instance = nil
end

function M:GetIsFirstEnter()
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.pass_first_enter,0)
    return state == 0
end

function M:SetFirstEnterDone()
    csharp.PlayerPrefs.SetInt(PrefsKey.pass_first_enter,1)
end

function M:GetCollectionPassRewardShowData()
    return self.passCollectionRewardLockData
end

function M:GetPassRewardShowData()
    return self.passRewardLockData
end

---@return BattlePassActivityInfo
function M:GetBattlePassActivityInfo()
    return self.battlePassActivityInfoData
end

---@return TaskProgress[]
function M:GetBattlePassTaskInfoData(taskType)
    return self.battlePassTaskInfoData[taskType]
end

---@return
function M:GetBattlePassTaskCfg()
    local pass_reward_config = Configuration.pass_reward_config
    self.passRewardConfigs = {}
    for i,cfg in pairs(pass_reward_config) do
        if cfg.times == self.curBattlePassTimes then
            table.insert(self.passRewardConfigs,cfg)
        end
    end
    table.sort(self.passRewardConfigs,function(a, b)
        return a.lv < b.lv
    end)
    local passRewardConfigs = TableUtil.DeepCopy(self.passRewardConfigs or {})
    return passRewardConfigs
end

--[[

--检测活动红点信息
function M:GetAfterSchoolRed()
    local data = self:GetBattlePassActivityInfo()
    local isHaveRed = false
    if data and (data.redPointTask or data.redPointExchange) then
        isHaveRed = true
    end
    return isHaveRed
end

function M:PlayClickAudio()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
end

function M:PlayEffAudio()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_hammer", SoundType.UIBg)
end



function M:PlayActMusic()
    local bg_name = "afterschoolBgm"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_halloween, bg_name, SoundType.back, true)
    end
end
]]

function M:CheckIsActivityEnd(type,isShowTips,isRefesh)
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activityData =  activityModel:GetActivityData(EnumDefine.ActivityType.PassReward)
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

---@return BattlePassLevelInfo
function M:GetPassRewardLvInfo(lv)
    return self.passRewardLvInfoMap[lv]
end

---@return BattlePassProductInfo
function M:GetPassRewardLockData(type)
    local rewardData = nil
    for i,info in pairs(self.battlePassActivityInfoData.productInfo) do
        if info.type == type then
            rewardData = info
            break
        end
    end
    return rewardData
end

function M:IsAdvancePassRewardLock()
    ---@type BattlePassProductInfo
    local info = self:GetPassRewardLockData(EnumDefine.BattlePassProductType.Advanced)
    local info2 = self:GetPassRewardLockData(EnumDefine.BattlePassProductType.Collection)
    if info == nil or info2 == nil then
        return false
    end
    if info.canBuy or info2.canBuy then
        return true
    else
        return false
    end
end

function M:IsCollectionPassRewardLock()
    ---@type BattlePassProductInfo
    local info = self:GetPassRewardLockData(EnumDefine.BattlePassProductType.Collection)
    local info2 = self:GetPassRewardLockData(EnumDefine.BattlePassProductType.Upgrade)
    if info == nil or info2 == nil then
        return false
    end
    if info.canBuy or info2.canBuy then
        return true
    else
        return false
    end
end

function M:IsExtraGiftLock()
    ---@type BattlePassProductInfo
    local info = self:GetPassRewardLockData(EnumDefine.BattlePassProductType.CollectionwithGift)
    local info2 = self:GetPassRewardLockData(EnumDefine.BattlePassProductType.UpgradewithGift)
    local info3 = self:GetPassRewardLockData(EnumDefine.BattlePassProductType.ExtraGift)
    if info == nil or info2 == nil or info3 == nil then
        return false
    end
    if info.canBuy or info2.canBuy or info3.canBuy then
        return true
    else
        return false
    end
end

function M:CloseAllPassRewardPanel()
    UIHelper.HideView(UIViewDef.PassRewardMain)
    UIHelper.HideView(UIViewDef.PassRewardRule)
    UIHelper.HideView(UIViewDef.PassRewardUpPop)
    UIHelper.HideView(UIViewDef.PassRewardUnlock)
    UIHelper.HideView(UIViewDef.PassRewardShow)
    UIHelper.HideView(UIViewDef.PassRewardUpLevel)
end

function M:CheckSelfActivityEnd()
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activityData = activityModel:GetActivityData(EnumDefine.ActivityType.PassReward)
    if activityData == nil then
        local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
        activityModel:activityList()
        self:CloseAllPassRewardPanel()
        CommonHelper.ShowTips(i18NStr.error_code_702)
        return true
    end
    local serverTime = CommonHelper.GetCurrSrvTime()
    local endTime = activityData.endTime
    if serverTime >= endTime then
        local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
        activityModel:activityList()
        self:CloseAllPassRewardPanel()
        CommonHelper.ShowTips(i18NStr.error_code_702)
        return true
    end
    return false
end

function M:CheckActivityEnd(data)
    if not GameModules.CheckHttpCode(data, true) then
        if data.code and data.code == 702 then
            local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
            activityModel:activityList()
            self:CloseAllPassRewardPanel()
        end
        return true
    end
    return false
end

function M:GetBattlePassBackProductData()
    return self.battlePassBackProductData
end

--[[function M:Update()
    --GM 自测
    if csharp.Input.GetKey(csharp.KeyCode.Y) then
        csharp.PlayerPrefs.SetInt("newxxxx",0)
    end
end]]

---@class ProductInfo
---@field itemID number  物品ID
---@field num number  数量
---@field labelType number  参考productLabel
---@field iconType number  参考iconType
---@field productSKU string 商品SKU.对应谷歌或者苹果或者第三方支付的商品实物
---@field currencyID number  货币ID
---@field currencyNum number  货币数量
---@field productID number  商品ID

---@field isExchangeLimit boolean  是否存在兑换限制
---@field secondLabel number  商品标签 参考storeSecond
---@field leftTime number  购买的剩余时间(秒)，为0时不生效
---@field discount number  折扣数量
---@field productPrice number  产品价格 非0时代表 直充 放大100倍
---@field exchangeLeft number  剩余的兑换数量 -1代表无限
---@field isLimit number  是否限定
---@field discountBag SkinDiscountBag[]  享折扣礼包

---@class BattlePassLevelAwardStatus
---@field Lock number  锁定，不可领取
---@field NotReceive number  未领取
---@field Receive number  已领取

---@class BattlePassTaskType
---@field Daily number  每日任务
---@field Weekly number  每周任务
---@field Common number  活动周期任务

---@class BattlePassProductType
---@field Advanced number  进修
---@field Collection number  典藏
---@field Upgrade number  进修升级典藏
---@field Levelup number  等级提升
---@field CollectionwithGift number  购买典藏并加购礼包
---@field UpgradewithGift number  进修升级典藏并加购礼包
---@field ExtraGift number  单独购买加购礼包

---@class BattlePassLevelInfo
---@field level number 等级
---@field commonAwardStatus BattlePassLevelAwardStatus 普通奖励状态
---@field payAwardStatus BattlePassLevelAwardStatus 进阶奖励状态

---@class BattlePassProductInfo
---@field type BattlePassProductType 类型
---@field productID number 商品id
---@field isBuy boolean 是否已购买
---@field canBuy boolean 能否购买
---@field productInfo ProductInfo 商品信息

---@class BattlePassActivityInfo
---@field activityId number 活动ID
---@field startTime number 活动开始时间
---@field endTime number 结束时间
---@field upgradeExp number 提升一级所需经验
---@field weeklyExpLimit number 周经验限制
---@field maxLevel number 最大等级
---@field level number 个人等级
---@field exp number 个人经验
---@field weeklyExp number 周经验
---@field levelAward BattlePassLevelInfo[] 等级奖励信息
---@field productInfo BattlePassProductInfo[] 可购买商品信息
---@field levelRedPoint boolean 等级奖励红点
---@field taskRedPoint boolean 任务红点

--region-----------------------------------------REQ----------------------------

--活动信息主接口
function M:battlePassActivityInfo(activityId)
    if self:CheckSelfActivityEnd() then
        return
    end
    local data = {activityID = curActivityId}
    HttpUtil.MjGamePost("activity/battlePassActivityInfo", data, RSP.battlePassActivityInfo, data)
end

--活动任务信息
---@param type BattlePassTaskType
function M:battlePassTaskInfo(type,activityId)
    if self:CheckSelfActivityEnd() then
        return
    end
    local data = {activityID = curActivityId,type = type}
    HttpUtil.MjGamePost("activity/battlePassTaskInfo", data, RSP.battlePassTaskInfo, data)
end

--领取任务奖励
---@param type BattlePassTaskType
function M:battlePassReceiveTaskAward(type,activityId)
    if self:CheckSelfActivityEnd() then
        return
    end
    local data = {activityID = curActivityId,type = type}
    HttpUtil.MjGamePost("activity/battlePassReceiveTaskAward", data, RSP.battlePassReceiveTaskAward, data)
end

--领取等级奖励
function M:battlePassReceiveLevelAward(activityId)
    if self:CheckSelfActivityEnd() then
        return
    end
    local data = {activityID = curActivityId}
    HttpUtil.MjGamePost("activity/battlePassReceiveLevelAward", data, RSP.battlePassReceiveLevelAward)
end

--检测是否可以购买
function M:battlePassCanBuyProduct(userID,productID,count)
    if self:CheckSelfActivityEnd() then
        return
    end
    local data = {userID = userID,productID = productID,count = count}
    local reqData = {productID = productID,count = count}
    HttpUtil.MjGamePost("activity/BattlePassCanBuyProduct", data, RSP.battlePassCanBuyProduct, reqData)
end

--获得通行证往期皮肤数据
function M:battlePassPackProductInfo()
    if self:CheckSelfActivityEnd() then
        return
    end
    local data = {activityId = curActivityId}
    HttpUtil.MjGamePost("activity/battlePassPackProductInfo", data, RSP.battlePassPackProductInfo, data)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------

function RSP.battlePassActivityInfo(data,req_data)
    ---@type PassRewardModel
    local self = _instance
    ---@type BattlePassActivityInfo
    self.battlePassActivityInfoData = data.data
    self.passRewardLvInfoMap = {}
    local isAdvanceLock = self:IsAdvancePassRewardLock()
    ---@param param BattlePassLevelInfo
    for i,param in pairs(self.battlePassActivityInfoData.levelAward) do
        self.passRewardLvInfoMap[param.level] = param
    end
    for i=1,51 do
        if not self.passRewardLvInfoMap[i] then
            local param = {}
            param.level = i
            if self.battlePassActivityInfoData.level >= i then
                param.commonAwardStatus = EnumDefine.BattlePassLevelAwardStatus.NotReceive
                param.payAwardStatus = isAdvanceLock and EnumDefine.BattlePassLevelAwardStatus.Lock or EnumDefine.BattlePassLevelAwardStatus.NotReceive
            else
                param.commonAwardStatus = EnumDefine.BattlePassLevelAwardStatus.Lock
                param.payAwardStatus = EnumDefine.BattlePassLevelAwardStatus.Lock
            end
            self.passRewardLvInfoMap[param.level] = param
        end
    end
    Event.Brocast(NetEvt.battlePassActivityInfo, data.data, req_data)
end


function RSP.battlePassTaskInfo(data,req_data)
    ---@type PassRewardModel
    local self = _instance
    local taskType = req_data.type
    ---@type TaskProgress[]
    self.battlePassTaskInfoData[taskType] = data.data
    Event.Brocast(NetEvt.battlePassTaskInfo, data.data, req_data)
end

function RSP.battlePassReceiveTaskAward(data,req_data)
    ---@type PassRewardModel
    local self = _instance
    --[[---@type MahjongStoreItemInfo[]
    self.mahjongStoreItemInfoDatas = data.data]]
    local preLevel = data.data and data.data.preLevel or 0
    local curLevel = data.data and data.data.curLevel or 0
    if curLevel > preLevel then
        UIHelper.ShowView(UIViewDef.PassRewardUpPop,curLevel)
    end
    if req_data.type == 1 then
        self.battlePassActivityInfoData.dailyTaskRedPoint = false
    elseif req_data.type == 2 then
        self.battlePassActivityInfoData.weeklyTaskRedPoint = false
    elseif req_data.type == 3 then
        self.battlePassActivityInfoData.commonTaskRedPoint = false
    end
    Event.Brocast(NetEvt.battlePassReceiveTaskAward, data.data, req_data)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    if data.data and data.data.weeklyLimitTips then
        CommonHelper.ShowConfirm1(i18NStr.MANUSCRIPT_WEEKLY_EXP_LIMIT_TOAST, function()
        end)
    end
    self:battlePassActivityInfo()
end

function RSP.battlePassReceiveLevelAward(data,req_data)
    ---@type PassRewardModel
    local self = _instance
    --[[local title_cfg = Configuration.title_config[req_data.itemId]
    if title_cfg == nil then
        CommonHelper.ShowReward({[1] = {itemID = req_data.itemId, num = req_data.count}},function()

        end)
    end]]
    Event.Brocast(NetEvt.battlePassReceiveLevelAward, data.data, req_data)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
end

function RSP.battlePassCanBuyProduct(data,req_data)
    ---@type PassRewardModel
    local self = _instance
    --领取任务奖励成功  显示奖励
    CommonHelper.ShowReward({[1] = {itemID = req_data.award.itemId, num = req_data.award.count}})
    Event.Brocast(NetEvt.battlePassCanBuyProduct, data.data, req_data)
end

function RSP.battlePassPackProductInfo(data,req_data)
    ---@type PassRewardModel
    local self = _instance
    self.battlePassBackProductData = data.data
    Event.Brocast(NetEvt.battlePassPackProductInfo, data.data, req_data)
end

--endregion--------------------------------------RSP----------------------------
return M