--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/04/23 10:43:08
    Comment     : 7日集章卡
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.signPackActivityInfo            = "signPackActivityInfo"
InternalEvt.another_world_stamp_signin = "another_world_stamp_signin"

local _instance
--初始化
function M:Init()
    _instance = self
    self.sign_display_data = nil
    self.page_data = nil
    self.has_pop = false
    self.in_page = false
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:GetIsViewPack()
    local red = csharp.CryptoPrefs.GetInt(PrefsKey.another_world_stamp_val, 0)
    return red == 1
end

function M:SetViewPackDone()
    csharp.CryptoPrefs.SetInt(PrefsKey.another_world_stamp_val, 1)
end

function M:GetSignInDisplayData()
    return self.sign_display_data 
end

function M:SetSignInDisplayData(data)
    self.sign_display_data = data
    if data then
        Event.Brocast(InternalEvt.another_world_stamp_signin,data) 
    end
    if self.has_pop then
        --登录已经弹过了,且不在界面内
        if not self.in_page then
            CommonHelper.ShowReward(self.sign_display_data,nil,"aw_reward_logo")
            self.sign_display_data = nil
        end
    end
end

function M:SetInPage(in_page)
    self.in_page = in_page
end

function M:GetPageData()
    return self.page_data
end

function M:SetPopAld()
    self.has_pop = true
end

--endregion--------------------------------------REQ---------------------------
function M:signPackActivityInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/signPackActivityInfo", data, RSP.signPackActivityInfo, data)
end

--endregion--------------------------------------RSP----------------------------

function RSP.signPackActivityInfo(ret_data,req_data)
    _instance.page_data = ret_data.data
    Event.Brocast(NetEvt.signPackActivityInfo, ret_data.data, req_data) 
end

return M


