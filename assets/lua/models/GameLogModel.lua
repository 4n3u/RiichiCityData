--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/3/16 12:15:00
    Comment: 游戏打打点模块
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义

--流水id
--[[
    id对应的参数
    ShowView: {name:界面名称}
    ClickBtn：{name:按钮名称}
]]
EnumDefine.LogEventID = {
    StartUp = 1, --启动
    ShowView = 2, --打开界面
    ClickBtn = 3, --点击登录按钮
    StartGuide = 4, --开始新手引导
    FinishGuide = 5, --完成新手引导
    StartCharge = 6, --购买一番券
    ChargeFail = 7,--暂时失败的都归为取消
    ChargeSuccess = 8,--充值成功
    CreateBuild = 9, --创建自建赛
    CreateBuildSuccess = 10, --创建自建赛成功

    ViewGameLogEVD = 11,  -- 点击牌谱
    ViewGameWatchEVD = 12,-- 点击观战
    SendEmojiEVD = 13,    -- 发表情
    charge_try_day="charge_try_day",--点击购买
    charge_try_day_user="charge_try_day_user",--每日点击
    in_app_purchase_user="in_app_purchase_user",--完成支付
    in_app_purchase_user_day1="in_app_purchase_user_day1",--完成支付
    in_app_purchase_user_day3="in_app_purchase_user_day3",--完成支付
    in_app_purchase_user_day7="in_app_purchase_user_day7",--完成支付
}

--[[
    流水记录的按钮名称
]]
EnumDefine.LogBtnID = {

    --登录界面
    LoginAuto = 1, --自动登录
    LoginApple = 2,--苹果登录
    LoginGoogle = 3, --谷歌登录
    LoginFaceBook = 4,--facebook
    LoginTwitter = 5,
    LoginGuest = 6,
    LoginEmail = 7,
    LoginLine = 8,
    EmailRegist = 9,
    LoginSteam = 10,
    LoginStove = 11,

    --大厅
    HallTournament = 201,--大会战
    HallStage = 202, --段位战
    HallActivity = 203, --活动中心
    HallShop = 204, --商店
    HallBagpack = 205, --背包
    HallWatch = 206, --观战
    HallLog = 207, --牌谱
    HallDraw = 208, --抽卡
    HallNotice = 209, --邮箱公告
    HallSetting = 210, --设置

    --Common一些共用的UI
    Head = 301, --头像，包括大厅和玩牌房间内
    Tick = 302, --一番券
    Coin = 303, --猫头鹰

    --段位场
    StartRank = 401, --开始匹配
    CancleRank = 402, --取消匹配

    --官方赛
    StartOffice = 501,
    CancleOffice = 502,
    AgainOffice = 503, --再次参赛

    --打开福利点数信息
    WelfarePointTip = 601 
}

--[[
    流水记录的界面id
]]
EnumDefine.LogViewID = {
    Login = 1, --登录界面
    Hall = 2, --大厅
}

local _instance
--初始化
function M:Init()
    _instance = self
    local common_data = {}
    local __topic__ = "dev"
    if AppInfo.Environment == EnvType.PROD then
        __topic__ = "release"
    end
    self.__topic__ = __topic__

    common_data.client_ver = AppInfo.GetFullVersion()
    local os = "windows"
    local platform = "3"
    local ostype = Channel.current.ostype
    if ostype == const.os_type.win then
        os = "windows"
        platform = "3"
    elseif ostype == const.os_type.android then
        os = "android"
        platform = "1"
    elseif ostype == const.os_type.ios then
        os = "ios"
        platform = "2"
    elseif ostype == const.os_type.mac then
        os = "mac"
        platform = "5"
    elseif ostype == const.os_type.linux then
        os = "linux"
        platform = "6"
    end
    common_data.os = os
    common_data.platform = platform
    common_data.os_ver = csharp.SystemInfo.deviceModel or ""
    common_data.device_id = csharp.SystemInfo.deviceUniqueIdentifier
    common_data.adjust_id = AdjustAdapter.GetAdid()
    common_data.channel = AppInfo.Channel
    self.common_data = common_data
    self.cache_common_data_queue = Queue.new()
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

--region-----------------------------------------REQ----------------------------
function M:logEvent(eventId, param)
    -- if param == nil then
    --     param = 
    --     {
    --         device_id = NativeHelper.GetDeviceId(),
    --         platform = Channel.current.osName
    --     }
    -- else
    --     param.device_id = NativeHelper.GetDeviceId()
    -- end
    -- local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    -- if loginModel:IsLogin() then
    --     param.user_id = loginModel:GetUserID()
    -- end
    -- local data = {eventId = eventId, param = Json.encode(param)}
    -- HttpUtil.MjGamePost("flow/logEvent", data, RSP.logEvent, data)
end


local function send_finish_fun(data)
    --发送完成后回收
    if _instance ~= nil then
        _instance.cache_common_data_queue:EnQueue(data)
    end
end

local function get_common_data()
    local common_data = _instance.cache_common_data_queue:DeQueue()
    if common_data == nil then
        common_data = TableUtil.CloneTable(_instance.common_data)
    end
    return common_data
end

function M:GetCacheFlowData()
    local data = self.cache_common_data_queue:DeQueue()
    if data == nil then
        local log_data = TableUtil.CloneTable(self.common_data)
        local user_id
        local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
        if loginModel:IsLogin() then
            user_id = loginModel:GetUserID()
        end
        if user_id ~= nil then
            log_data.user_id = tostring(user_id)
        end
        
    
        -- for _, k in ipairs(cfg_keys) do
        --     if _ == 5 and param5 ~= nil and config[k] == "%s" then
        --         --支持最后一个参数
        --         log_data[k] = tostring(param5)
        --     else
        --         log_data[k] = config[k]
        --     end
        -- end
    
        data = {}
        data.__topic__  = self.__topic__ 
        data.__logs__ = {[1] = log_data}
    else
        local user_id
        local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
        if loginModel:IsLogin() then
            user_id = loginModel:GetUserID()
        end
        if user_id ~= nil then
            data.__logs__[1].user_id = tostring(user_id)
        end
    end
    if data.__logs__[1].adjust_id == nil then
        data.__logs__[1].adjust_id = AdjustAdapter.GetAdid()
    end

   return data
end

--[[
新的阿里云log 打点
__topic__: 主题 可以用为区分环境 dev,pre,release
client_ver: 客户端版本号
f1: 对应产品文档中的F1
f2: 对应产品文档中的F2
f3: 对应产品文档中的F3
f4: 对应产品文档中的F4
f5: 对应产品文档中的F5
os: 手机系统 android，ios， windows等
os_ver: 手机系统版本
device_id: 设备id
platform: 对应产品的统计维度-客户端平台（1,2,3）： 1. Android 2. IOS 3. PC
user_id: 玩家uid

url:https://hwmaj-client.ap-northeast-1.log.aliyuncs.com/logstores/flow-log/track
]]
local flow_log_url = "https://hwmaj-client.ap-northeast-1.log.aliyuncs.com/logstores/flow-log/track"
local header = {["x-log-apiversion"] = "0.6.0"}
--[[
    key:配置表里面定义好的key
]]
local cfg_keys = { "f1", "f2", "f3", "f4", "f5"}
function M:flowLog(key, param5, param4, param3, param2, param1)
    log("flowLog %s",key)
    local config = Configuration.client_log_config[key]
    if config == nil then
        logWarn("flowLog key not exist %s", key)
        return
    end
    local data = self:GetCacheFlowData()
    local log_data = data.__logs__[1]
    -- local user_id
    -- local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    -- if loginModel:IsLogin() then
    --     user_id = loginModel:GetUserID()
    -- end
    -- log_data.user_id = user_id

    for _, k in ipairs(cfg_keys) do
        if config[k] == "0.0" then
            config[k] = "0";
        end
        log_data[k] = config[k];
    end
    --支持参数
    if param5 ~= nil and config.f5 == "%s" then
        log_data["f5"] = tostring(param5)
    end
    if param4 ~= nil and config.f4 == "%s" then
        log_data["f4"] = tostring(param4)
    end
    if param3 ~= nil and config.f3 == "%s" then
        log_data["f3"] = tostring(param3)
    end
    if param2 ~= nil and config.f2 == "%s" then
        log_data["f2"] = tostring(param2)
    end
    if param1 ~= nil and config.f1 == "%s" then
        log_data["f1"] = tostring(param1)
    end

    -- local data = {}
    -- data.__topic__  = self.__topic__ 
    -- data.__logs__ = {[1] = log_data}
    
    HttpUtil.PostByJson(flow_log_url, data, RSP.flowLog,header,true, send_finish_fun)
end
--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.logEvent(data, req_data)

end

function RSP.flowLog(request, params, params2, params3, url, with_net_error)
    --print("flowLogRSp ",request.isHttpError,request.isNetworkError,request.error,with_net_error,url);
    if not GameModules.CheckHttpReq(request, false) then
        log("flowLog error= %s====%s", request.error, url)
    end
end
--endregion--------------------------------------RSP----------------------------
return M
