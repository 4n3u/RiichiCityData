local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local DropDownListComp = require "UIView/Common/DropDownListComp"
local UIToggleComp = require "UIView.Common.UIToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)

local language_idx_to_type = {
    [1] = LanguageType.Japanese,
    [2] = LanguageType.English,
    [3] = LanguageType.ChineseTraditional,
    [4] = LanguageType.Korean,
    [5] = LanguageType.ChineseSimplified,
}
local needFullScreenFlag = csharp.Application.platform == csharp.RuntimePlatform.WindowsPlayer or csharp.Application.isEditor or csharp.Application.platform == csharp.RuntimePlatform.OSXPlayer or csharp.Application.platform == csharp.RuntimePlatform.LinuxPlayer


local select_tab_txt_color = Color.New(56 / 255, 193 / 255, 233 / 255, 1)
local un_select_tab_txt_color = Color.New(52 / 255, 114 / 255, 159 / 255, 1)

--主播模式子设置
local live_sub_set_config = {
    [1] = EnumDefine.LiveType.LiveTag,
    [2] = EnumDefine.LiveType.PersonalInfo,
    [3] = EnumDefine.LiveType.Game,
    [4] = EnumDefine.LiveType.Friend,
    [5] = EnumDefine.LiveType.Watch,
    [6] = EnumDefine.LiveType.Log,
    [7] = EnumDefine.LiveType.Rank
}

function M:ctor()
    --self.IsDestoryOnClose = false
end

function M:OnInit(viewGo)
    self.is_on_show = nil
    self.settingModel = GameModules.ModelMgr:GetModel(EModelType.SettingModel)
    local select_language = LocalizationUtil.GetLanguage()
    local select_idx = 1
    for _, lan in ipairs(language_idx_to_type) do
        if lan == select_language then
            select_idx = _
            break
        end
    end
    self.language_comp = MultiToggleComp.new(self.uiElemsBinder.language_items, select_idx, nil, self.OnLanguageSelect, self)

    local select_frame_rate = DeviceManager.GetGameQualityLv()
    self.frame_rate_comp =  MultiToggleComp.new(self.uiElemsBinder.frame_rates, select_frame_rate, nil, self.OnSelectFrameRate, self)

    local select_frame_index = DeviceManager.GetFrameRateIndex()
    self.frame_rate_index_comp =  MultiToggleComp.new(self.uiElemsBinder.frameSets, select_frame_index, nil, self.OnSelectFrameSetIndex, self)

    self:InitDropDownData()

    local curFullScreen = LocalizationUtil.GetFullScreen()
    self.isFullScreenToggle = UIToggleComp.new(self.uiElemsBinder.allToggle, curFullScreen == 1, nil, function(is_select,idx)
        self:OnClickFullScreenToggle(is_select,idx)
    end,self)

    local privacy_set = self.settingModel:GetLogPrivacySet()
    self.privacyToggle = UIToggleComp.new(self.uiElemsBinder.privacyToggle, privacy_set, nil, function(is_select,idx)
        self:OnClickPrivacyToggle(is_select,idx)
    end,self)
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    --主播模式
    self.live_set_eles = {}
    self.live_set_toggles = {}

    for idx,set_type in pairs(live_sub_set_config or {}) do
        local go = self.uiElemsBinder.livemodel_items[idx]
        if go then
            local ele = CommonHelper.GetUIElemBinder(go)
            local cur_set = self.settingModel:GetLiveModelSettingState(set_type)
            local toggle_cmp = UIToggleComp.new(ele.liveSetToggle, cur_set, nil, function(is_select,_)
                self:OnClickLiveModelItemToggle(is_select,set_type)
            end,self)
            table.insert(self.live_set_toggles,toggle_cmp)
            table.insert(self.live_set_eles,ele)
        end
    end
  
    local live_model_gloal = self.settingModel:GetIsOpenLiveModel()
    self.live_model_toggle = UIToggleComp.new(self.uiElemsBinder.liveModelToggle, live_model_gloal, nil, function(is_select,idx)
        self:OnClickLiveModelToggle(is_select,idx)
    end,self)

    -- 必杀技设置
    local subway_display_set = self.settingModel:GetSubWayDisplaySetting()
    self.subway_display_toggle = UIToggleComp.new(self.uiElemsBinder.subWaySetToggle, subway_display_set.state, nil, function(is_select,idx)
        self:OnClickSubWayDisplayToggle(is_select,idx)
    end,self)

    self.sub_way_tag_toggle =  UIToggleComp.new(self.uiElemsBinder.subWayTagToggle, subway_display_set.tag, nil, function(is_select,idx)
        self:OnClickSubWayTagToggle(is_select,idx)
    end,self)

    self.sub_way_self_toggle = UIToggleComp.new(self.uiElemsBinder.subWaySelfToggle, subway_display_set.mine, nil, function(is_select,idx)
        self:OnClickSubWaySelfToggle(is_select,idx)
    end,self)


    local is_open_tw = self.settingModel:GetTwRankStateOpen()
    --台麻段位战常驻活
    self.tw_toggle_cmp =  MultiToggleComp.new(self.uiElemsBinder.twToggles, is_open_tw and 1 or 2, nil, self.OnSelectTwToggle, self)

    --仍是一个没有
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    self.is_cut_one = false
    self.is_expand_subway = false
    self.is_expand_live = false
end

function M:OnClickFullScreenToggle(is_select,idx)
    LocalizationUtil.SetFullScreen(is_select)
end

function M:InitDropDownData()
    local curResolution = LocalizationUtil.GetResolution()
    local curResolutionIndex = 1
    local datas = CommonHelper.GetResolutions()
    if datas == nil or #datas <= 0 then
        self.isNullScreenValue = true
        return
    end
    local strDatas = {}
    for i,v in pairs(datas)do
        local str = self:GetZhengNum(v.width).."x"..self:GetZhengNum(v.height)
        table.insert(strDatas,str)
    end
    local dragDownBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.dragDownItem)
    local showItemList = {}
    local showNameList = {}
    for i,str in pairs(strDatas)do
        if i == 1 then
            table.insert(showItemList,dragDownBinder.item)
            local textBinder = CommonHelper.GetUIElemBinder(dragDownBinder.item)
            textBinder.text.text = str
            table.insert(showNameList,textBinder.text)
        else
            local itemGo = FunctionUtil.newObject(dragDownBinder.item, dragDownBinder.layout)
            table.insert(showItemList,itemGo)
            local textBinder = CommonHelper.GetUIElemBinder(itemGo)
            textBinder.text.text = str
            table.insert(showNameList,textBinder.text)
        end
        if str == curResolution then
            curResolutionIndex = i
        end
    end
    dragDownBinder.itemList = showItemList
    dragDownBinder.itemNames = showNameList
    local dataCount = #strDatas
    local scrollHeight = dataCount * 55 + 62
    if scrollHeight > 305 then
        scrollHeight = 305
    end
    dragDownBinder.scrollViewRect.sizeDelta = Vector2.New(393.13,scrollHeight)
    self.dropDownNames = strDatas
    self.curSelectResolutionId = curResolutionIndex
    self.resolutionDropDownList = DropDownListComp.new(self.uiElemsBinder.dragDownItem, self.curSelectResolutionId, nil, self.OnResolutionChange, self)
    self.resolutionDropDownList:UpdateNames(self.dropDownNames)
    self:UpdateNavSelect()
    self.resolutionDropDownList:SetSelect(self.curSelectResolutionId)
end


function M:OnShow()
    self.is_on_show = true
    self:InitLayout()
end


function M:InitLayout()
    
    self.uiElemsBinder.languageShowObj:SetActive(true)
    self.uiElemsBinder.lanlayout_titleObj:SetActive(true)

    self.uiElemsBinder.twShow:SetActive(true)

    if self.isNullScreenValue or UnityEngine.Application.platform == UnityEngine.RuntimePlatform.Android or UnityEngine.Application.platform == UnityEngine.RuntimePlatform.IPhonePlayer then
        self.uiElemsBinder.PCShow:SetActive(false)
        self.uiElemsBinder.farmShowRect.transform.localPosition = Vector3.New(0,-235.4,0)
        self.uiElemsBinder.frameShow.transform.localPosition = Vector3.New(0,-415.9,0)
        self.uiElemsBinder.privacyRect.transform.localPosition = Vector3.New(0,-783,0)
        self.uiElemsBinder.twShow.transform.localPosition =  Vector3.New(0,-599,0)
        self.is_cut_one = true
    else
        self.uiElemsBinder.PCShow:SetActive(true)
        self.uiElemsBinder.farmShowRect.transform.localPosition = Vector3.New(0,-415.9,0)
        self.uiElemsBinder.frameShow.transform.localPosition = Vector3.New(0,-605,0)
        self.uiElemsBinder.privacyRect.transform.localPosition = Vector3.New(0,-978,0)
        self.uiElemsBinder.twShow.transform.localPosition =  Vector3.New(0,-793,0)
    end

    --Stove
    if  not csharp.Application.isMobilePlatform and AppInfo.Channel ~= ChannelName.stove then
        self.uiElemsBinder.language_items[4]:SetActive(false)
    else
        self.uiElemsBinder.language_items[4]:SetActive(true)
    end
    local live_model_gloal = self.settingModel:GetIsOpenLiveModel()
    local subway_display_set = self.settingModel:GetSubWayDisplaySetting()
    self:RefreshLiveModelShow(live_model_gloal)
    self:RefreshSubWayModelShow(subway_display_set.state)
    self:RefreshPrvacyLayout()
end



--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.privacyTipBtn,self.OnClickPrivacyTip) 
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.liveModelTipBtn,self.OnClickLiveModelTip)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.subWayDisplayTipBtn,self.OnClickSubWayDisplaylTip)
    Event.AddSelfListener(self, InternalEvt.on_full_screen, self.OnPCFullScreenKey)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.is_on_show = nil
    self.isFullScreenToggle = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnLanguageSelect(idx, pre_select_idx)
    LocalizationUtil.ChangeLanguage(language_idx_to_type[idx])
    LocalizationUtil.SetChangType(1)
    local eventStr = UIHelper.CreateEventKey("language_"..string.lower(language_idx_to_type[idx]));
    CommonHelper.GameFlowLog(eventStr)
    self:InitLayout()
end

function M:OnSelectFrameRate(idx)
    DeviceManager.SetGameQuality(idx,true)
    Event.Brocast(InternalEvt.game_quality_change)
end

function M:OnSelectFrameSetIndex(idx)
    DeviceManager.SetFrameIndex(idx)
end

function M:OnSelectTwToggle(idx)
    self.settingModel:SetTwRankState(idx)
end

--下拉菜单
function M:OnResolutionChange(idx)
    self.curSelectResolutionId = idx
    self:UpdateNavSelect()
    LocalizationUtil.SetResolution(self.dropDownNames[idx])
end

function M:UpdateNavSelect()
    local dragDownBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.dragDownItem)
    for k,v in pairs(dragDownBinder.itemNames or {}) do
        v.color = (k ==self.curSelectResolutionId) and select_tab_txt_color or un_select_tab_txt_color
    end
end
--

function M:GetZhengNum(num)
    local i,j,q,temp
    i = tostring(num)
    j= string.find(i,"%.",1)
    if j~=nil and j~=1 then
        temp = string.sub(num,1,j-1)
    else
        temp = i
    end
    return temp --math.floor(num)
end

--pc端ALT+ENTER键Q全屏事件
function M:OnPCFullScreenKey()
    if not needFullScreenFlag then
        return
    end
    if self.isFullScreenToggle then
        local curFullScreen = LocalizationUtil.GetFullScreen()
        self.isFullScreenToggle:SetSelect(curFullScreen == 1)
    end
end

function M:OnClickPrivacyTip(go)
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.SETTINGS_GENERAL_PRIVACY_HISTORY_SHOW_TIPS, go.transform.position)
end

function M:OnClickLiveModelTip(go)
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.SETTINGS_GENERAL_PRIVACY_STREAMER_MODE_SHOW_TIPS, go.transform.position)
end

function M:OnClickSubWayDisplaylTip(go)
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.SETTINGS_GENERAL_PRIVACY_METRO_MODE_TIPS, go.transform.position)
end

function M:OnClickPrivacyToggle(is_select,idx)
    self.settingModel:updateUserSetting(is_select)
end

function M:OnClickLiveModelItemToggle(is_select,set_idx)
    self.settingModel:UpdateLiveModelSetting(set_idx,is_select)
    local set_type = live_sub_set_config[set_idx]
    local log_key = nil
    local log_data = is_select and 1 or 2
    if set_type == EnumDefine.LiveType.LiveTag then
        log_key = "common_streamer_mode_logo_switch"
    elseif set_type == EnumDefine.LiveType.PersonalInfo then
        log_key = "common_streamer_mode_profile_switch"
    elseif set_type == EnumDefine.LiveType.Game then
        log_key = "common_streamer_mode_match_switch"
    elseif set_type == EnumDefine.LiveType.Friend then
        log_key = "common_streamer_mode_friend_switch"
    elseif set_type == EnumDefine.LiveType.Watch then
        log_key = "common_streamer_mode_watch_switch"
    elseif set_type == EnumDefine.LiveType.Log then
        log_key = "common_streamer_mode_log_switch"
    elseif set_type == EnumDefine.LiveType.Rank then
        log_key = "common_streamer_mode_rank_switch"
    end
    if log_key then
        CommonHelper.GameFlowLog(log_key,log_data)
    end
end

function M:OnClickLiveModelToggle(is_select,idx)
    self:RefreshLiveModelShow(is_select)
    self.settingModel:UpdateLiveModelSetting(0,is_select)
    local log_data = is_select and 1 or 2
    CommonHelper.GameFlowLog("common_streamer_mode_switch",log_data)
    self:RefreshPrvacyLayout()
end

function M:OnClickSubWayDisplayToggle(is_select,idx)
    local curProceType = GameModules.ProceMgr:GetCurrProceType()
    if curProceType ~= EProceStateType.Hall then
        CommonHelper.ShowTips(i18NStr.SETTINGS_GENERAL_PRIVACY_METRO_MODE_ERROR)
        local old_val = self.settingModel:GetSubWayDisplaySetting()
        self.subway_display_toggle:SetSelect(old_val.state)
        self:RefreshSubWayModelShow(old_val.state)
    else
        self.settingModel:UpdateSubWayDisplaySetting(is_select)
        self:RefreshSubWayModelShow(is_select)
    end
    self:RefreshPrvacyLayout()
end

function M:OnClickSubWayTagToggle(is_select)
    local curProceType = GameModules.ProceMgr:GetCurrProceType()
    if curProceType ~= EProceStateType.Hall then
        CommonHelper.ShowTips(i18NStr.SETTINGS_GENERAL_PRIVACY_METRO_MODE_ERROR)
        local old_val = self.settingModel:GetSubWayDisplaySetting()
        self.sub_way_tag_toggle:SetSelect(old_val.tag)
    else
        self.settingModel:UpdateSubWayTagSetting(is_select)
    end
end


function M:OnClickSubWaySelfToggle(is_select)
    local curProceType = GameModules.ProceMgr:GetCurrProceType()
    if curProceType ~= EProceStateType.Hall then
        CommonHelper.ShowTips(i18NStr.SETTINGS_GENERAL_PRIVACY_METRO_MODE_ERROR)
        local old_val = self.settingModel:GetSubWayDisplaySetting()
        self.sub_way_self_toggle:SetSelect(old_val.mine)
    else
        self.settingModel:UpdateSubWaySelfSetting(is_select)
    end
end

function M:RefreshLiveModelShow(is_select)
    local uiElemsBinder = self.uiElemsBinder
    if is_select then
        uiElemsBinder.liveModel:SetActive(true)
        uiElemsBinder.expandBg:SetActive(true)
        uiElemsBinder.liveModelDesc.color = Color.New(255 / 255,253 / 255,88 / 255,1)
    else
        local height = self.is_cut_one and (1189 - 200) or 1189
        uiElemsBinder.liveModel:SetActive(false)
        uiElemsBinder.expandBg:SetActive(false)
        uiElemsBinder.liveModelDesc.color = Color.New(52 / 255,114 / 255,159 / 255,1)
    end
    self.is_expand_live = is_select
end


function M:RefreshPrvacyLayout()

    local uiElemsBinder = self.uiElemsBinder
    if self.is_expand_subway then
        uiElemsBinder.liveNode.transform.localPosition = Vector3.New(647,-747)
    else
        uiElemsBinder.liveNode.transform.localPosition = Vector3.New(647,-558)
    end

    local base_h = 351
    local offset_h_1 = 0
    local offset_h_2 = 0

    if self.is_expand_subway then
        offset_h_1 = 200
    end
    if self.is_expand_live then
        offset_h_2 = 620
    end

    local pc_h = base_h + offset_h_1 + offset_h_2
    uiElemsBinder.privacyRect.sizeDelta = Vector3.New(110,pc_h,0)

    local content_offset = 200
    local height = self.is_cut_one and (1189 - 200) or 1189
    uiElemsBinder.contentRtf.sizeDelta = Vector3.New(1288.4,height + content_offset + pc_h )
end

function M:RefreshSubWayModelShow(is_select)
    local uiElemsBinder = self.uiElemsBinder
    if is_select then
        uiElemsBinder.expandBg2:SetActive(true)
        uiElemsBinder.subWayModel:SetActive(true)
        uiElemsBinder.subWaySetDesc.color = Color.New(255 / 255,253 / 255,88 / 255,1)
    else
        uiElemsBinder.expandBg2:SetActive(false)
        uiElemsBinder.subWayModel:SetActive(false)
        uiElemsBinder.subWaySetDesc.color = Color.New(52 / 255,114 / 255,159 / 255,1)
    end
    self.is_expand_subway = is_select
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder, self.uiResLoaderCmptCache)
    self.uiElemsBinder.item_names[1].text = i18NStr.SETTINGS_GENERAL_LANGUAGE
    self.uiElemsBinder.item_names[2].text = i18NStr.SETTINGS_GENERAL_DISPLAY
    self.uiElemsBinder.item_names[3].text = i18NStr.SET_IMAGE_QUALITY_NAME
    self.uiElemsBinder.item_names[4].text = i18NStr.SETTINGS_GENERAL_DISPLAY_FULLSCREEN
    self.uiElemsBinder.item_names[5].text = i18NStr.SETTINGS_GENERAL_PRIVACY
    self.uiElemsBinder.item_names[6].text = i18NStr.SET_FRAME_RATE_NAME
    self.uiElemsBinder.privacyDesc.text = i18NStr.SETTINGS_GENERAL_PRIVACY_HISTORY_SHOW
    local language_names = {[1] = i18NStr.SET_LAN_JAPAN, [2] = i18NStr.SET_LAN_ENGLISH, [3] = i18NStr.SET_LAN_CHINESE,[4]=i18NStr.SET_LAN_KOREA,[5]=i18NStr.SET_LAN_CHINESESIMPLE}
    self.language_comp:UpdateName(language_names)
    self.frame_rate_comp:UpdateName({i18NStr.SET_IMAGE_QUALITY_LOW, i18NStr.SET_IMAGE_QUALITY_MEDIUM, i18NStr.SET_IMAGE_QUALITY_HIGH})
    self.frame_rate_index_comp:UpdateName({i18NStr.SET_FRAME_RATE_1, i18NStr.SET_FRAME_RATE_2})

    local live_set_langs = {
        i18NStr.SETTINGS_GENERAL_PRIVACY_STREAMER_MODE_SHOW_1,
        i18NStr.SETTINGS_GENERAL_PRIVACY_STREAMER_MODE_SHOW_2,
        i18NStr.SETTINGS_GENERAL_PRIVACY_STREAMER_MODE_SHOW_3,
        i18NStr.SETTINGS_GENERAL_PRIVACY_STREAMER_MODE_SHOW_4,
        i18NStr.SETTINGS_GENERAL_PRIVACY_STREAMER_MODE_SHOW_5,
        i18NStr.SETTINGS_GENERAL_PRIVACY_STREAMER_MODE_SHOW_6,
        i18NStr.SETTINGS_GENERAL_PRIVACY_STREAMER_MODE_SHOW_7,
    }
    --主播模式
    for idx,ele in pairs(self.live_set_eles or {}) do
        ele.liveSetName.text = live_set_langs[idx]
    end
    self.uiElemsBinder.subWayTagText.text = i18NStr.SETTINGS_GENERAL_PRIVACY_METRO_MODE_SHOW_1
    self.uiElemsBinder.liveModelDesc.text = i18NStr.SETTINGS_GENERAL_PRIVACY_STREAMER_MODE_SHOW
    self.uiElemsBinder.subWaySetDesc.text = i18NStr.SETTINGS_GENERAL_PRIVACY_METRO_MODE
    self.uiElemsBinder.subWaySelfText.text = i18NStr.SETTINGS_GENERAL_PRIVACY_METRO_MODE_SHOW_2
    local lan_type = LocalizationUtil.GetLanguage()
    local spr_name = "set_pop_anchor_di"
    if lan_type == LanguageType.Japanese or lan_type == LanguageType.Korean then
        spr_name = "set_pop_anchor_di_jp_ko"
    elseif lan_type == LanguageType.ChineseTraditional or lan_type == LanguageType.ChineseSimplified then
        spr_name = "set_pop_anchor_di_cn_chs"
    end
    self.uiElemsBinder.expandBgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonPopup,spr_name)
    if self.IsShow then
        if lan_type ~= LanguageType.ChineseTraditional then
            local actModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
            local twAct = actModel:GetAimActivityByType(EnumDefine.ActivityType.TwRank)
            if twAct then
                self.redTreeModel:TryClearRedByName(RedEnumDefine.RedName.ActTwRankCheck)
            end
        end
    end

    self.uiElemsBinder.twName.text = i18NStr.TAI_MAHJONG_SETTING_1_1
    self.tw_toggle_cmp:UpdateName({i18NStr.TAI_MAHJONG_SETTING_1_2, i18NStr.TAI_MAHJONG_SETTING_1_3})

end

return M
