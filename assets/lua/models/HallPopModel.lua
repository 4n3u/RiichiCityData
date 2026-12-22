--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/12/8 17:39:29
    Comment: 
]]
local M = class()
local _instance
--初始化
function M:Init()
    _instance = self
    self.is_auto_pop = false
    self.jump_view_name = ""
    self.pop_customer_win = false
    self.pop_actions = {}
    self.pop_service = false
    self.popEmailLogin = false
end
--清理
function M:Release()
    _instance = nil
end

function M:GetPopEmialLogin()
    local val = csharp.PlayerPrefs.GetInt(PrefsKey.bind_mail_login_change,0)
    return val == 1
end

function M:SetPopEmialLogin(flag)
    local val = flag and 1 or 0
    csharp.PlayerPrefs.SetInt(PrefsKey.bind_mail_login_change,val)
end

function M:SetPopCustomWinShow(flag)
    self.pop_customer_win = flag
end

function M:GetPopCustomWinShow()
    return self.pop_customer_win
end

function M:SetBindMailNotNotice(val)
    local cache_val = val and 1 or 0
    csharp.PlayerPrefs.SetInt(PrefsKey.bind_mail_pop_notice,cache_val)
end

function M:GetBindMailNoticeState()
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.bind_mail_pop_notice,0)
    return state == 0
end


function M:GetBindMailLoginState()
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.bind_mail_login_notice,0)
    return state == 0
end

function M:SetBindMailLoginState(val)
    local cache_val = val and 1 or 0
    csharp.PlayerPrefs.SetInt(PrefsKey.bind_mail_login_notice,cache_val)
end


--公用方法
--%@modle_public_fun
function M:SetJumpViewName(view_name)
    self.jump_view_name = view_name
end

function M:GetJumpViewName()
    return self.jump_view_name
end

function M:GetPopActions()
    return self.pop_actions
end

function M:SetPopActions(pop_actions)
    self.pop_actions = pop_actions
end

--添加到弹窗列表
function M:PushPopAction(action)
    table.insert(self.pop_actions,action)    
end

function M:SetPopService(flag)
    self.pop_service = flag
end

function M:GetPopService()
    return self.pop_service
end

return M
