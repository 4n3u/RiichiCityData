-- 渠道定义
Channel = {}
local this = Channel

ChannelName = {
    default = "default",
    office = "office",
    steam = "steam",
    stove = "stove",
    qooapp = "qooapp",
    epic = "epic",
    dmm = "dmm",
    onestore = "onestore",
}

--[[
    key: (wangba/xiaomi) 用于热更

    value: platform: 用于登录 fast:快速登录 目前只有快速登录的code 在这里单独配置, 其他统一使用从安卓工程传入的code
                    this.account.channelId = Channel.current.platform.fast.code
]]
-- 渠道

--上传用户信息接口()
local uploadUserInfo = {
}

local pay_sdk_type = 
{
    google = 1,
    apple = 2
}
--[[
    渠道的一些配置（对应渠道的快速登录跟对应渠道配置一致）
    pay_mode 使用的都是2， 本地sdk支付
    loginsdkbtn = "OppoLogin": 登录界面显示sdk登录调用对应的本地方法名称
    loginqqbtn = true: 登录界面显示qq登录
    loginweixinbtn = true: 登录界面显示微信登录
    fl_account_type = fl_oppo: 快速登录，用的账号类型,如果配置则表示改渠道支持快速登录


    oppo/oppoad， 马甲包，因为支付登录的key 和秘钥不同，所以是对应不同的pay_sdk_type
]]
local channle_cfg_info = {
    google = {pay_type = pay_sdk_type.google, pay_call = "GooglePay", loginsdkbtn = "GoogleLogin", account_type = "google"},
    apple = {pay_type = pay_sdk_type.apple, pay_call = "ApplePay", loginsdkbtn = "AppleLogin", account_type = "apple"},
    default = {
        pay_type = pay_sdk_type.qianyu,
        pay_call = "QyPay",
        --loginqqbtn = true,
        --loginweixinbtn = true,
        account_type = "test",
        --fl_account_type = "fastlogin"
    }
}

-- 当前渠道包的一些配置
local current = {}
this.current = current

local Application = UnityEngine.Application
local RuntimePlatform = UnityEngine.RuntimePlatform
--const.os_type
if Application.isEditor then
    current.ostype = const.os_type.win
    --test shop
    --current.ostype = const.os_type.android
elseif Application.platform == RuntimePlatform.Android then
    current.ostype = const.os_type.android
elseif Application.platform == RuntimePlatform.WebGLPlayer then
    current.ostype = const.os_type.webgl
elseif Application.platform == RuntimePlatform.WindowsPlayer then
    current.ostype = const.os_type.win
elseif Application.platform == RuntimePlatform.OSXPlayer then
    current.ostype = const.os_type.mac
elseif Application.platform == RuntimePlatform.IPhonePlayer then
    current.ostype = const.os_type.ios
elseif Application.platform == RuntimePlatform.LinuxPlayer then
    current.ostype = const.os_type.linux
else
    current.ostype = const.os_type.ios
end
current.osName = const.os_type_name[current.ostype]
local channle_cfg = channle_cfg_info["default"]
current.channle_cfg = channle_cfg
if channle_cfg ~= nil then
    current.pay_type = channle_cfg.pay_type
end
current.ChannelCode = AppInfo.ChannelCode

log("Channel current = %s", TableUtil.ToString(current))
