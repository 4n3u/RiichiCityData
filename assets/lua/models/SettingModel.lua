--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2023/5/24 14:26:42
    Comment: 
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
InternalEvt.userSetting                = "userSetting"
InternalEvt.updateUserSetting          = "updateUserSetting"
InternalEvt.updateLiveModelSetting     = "updateLiveModelSetting"
InternalEvt.taiwan_rank_setting_update = "taiwan_rank_setting_update"
NetEvt.updateClubSetting               = "updateClubSetting"

local _instance
--初始化
function M:Init()
    _instance                = self
    self.privacy_set         = false
    self.live_model_setting  = nil    --主播模式设置
    self.subway_setting      = nil
    self.baopai_setting      = nil
    self.tingpai_setting     = nil
    self.tongpai_setting     = nil
    self.wuyi_setting        = nil
    self.tingpai_yi_setting  = nil
    self.tingpai_fan_setting = nil
    self.club_invite_setting = nil
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun
function M:GetLogPrivacySet()

    return self.privacy_set
end

function M:SetLogPrivacySet(val)
    self.privacy_set = val
end

--主播模式是否开启
function M:GetIsOpenLiveModel()
    local cfg = self:GetLiveModelSetting()
    return cfg.global
end

function M:GetIsShowLiveTag()
    local tag_open = self:GetLiveModelSettingTakeEffect(EnumDefine.LiveType.LiveTag)
    return tag_open
end

--主播模式设置
function M:GetLiveModelSetting()
    if self.live_model_setting == nil then
        local str = csharp.PlayerPrefs.GetString(PrefsKey.LIVE_MODEL_SET_CFG,"")
        if str == "" then
            --set默认值
            self.live_model_setting = { 
                global = false,
                settings = {
                    [EnumDefine.LiveType.LiveTag]      = true,
                    [EnumDefine.LiveType.PersonalInfo] = true,
                    [EnumDefine.LiveType.Game]         = true,
                    [EnumDefine.LiveType.Friend]       = true,
                    [EnumDefine.LiveType.Watch]        = true,
                    [EnumDefine.LiveType.Log]          = true,
                    [EnumDefine.LiveType.Rank]         = true,
                }}
        else
            local tb = Json.decode(str)
            self.live_model_setting = tb
        end
    end
    return self.live_model_setting
end

--设置主播模式
function M:UpdateLiveModelSetting(idx,flag)
    if self.live_model_setting == nil then 
        self.live_model_setting = self:GetLiveModelSetting()
    end
    if idx == 0 then
        self.live_model_setting.global= flag
    else
        self.live_model_setting.settings[idx] = flag
    end
    local str = Json.encode(self.live_model_setting)
    csharp.PlayerPrefs.SetString(PrefsKey.LIVE_MODEL_SET_CFG,str)
    CommonHelper.RefreshGameTag()
    Event.Brocast(InternalEvt.updateLiveModelSetting,self.live_model_setting)
end

--获取主播模式的某个设置状态(只考虑设置状态)
function M:GetLiveModelSettingState(live_type)
    if live_type == nil then
        logError("set type args is nill!!!")
        return false
    end
    local cfg = self:GetLiveModelSetting()
    if live_type == 0 then
        return cfg.global
    end
    if cfg.settings[live_type] == nil then
        return false
    end
    return cfg.settings[live_type]
end

--获取主播模式是否生效(考虑全局开关)
function M:GetLiveModelSettingTakeEffect(live_type)
    if live_type == nil then
        logError("set type args is nill!!!")
        return false
    end
    local cfg = self:GetLiveModelSetting()
    if live_type == 0 then
        return cfg.global
    end
    if cfg.settings[live_type] == nil then
        return false
    end
    return cfg.settings[live_type] and cfg.global
end

function M:GetSubWayDisplaySetting()
    local str = csharp.PlayerPrefs.GetString(PrefsKey.SUBWAY_DISPLAY_SET_CFG,"")
    if str == "" then
        self.subway_setting = {
            state = false,
            tag = true,
            mine = true
        }
    else
        local tb = Json.decode(str)
        if tb.tag == nil then
            tb.tag = true
        end
        if tb.mine == nil then
            tb.mine = true
        end
        self.subway_setting = tb
    end
    return self.subway_setting
end

function M:UpdateSubWayDisplaySetting(state)
    if self.subway_setting == nil then 
        self.subway_setting = self:GetSubWayDisplaySetting()
    end
    self.subway_setting.state = state
    local str = Json.encode(self.subway_setting)
    csharp.PlayerPrefs.SetString(PrefsKey.SUBWAY_DISPLAY_SET_CFG,str)
    CommonHelper.RefreshGameTag()
end

function M:UpdateSubWayTagSetting(state)
    if self.subway_setting == nil then 
        self.subway_setting = self:GetSubWayDisplaySetting()
    end
    self.subway_setting.tag = state
    local str = Json.encode(self.subway_setting)
    csharp.PlayerPrefs.SetString(PrefsKey.SUBWAY_DISPLAY_SET_CFG,str)
    CommonHelper.RefreshGameTag()
end

function M:UpdateSubWaySelfSetting(state)
    if self.subway_setting == nil then 
        self.subway_setting = self:GetSubWayDisplaySetting()
    end
    self.subway_setting.mine = state
    local str = Json.encode(self.subway_setting)
    csharp.PlayerPrefs.SetString(PrefsKey.SUBWAY_DISPLAY_SET_CFG,str)
end

function M:GetIsShowSubWayTag()
    local set = self:GetSubWayDisplaySetting()
    return set.state and set.tag
end

---宝牌设置
function M:GetBaoPaiSetting()
    if self.baopai_setting == nil then
        local str = csharp.PlayerPrefs.GetString(PrefsKey.BAOPAI_SET_CFG,"")
        if str == "" then
            self.baopai_setting = {
                type = 1,
            }
        else
            local tb = Json.decode(str)
            self.baopai_setting = tb
        end
    end
    return self.baopai_setting
end

function M:SetBaoPaiSetting(set_type)
    self.baopai_setting = self:GetBaoPaiSetting()
    self.baopai_setting.type = set_type
    local str = Json.encode(self.baopai_setting)
    csharp.PlayerPrefs.SetString(PrefsKey.BAOPAI_SET_CFG,str)
    GameParam.BaoPaiTipType = set_type
    Event.Brocast(InternalEvt.on_update_baopaidisplay_set,set_type)
end

---听牌设置
function M:GetTingPaiSetting()
    if self.tingpai_setting == nil then
        local str = csharp.PlayerPrefs.GetString(PrefsKey.TINGPAI_SET_CFG,"")
        if str == "" then
            self.tingpai_setting = {
                type = 1,
            }
        else
            local tb = Json.decode(str)
            self.tingpai_setting = tb
        end
    end
    return self.tingpai_setting
end

function M:SetTingPaiSetting(ting_type)
    self.tingpai_setting = self:GetTingPaiSetting()
    self.tingpai_setting.type = ting_type
    local str = Json.encode(self.tingpai_setting)
    csharp.PlayerPrefs.SetString(PrefsKey.TINGPAI_SET_CFG,str)
    GameParam.TingPaiTipFlag = ting_type == 1
    Event.Brocast(InternalEvt.on_update_tingpai_display_set,ting_type == 1)
end

---同牌设置
function M:GetTongPaiSetting()
    if self.tongpai_setting == nil then
        local str = csharp.PlayerPrefs.GetString(PrefsKey.TONGPAI_SET_CFG,"")
        if str == "" then
            self.tongpai_setting = {
                type = 1,
            }
        else
            local tb = Json.decode(str)
            self.tongpai_setting = tb
        end
    end
    return self.tongpai_setting
end

function M:SetTongPaiSetting(tong_type)
    self.tongpai_setting = self:GetTongPaiSetting()
    self.tongpai_setting.type = tong_type
    local str = Json.encode(self.tongpai_setting)
    csharp.PlayerPrefs.SetString(PrefsKey.TONGPAI_SET_CFG,str)
    GameParam.TongPaiTipFlag = tong_type == 1
end

function M:GetWuYiSetting()
    if self.wuyi_setting == nil then
        local str = csharp.PlayerPrefs.GetString(PrefsKey.WUYI_SET_CFG,"")
        if str == "" then
            self.wuyi_setting = {
                type = 2,
            }
        else
            local tb = Json.decode(str)
            self.wuyi_setting = tb
        end
    end
    return self.wuyi_setting
end

function M:SetWuYiSetting(wuyi_type)
    self.wuyi_setting = self:GetWuYiSetting()
    self.wuyi_setting.type = wuyi_type
    local str = Json.encode(self.wuyi_setting)
    csharp.PlayerPrefs.SetString(PrefsKey.WUYI_SET_CFG,str)
    GameParam.WuYiTipFlag = wuyi_type == 1
    Event.Brocast(InternalEvt.on_update_wuyi_display_set, GameParam.WuYiTipFlag)
end


function M:SetTingPaiYiSetting(yi_set)
    self.tingpai_yi_setting = self:GetTingPaiYiSetting()
    self.tingpai_yi_setting.type = yi_set
    local str = Json.encode(self.tingpai_yi_setting)
    csharp.PlayerPrefs.SetString(PrefsKey.TING_YI_SET_CFG,str)
    GameParam.TingPaiYiTip = yi_set == 1
end

function M:GetTingPaiYiSetting()
    if self.tingpai_yi_setting == nil then
        local str = csharp.PlayerPrefs.GetString(PrefsKey.TING_YI_SET_CFG,"")
        if str == "" then
            self.tingpai_yi_setting = {
                type = 1,
            }
        else
            local tb = Json.decode(str)
            self.tingpai_yi_setting = tb
        end
    end
    return self.tingpai_yi_setting
end


function M:SetTingPaiFanSetting(fan_set)

    self.tingpai_fan_setting = self:GetTingPaiFanSetting()
    self.tingpai_fan_setting.type = fan_set
    local str = Json.encode(self.tingpai_fan_setting)
    csharp.PlayerPrefs.SetString(PrefsKey.TING_FAN_SET_CFG,str)
    GameParam.TingPaiFanTip = fan_set == 1
end

function M:GetTingPaiFanSetting()
    if self.tingpai_fan_setting == nil then
        local str = csharp.PlayerPrefs.GetString(PrefsKey.TING_FAN_SET_CFG,"")
        if str == "" then
            self.tingpai_fan_setting = {
                type = 1,
            }
        else
            local tb = Json.decode(str)
            self.tingpai_fan_setting = tb
        end
    end
    return self.tingpai_fan_setting
end

function M:GetTwRankStateOpen()
    local idx = csharp.PlayerPrefs.GetInt(PrefsKey.tw_rank_set_state,1)
    return idx == 1
end

function M:SetTwRankState(idx)
    csharp.PlayerPrefs.SetInt(PrefsKey.tw_rank_set_state,idx)
    GameParam.IsOpenTaiWanMatch = idx == 1
    Event.Brocast(InternalEvt.taiwan_rank_setting_update)
end


function M:UpdateTwRankState()
    local idx = csharp.PlayerPrefs.GetInt(PrefsKey.tw_rank_set_state,1)
    GameParam.IsOpenTaiWanMatch = idx == 1
    Event.Brocast(InternalEvt.taiwan_rank_setting_update)
    return GameParam.IsOpenTaiWanMatch
end


function M:GetClubInviteSetting()
    return self.club_invite_setting
end

--region-----------------------------------------REQ----------------------------

function M:userSetting()
    local data = {}
    HttpUtil.MjGamePost("users/userSetting", data, RSP.userSetting, data)
end

function M:updateUserSetting(showGameToFriend)
    local data = {showGameToFriend = showGameToFriend}
    HttpUtil.MjGamePost("users/updateUserSetting", data, RSP.updateUserSetting, data)
end

function M:updateClubSetting(rejectClubAccept)
    local data = {rejectClubAccept = rejectClubAccept}
    HttpUtil.MjGamePost("users/updateClubSetting", data, RSP.updateClubSetting, data)
end


--endregion--------------------------------------REQ----------------------------


--region-----------------------------------------RSP----------------------------
function RSP.userSetting(ret_data,req_data)
    if ret_data.data then
        _instance.club_invite_setting = ret_data.data.rejectClubAccept
        _instance.privacy_set = ret_data.data.showGameToFriend
    end
    Event.Brocast(InternalEvt.userSetting,ret_data.data,req_data)
end

function RSP.updateUserSetting(ret_data,req_data)
    _instance.privacy_set = req_data.showGameToFriend
    Event.Brocast(InternalEvt.updateUserSetting,ret_data,req_data)
end

function RSP.updateClubSetting(ret_data,req_data)
    _instance.club_invite_setting = req_data.rejectClubAccept
    Event.Brocast(NetEvt.updateClubSetting,ret_data.data,req_data)    
end


--endregion--------------------------------------RSP----------------------------
return M
