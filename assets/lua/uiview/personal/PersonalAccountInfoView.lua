--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/22 19:18:27
    Comment: 修改昵称界面
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local RuntimePlatform = UnityEngine.RuntimePlatform
local Application = UnityEngine.Application
local isPcPlatform = Application.platform == RuntimePlatform.WindowsPlayer or Application.isEditor or Application.platform == RuntimePlatform.OSXPlayer or Application.platform == RuntimePlatform.LinuxPlayer
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.personalBinders = {};
    for i, v in pairs(self.uiElemsBinder.propertyList) do
        self.personalBinders[i] = CommonHelper.GetUIElemBinder(v);
    end
end

function M:OnShow()
    local isEnglish = LocalizationUtil.GetLanguage() == LanguageType.English
    local isKorean = LocalizationUtil.GetLanguage() == LanguageType.Korean
    local str = (isEnglish or isKorean) and ":" or "："

    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local player_count = playerModel:GetSelectPlayerCount()
    local user_base_data = playerModel:GetHomeUserBaseData(player_count)
    self.uiElemsBinder.avatar.sprite = UIHelper.LoadCustomHead(user_base_data.headID ,user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache)
    local frame_id = user_base_data.profileFrameID
    CommonHelper.SetAvatarFrame(frame_id,self.uiElemsBinder.frame)
    self.personalBinders[1].typeName.text = i18NStr.SET_ACCOUNT_INFO_NICKNAME..str
    self.personalBinders[1].value.text = user_base_data.nickname

    self.personalBinders[2].typeName.text = "UID"..str
    self.personalBinders[2].value.text = playerModel:GetUserID().."";

    self.personalBinders[3].typeName.text = i18NStr.SET_ACCOUNT_INFO_NETWORK..str
    if UnityEngine.Application.internetReachability == UnityEngine.NetworkReachability.ReachableViaLocalAreaNetwork then
        if isPcPlatform then
            self.personalBinders[3].value.text = i18NStr.SET_ACCOUNT_INFO_NET_PC
        else
            self.personalBinders[3].value.text = i18NStr.SET_ACCOUNT_INFO_NET_WIFI
        end
    elseif UnityEngine.Application.internetReachability == UnityEngine.NetworkReachability.NotReachable then
        self.personalBinders[3].value.text = i18NStr.COMMON_NAME_WU
    else
        self.personalBinders[3].value.text = "Mobile"
    end

    self.personalBinders[4].typeName.text = i18NStr.SET_ACCOUNT_INFO_LATENCY..str
    self.personalBinders[4].value.text = "100ms"
    self:CheckSpeed()

    self.personalBinders[5].typeName.text = i18NStr.SET_ACCOUNT_INFO_DEVICE..str
    self.personalBinders[5].value.text = csharp.SystemInfo.deviceModel;

    local cur_width = DeviceManager.GetScreenWidth()
    local cur_height = DeviceManager.GetScreenHeight()
    self.personalBinders[6].typeName.text = i18NStr.SET_ACCOUNT_INFO_DISPLAY..str
    self.personalBinders[6].value.text = cur_width.."x"..cur_height;

    self.personalBinders[7].typeName.text = i18NStr.SET_ACCOUNT_INFO_DEVICE_ID..str
    self.personalBinders[7].value.text = NativeHelper.GetDeviceId()

    
    self.personalBinders[8].typeName.text = i18NStr.SET_ACCOUNT_INFO_IDENTIFICATION_CODE..str
    if Channel.current.ostype == const.os_type.android then
        local adid = AdjustAdapter.GetAdid();
        self.personalBinders[8].value.text = isEnglish and "" or adid
        self.personalBinders[8].valueEn.text = isEnglish and adid or ""
    else
        self.personalBinders[8].value.text = isEnglish and "" or CommonHelper.GetUniqueDeviceId()
        self.personalBinders[8].valueEn.text = isEnglish and CommonHelper.GetUniqueDeviceId() or ""
    end


end

function M:CheckSpeed()
    self.reqTime = Time.realtimeSinceStartup;
    local link = AppInfo.GetWebUrl() .."/ping";
    HttpUtil.PostByJson(link, nil, function ( request, params, params2, params3, url, with_net_error )
        if request.result == csharp.UnityWebRequest.Result.ConnectionError or request.result == csharp.UnityWebRequest.Result.ProtocolError  or request.result == csharp.UnityWebRequest.Result.DataProcessingError then
            self.personalBinders[4].value.text = "500ms"
        else
            self.personalBinders[4].value.text = math.floor((Time.realtimeSinceStartup - self.reqTime)*1000).."ms"
        end
    end,{},v);
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end



function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
