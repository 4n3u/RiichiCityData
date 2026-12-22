--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2023/1/4 17:10:05
    Comment: 年度报告
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local UIToggleComp = require "UIView/Common/UIToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3(0, 0, 0)

local annual_keyid_to_bgidx = {
    [1] = 7,
    [2] = 7,

    [8] = 6,
    [26] = 6,
    [30] = 6,
    [31] = 6,
    [32] = 6,
    [33] = 6,
    [34] = 6,
    [35] = 6,
    [40] = 6,
    [41] = 6,
    [46] = 6,

    [3] = 5,
    [9] = 5,
    [10] = 5,
    [28] = 5,
    [29] = 5,

    [4] = 4,
    [5] = 4,
    [6] = 4,
    [7] = 4,
    [23] = 4,
    [47] = 4,
    [48] = 4,
    [49] = 4,
    [50] = 4,
    [51] = 4,

    [11] = 3,
    [12] = 3,
    [27] = 3,
    [36] = 3,
    [38] = 3,
    [43] = 3,
    [44] = 3,
    [45] = 3,
    [42] = 3,

    [13] = 2,
    [20] = 2,
    [21] = 2,
    [24] = 2,
    [25] = 2,
    [37] = 2,

    [14] = 1,
    [15] = 1,
    [16] = 1,
    [17] = 1,
    [18] = 1,
    [19] = 1,
    [22] = 1,
    [39] = 1,
}

local ReportType = {
    Register = 1,   --注册
    GameCareer = 2,   --游戏生涯
    FavoriteGameplay = 3,   --最喜欢玩法
    FavoriteGameplayRank = 4,   --最喜欢的玩法 - 段位战
    FavoriteGameplayOther = 5,   --最喜欢的玩法 - 其他玩法
    HighestRank = 6,   --最高段位
    RankHighlights = 7,   --段位战高光数据
    LowerBattleData = 8,   --下克数据
    MahjongStudy = 9,   --智雀学院
    MaxSingleDay = 10,   --单日最多场数
    LatestPlay = 11,   --最晚打牌时间
    MaxPointSingle = 12,   --单局最大点数
    MaxChongSingle = 13,   --单局最大铳
    MaxHightSingle = 14,   --单场最高点数
    RareYi = 15,   --稀有役
    CommonYi = 16,   --常和役种
    LuckyCard = 17,   --幸运牌
    DrawRole = 18,   --招募情况
    DrawRoleHead = 19,   --招募情况头像
    CommonRole = 20,   --常用队员
    BestRole = 21,   --最佳队员
}

local cache_vec2 = Vector2.New(0, 0)
local function keyword_sort_fun(a, b)
    if annual_keyid_to_bgidx[a] ~= annual_keyid_to_bgidx[b] then
        return annual_keyid_to_bgidx[a] < annual_keyid_to_bgidx[b]
    else
        return a < b
    end
end

local function get_keyword_name(id, report_data)
    local name = i18NStr["ANNUAL_KEYWORDS_NAME_" .. id]
    if id == 23 then
        --取最高段位
        local highestPhase = 0
        for k, v in ipairs(report_data.stageInfoList) do
            if v.highestPhase ~= nil and v.highestPhase > highestPhase then
                highestPhase = v.highestPhase
            end
        end
        name = string.format(name, i18NStr["STAGE_NAME_" .. highestPhase])
    elseif id == 13 then
        --取最高点数
        local max_points = 0
        for k, v in ipairs(report_data.gameBiggestHuInfoList) do
            if v.points ~= nil and v.points > max_points then
                max_points = v.points
            end
        end
        name = string.format(name, max_points)
    end
    return name
end

Configuration.annual_keyid_to_bgidx = annual_keyid_to_bgidx

local cache_vec3 = Vector3.New(0, 0, 0)

local tab_clolors = {
    Color.New(74 / 255, 236 / 255, 255 / 255, 1),
    Color.New(1, 1, 1, 1),
}

local big_event_color = {
    Color.New(71 / 255, 87 / 255, 115 / 255, 1),
    Color.New(1, 1, 1, 1),
}

-- local tab_clolors2 = {
--     Color.New(1, 1, 1, 1),
--     Color.New(209 / 255, 225 / 255, 246 / 255, 1),
-- }

local single_toggle_colors = {
    [1] =  Color.New(1, 1, 1, 1),
    [2] = Color.New(45 / 255, 163 / 255, 254 / 255),
}

local hide_uid_str = "*********"
local idx_to_playercount = {
    [1] = 4,
    [2] = 3,
    [3] = 2,
}

local EMenuType = {
    HomePage = 1, --封面
    BigEvent = 2, --大事件
    MyReport = 3, --专属报告
    KeyWord = 4, --关键词
}

local MatchTypeName = {
    [1] = i18NStr.LOG_VIEW_TAB_NAME_2,
    [2] = i18NStr.LOG_VIEW_TAB_NAME_6,
    [3] = i18NStr.LOG_VIEW_TAB_NAME_3,
    [4] = i18NStr.PLAY_NAME_7,
    [5] = i18NStr.ANNUAL4_SYSTEM_NAME9,
    [6] = i18NStr.PLAY_NAME_5,
    [7] = i18NStr.PLAY_NAME_6,
    [8] = i18NStr.TOURNAMENT_NAME_6,
    [9] = i18NStr.ANNUAL4_SYSTEM_NAME14,
    [11] = i18NStr.ANNUAL4_SYSTEM_NAME6,
    [12] = i18NStr.ANNUAL4_SYSTEM_NAME7,
}
--2026年1月19日 00:00前日区时间注册 展示
local CurRegisterTime = 1768748400

function M:ctor()
end

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    local menuBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.menuNode)
    self.menuBinder = menuBinder

    local homeBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.homePanel)
    self.homeBinder = homeBinder

    local bigEventBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.bigEventPanel)
    self.bigEventBinder = bigEventBinder

    local myReportBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.myReprotPanel)
    self.myReportBinder = myReportBinder

    local keyWordBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.keyWordPanel)
    self.keyWordBinder = keyWordBinder

    local shareBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.sharePanel)
    self.shareBinder = shareBinder

    local transitionBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.transitionPanel)
    self.transitionBinder = transitionBinder

    self.menu_tab_comp = MultiToggleComp.new(menuBinder.tabs, 1, tab_clolors, self.OnMenuTabChange, self)
    self.menu_bgm_toggle = UIToggleComp.new(menuBinder.bgmBtn, true, single_toggle_colors, function(is_select)
        --更新BGM
        SoundManager.UpdateVolumeToggle(SoundCtrlType.AnnualReport, is_select)
        if is_select and not self.is_play_bgm then
            self:PlayBGM()
        end
    end)
    local volume_cfg_item = SoundManager.GetVolumeCfgItem(SoundCtrlType.AnnualReport)
    self.menu_bgm_toggle:SetSelect(volume_cfg_item.toggle)

    local menu_idx_to_node = {}
    self.menu_idx_to_node = menu_idx_to_node
    menu_idx_to_node[EMenuType.HomePage] = uiElemsBinder.homePanel
    menu_idx_to_node[EMenuType.BigEvent] = uiElemsBinder.bigEventPanel
    menu_idx_to_node[EMenuType.MyReport] = uiElemsBinder.myReprotPanel
    menu_idx_to_node[EMenuType.KeyWord] = uiElemsBinder.keyWordPanel

    local big_event_node_binders = {}
    self.big_event_node_binders = big_event_node_binders
    for idx, node in ipairs(bigEventBinder.nodes) do
        big_event_node_binders[idx] = CommonHelper.GetUIElemBinder(node)
    end
    local big_news_bider = self.big_event_node_binders[2]
    local event_list_binder = {}
    self.event_list_binder = event_list_binder
    for idx, node in ipairs(big_news_bider.event_list) do
        event_list_binder[idx] = CommonHelper.GetUIElemBinder(node)
    end

    self.dialog_binder = CommonHelper.GetUIElemBinder(bigEventBinder.dialogNode)

    local my_report_node_binders = {}
    self.my_report_node_binders = my_report_node_binders
    local person_tab_comps = {}
    self.person_tab_comps = person_tab_comps
    for idx, node in ipairs(myReportBinder.nodes) do
        local binder = CommonHelper.GetUIElemBinder(node)
        my_report_node_binders[idx] = binder
        if binder.commonPersonNode ~= nil then
            local person_binder = CommonHelper.GetUIElemBinder(binder.commonPersonNode)
            local person_tab_comp = MultiToggleComp.new(person_binder.tabs, 1, nil, self.OnPersonTabChange, self)
            person_tab_comps[idx] = person_tab_comp
        end
    end
    --local common_person_binder = CommonHelper.GetUIElemBinder(myReportBinder.commonPersonNode)
    --self.common_person_binder = common_person_binder
    --三/四麻切换
    --self.person_tab_comp = MultiToggleComp.new(common_person_binder.tabs, 1, nil, self.OnPersonTabChange, self)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    --隐藏uid
    local regist_binder = self.my_report_node_binders[ReportType.Register]
    self.hide_uid_toggle = UIToggleComp.new(regist_binder.hideBtn, false, nil, function(is_select)
        if is_select then
            regist_binder.uIDTxt.text = hide_uid_str
        else
            regist_binder.uIDTxt.text = self.playerModel:GetUserID()
        end
    end)

    local roleInfoBinder = CommonHelper.GetUIElemBinder(keyWordBinder.roleInfoNode)
    self.roleInfoBinder = roleInfoBinder
    self.hide_uid_toggle2 = UIToggleComp.new(roleInfoBinder.hideBtn, false, nil, function(is_select)
        if is_select then
            roleInfoBinder.uIDTxt.text = hide_uid_str
        else
            roleInfoBinder.uIDTxt.text = self.playerModel:GetUserID()
        end
    end)
end

function M:OnShow(params)
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.activityModel = activityModel
    local annual_report_data = activityModel:GetAnnualReportData()
    self.annual_report_data = annual_report_data
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.AnnualReport)
    self.activity_data = activity_data
    if annual_report_data == nil then
        local t = os.time()
        local ut = os.date('!*t',t)
        local lt = os.date('*t',t)
        local timezoneOffset = (lt.hour - ut.hour) * 3600 + (lt.min - ut.min) * 60
        activityModel:annualReport(activity_data.activityId, timezoneOffset)
    end
    self.timerTable = TimerTable.new()
    self.transition_idx = 1
    self.transition_page_idx = 1
    self.menu_idx = 1
    self.big_event_idx = 1--大事件索引
    self.person_idx = 1--四麻
    self.my_report_idx = 1 --队长专属报告索引
    if params ~= nil and params.menu_idx ~= nil then
        self.menu_idx = params.menu_idx
    end
    if params ~= nil and params.person_idx ~= nil then
        self.person_idx = params.person_idx
    end
    self.menu_tab_comp:SetSelect(self.menu_idx)
    --self.person_tab_comp:SetSelect(self.person_idx)
    self.uiElemsBinder.canvasGroup:SetActive(true)
    self:UpdatePersonComp(self.person_idx)
    if annual_report_data ~= nil then
        self:RefreshMenuIdx()
        -- if params == nil or params.my_report_idx == nil then
        --     self:RefreshTransition()
        -- end
    else
        UIHelper.ShowView(UIViewDef.Waiting, false)
    end
    if params ~= nil and params.my_report_idx ~= nil then
        self.my_report_idx = params.my_report_idx
        self.transition_idx = 3
        if self.my_report_idx ~= 1 then
            if annual_report_data ~= nil then
                self.is_from_logview = true --从牌谱中退出，三、四麻的标签不刷新
                self:RefreshMyReport()
                self.is_from_logview = false
            end
        end
    end
    --self:PlayActMusic()
    --暂停背景音乐播放
    SoundManager.StopBgMusic()
    self:RefreshShareAward()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.menuBtn, self.OnClickMenu)
    UITools.AddSelfButtonClick(self, uiElemsBinder.leftBtn, self.OnClickLeft)
    UITools.AddSelfButtonClick(self, uiElemsBinder.rightBtn, self.OnClickRight)

    local transitionBinder = self.transitionBinder
    UITools.AddSelfClickHandle(self, transitionBinder.mask, self.OnClickTransitionMask)

    local menuBinder = self.menuBinder
    UITools.AddSelfButtonClick(self, menuBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, menuBinder.tipsBtn, self.OnClickTipsBtn)
    UITools.AddSelfButtonClick(self, menuBinder.eventMask, self.OnClickMenuMask)
    -- menuBinder.eventMask.onPointEvent = function()
    --     self:OnClickMenuMask()
    -- end

    local homeBinder = self.homeBinder
    UITools.AddSelfButtonClick(self, homeBinder.startBtn, self.OnClickHomeStart)
    UITools.AddSelfButtonClick(self, homeBinder.bg, self.OnClickHomeStart)

    local hu_points_binder = self.my_report_node_binders[ReportType.MaxPointSingle]
    local style2_binder = CommonHelper.GetUIElemBinder(hu_points_binder.style2)
    UITools.AddSelfButtonClick(self, style2_binder.handsBg, self.OnClickHuPointsHands)

    local rare_yi_binder = self.my_report_node_binders[ReportType.RareYi]
    local style2_binder = CommonHelper.GetUIElemBinder(rare_yi_binder.style2)
    UITools.AddSelfButtonClick(self, style2_binder.handsBg, self.OnClickHuPointsHands2)

    local keyWordBinder = self.keyWordBinder
    UITools.AddSelfButtonClick(self, keyWordBinder.changeWordBtn, self.OnClickChangeWord)
    UITools.AddSelfButtonClick(self, keyWordBinder.generateBtn, self.OnClickGenerate)

    local shareBinder = self.shareBinder
    UITools.AddSelfButtonClick(self, shareBinder.closeBtn, self.OnClickShareClose)
    UITools.AddSelfButtonClick(self, shareBinder.facebookBtn, self.OnClickFacebook)
    UITools.AddSelfButtonClick(self, shareBinder.twitterBtn, self.OnClickTwitter)
    UITools.AddSelfButtonClick(self, shareBinder.lineBtn, self.OnClickLine)
    UITools.AddSelfButtonClick(self, shareBinder.saveBtn, self.OnClickSave)

    Event.AddSelfListener(self, NetEvt.getRoomData, self.OnGetRoomData)
    Event.AddSelfListener(self, NetEvt.annualReport, self.OnAnnualReport)
    Event.AddSelfListener(self, NetEvt.annualReportReceiveAward, self.OnAnnualReportReceiveAward)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.share_texture = nil
    if self.alpha_tween ~= nil then
        self.alpha_tween:Kill()
        self.alpha_tween = nil
    end
    if self.transition_timer ~= nil then
        self.transition_timer:Stop()
        self.transition_timer = nil
    end
    self.selectKeywordList = nil
    UIHelper.HideView(UIViewDef.AnnualSelectWord)
    UIHelper.HideView(UIViewDef.Waiting)
    self:PlayDefaultBGM()
    if self.play_story_cor ~= nil then
        coroutine.stop(self.play_story_cor)
        self.play_story_cor = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnMenuTabChange(idx, pre_select_idx)
    --新注册的玩家不显示转场
    if self.annual_report_data.data == nil or #self.annual_report_data.data <= 0 and idx == 3 then
        self.menu_tab_comp:SetSelect(self.menu_idx)
        return
    end

    self.menu_idx = idx
    self:RefreshMenuIdx()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.transitionPanel:SetActive(false)
    uiElemsBinder.canvasGroup:SetActive(true)
end

--[[
    三/四麻切换
]]
function M:OnPersonTabChange(idx, pre_select_idx)
    self.person_idx = idx
    if self.menu_idx == EMenuType.MyReport then
        --有三/四麻标签的， 会自动选择有数据的标签切换，所以要先禁用
        self.is_not_change_data = true
        self:RefreshMyReport()
        self.is_not_change_data = false
    end
end

function M:OnClickMenu()
    local menuNode = self.uiElemsBinder.menuNode
    menuNode:SetActive(not menuNode.activeSelf)
end

function M:OnClickLeft()
    local menu_idx = self.menu_idx
    if menu_idx == EMenuType.MyReport then
        --年度报告
        --self.my_report_pre_idx = self.my_report_idx
        self.my_report_idx = self.my_report_idx - 1
        self:RefreshMyReport(false)
    elseif menu_idx == EMenuType.BigEvent then
        self.big_event_idx = self.big_event_idx - 1
        self:RefreshBigEvent(false)
    end
end

function M:OnClickRight()
    local menu_idx = self.menu_idx
    if menu_idx == EMenuType.MyReport then
        --年度报告
        --logError(string.format("my_report_idx:%s   lenght:%s" ,self.my_report_idx,#self.my_report_node_binders))
        if self.my_report_idx >= #self.my_report_node_binders then
            --换到关键词
            --self.menu_idx = EMenuType.KeyWord
            --self.menu_tab_comp:SetSelect(self.menu_idx)
            --self:RefreshMenuIdx()
            self.transition_idx = 3
            self:RefreshTransition()
        else
            --self.my_report_pre_idx = self.my_report_idx
            self.my_report_idx = self.my_report_idx + 1
            self:RefreshMyReport(true)
        end
    elseif menu_idx == EMenuType.BigEvent then
        if self.big_event_idx >= #self.big_event_node_binders then
            --换到关键词
            --self.menu_idx = EMenuType.MyReport
            --self.menu_tab_comp:SetSelect(self.menu_idx)
            --self:RefreshMenuIdx()
            self.transition_idx = 2
            self:RefreshTransition()
            --新注册的玩家不显示转场
            if self.annual_report_data.data == nil or #self.annual_report_data.data <= 0 then
                self:OnTransitionEnd()
            end
        else
            self.big_event_idx = self.big_event_idx + 1
            self:RefreshBigEvent(true)
        end
    end
end

function M:OnClickTransitionMask()
    --转到下一页
    self.transition_page_idx = self.transition_page_idx + 1
    self:RefreshTransitionPage()
end

function M:OnClickClose()
    self.is_play_bgm = nil
    self:Close()
end

function M:OnClickTipsBtn()
    local contentStr=DateUtil.TransLocalTimeByStr(i18NStr.ANNUAL4_DESCRIPTION_TEXT1).."\n"..i18NStr.ANNUA3_DESCRIPTION_TEXT2
    UIHelper.ShowView(UIViewDef.AnnualReportRule, i18NStr.ANNUAL4_DESCRIPTION_TITLE, contentStr)
end

function M:OnClickHomeStart()
    --self.menu_idx = EMenuType.BigEvent
    --先刷新过场 然后在过场中切换menu
    --self:RefreshMenuIdx()
    self.transition_idx = 1
    self:RefreshTransition()
    self:PlayActMusic()
    CommonHelper.GameFlowLog("activity_report2022_cover_click")
end

function M:OnClickMenuMask()
    self.uiElemsBinder.menuNode:SetActive(false)
end

function M:UpdatePersonComp(idx)
    for __, comp in pairs(self.person_tab_comps) do
        comp:SetSelect(idx)
    end
end

--[[
    年度报告使用独立的背景音乐控制
]]
function M:PlayActMusic()
    self:PlayBGM()
end

function M:PlayBGM()
    local volume_cfg_item = SoundManager.GetVolumeCfgItem(SoundCtrlType.AnnualReport)
    if volume_cfg_item.toggle then
        local bg_name = "bgm_event_annualReport"
        if not SoundManager.IsPlayAudio(SoundType.AnnualReport, bg_name) then
            GameHelper.StopHallBGMTimer() --停止播放背景音乐的时候默认停止大厅bgm的循环
            SoundManager.PlayWithPath(EResType.Audios_annualreport, bg_name, SoundType.AnnualReport, true)
        end
        self.is_play_bgm = true
    end
end

function M:PlayDefaultBGM()
    SoundManager.StopAudioByType(SoundType.AnnualReport)
    GameHelper.PlayDefaultBGM()
end

function M:OnClickHuPointsHands()
    if self.clickpaiPu then
        return
    end
    self.clickpaiPu=true
    self.timerTable:Append(function()
        self.clickpaiPu=false
    end,2,1)
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    replayModel:getRoomData(false,  self.paipu_id)
end

function M:OnClickHuPointsHands2()
    if self.clickpaiPu then
        return
    end
    self.clickpaiPu=true
    self.timerTable:Append(function()
        self.clickpaiPu=false
    end,2,1)
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    replayModel:getRoomData(false,  self.paipu_id)
end

function M:OnClickChangeWord()
    CommonHelper.GameFlowLog("activity_report2022_keyword_btn_change_click")
    UIHelper.ShowView(UIViewDef.AnnualSelectWord, self.secondKeywordList, self.annual_report_data, function(keywordList)
        self.selectKeywordList = keywordList
        self:RefreshKeyWord()
    end, self.selectKeywordList)
end

function M:OnClickGenerate()
    local uiElemsBinder = self.uiElemsBinder
    GameModules.UIMgr:HideClickEffect()
    local keyWordBinder = self.keyWordBinder
    local is_change_active = keyWordBinder.changeWordBtn.gameObject.activeSelf
    if is_change_active then
        keyWordBinder.changeWordBtn.gameObject:SetActive(false)
    end
    keyWordBinder.generateBtn.gameObject:SetActive(false)
    self.roleInfoBinder.hideBtn:SetActive(false)
    uiElemsBinder.menuBtn.gameObject:SetActive(false)

    --先截图
    local uiCamera = GameModules.UIMgr:GetCamera()
    local texture = csharp.ScreenCaptureComp.CaptureWithCamera(uiCamera, DeviceManager.GetScreenWidth(), DeviceManager.GetScreenHeight())
    uiElemsBinder.sharePanel:SetActive(true)
    local shareBinder = self.shareBinder
    shareBinder.rawImage.texture = texture
    --shareBinder.rawImage:SetNativeSize()
    self.share_texture = texture

    if is_change_active then
        keyWordBinder.changeWordBtn.gameObject:SetActive(true)
    end
    keyWordBinder.generateBtn.gameObject:SetActive(true)
    self.roleInfoBinder.hideBtn:SetActive(true)
    uiElemsBinder.menuBtn.gameObject:SetActive(true)
    CommonHelper.ShowTips(i18NStr.ANNUAL_CAP_TIPS)
    CommonHelper.GameFlowLog("activity_report2022_keyword_btn_image_click")
end

function M:OnClickShareClose()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.sharePanel:SetActive(false)
end

function M:GetShareAward()
    if self.annual_report_data ~= nil and not self.annual_report_data.hasReceived then
        self.activityModel:annualReportReceiveAward(self.activity_data.activityId)
        self.annual_report_data.hasReceived = true
    end
end

function M:OnClickFacebook()
    self:GetShareAward()
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://www.facebook.com/login")
    else
        CommonHelper.FacebookShareTexture(self.share_texture)
    end
    CommonHelper.GameFlowLog("activity_report2022_keyword_facebook_click")
end

function M:OnClickTwitter()
    self:GetShareAward()
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://x.com")
    else
        CommonHelper.TwitterShareTexture(self.share_texture, i18NStr.ANNUAL_SHARE_TEXT)
    end

    CommonHelper.GameFlowLog("activity_report2022_keyword_twitter_click")
end

function M:OnClickLine()
    self:GetShareAward()
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://www.line.me")
    else
        CommonHelper.LineShareTexture(self.share_texture)
    end
    CommonHelper.GameFlowLog("activity_report2022_keyword_line_click")
end

function M:OnClickSave()
    local save_file_path, save_file_name = CommonHelper.SaveTexture(self.share_texture)
    CommonHelper.MoveTSaveTexture(save_file_path, save_file_name)
    if csharp.Application.platform == csharp.RuntimePlatform.WindowsPlayer
    or csharp.Application.isEditor  
    or csharp.Application.platform == csharp.RuntimePlatform.OSXPlayer
    or csharp.Application.platform == csharp.RuntimePlatform.LinuxPlayer then
       CommonHelper.ShowTips(i18NStr.SAVE_PHOTO_SUCCESS_PC_TIP)
   else
        CommonHelper.ShowTips(i18NStr.SAVE_PHOTO_SUCCESS_TIPS)
   end
   CommonHelper.GameFlowLog("activity_report2022_keyword_save_click")
end

function M:ShowHandCard(handsRoot, cardBg, idx, flag, is_hu_card, is_cover)
    local cardGo
    if idx == 1 then
        cardGo = cardBg
        cardGo:SetActive(true)
    else
        cardGo = FunctionUtil.newObject(cardBg, handsRoot)
    end
    --2025.1.10 修改牌显示  指定默认牌面 和 牌被
    local elemsBinder = UIHelper.ShowCardFlag(cardGo, flag, self.uiResLoaderCmptCache)
    elemsBinder.selectBg:SetActive(is_hu_card)
    if is_hu_card then
        cardGo.transform.localScale = cache_vec3:Set(1.1, 1.1, 1.1)
    else
        cardGo.transform.localScale = cache_vec3:Set(1, 1, 1)
    end
    if is_cover then
        UIHelper.ShowCardBack(cardGo, self.uiResLoaderCmptCache)
    end
end

function M:ShowHandCardSpace(handsRoot, cardSpace, idx)
    if idx == 1 then
        cardSpace:SetActive(true)
    else
        FunctionUtil.newObject(cardSpace, handsRoot)
    end
end

function M:ShowHuCards(handsRoot, cardBg, cardSpace, maxHuCard, maxHuHandCards, maxHuFuLouList)
    --清理掉之前的残留 (Clone)
    local childCount = handsRoot.childCount
    for i = 1, childCount do
        local trans = handsRoot:GetChild(i - 1)
        if string.find(trans.gameObject.name, "(Clone)") ~= nil then
            FunctionUtil.destroy(trans.gameObject)
        end
    end
    GameHelper.SortHands(maxHuHandCards)
    --先显示手牌，然后显示附露， 在显示胡的牌，中间的加一个Space间隔
    local cardIdx = 0
    local is_skip_hu = false --自摸的时候需要去掉手牌上的hu的牌
    local is_tianhu = FunctionUtil.IsLuaNil(maxHuCard) or maxHuCard == 0
    local hands_len = #maxHuHandCards
    for _, flag in ipairs(maxHuHandCards) do
        if is_tianhu and _ == hands_len then
            --天胡
            maxHuCard = flag
        elseif flag == maxHuCard and not is_skip_hu then
            is_skip_hu = true
        else
            cardIdx = cardIdx + 1
            self:ShowHandCard(handsRoot, cardBg, cardIdx, flag)
        end
    end
    cardIdx = cardIdx + 1
    self:ShowHandCardSpace(handsRoot, cardSpace, cardIdx)
    --附露
    if not FunctionUtil.IsLuaNil(maxHuFuLouList)  then
        for _, fu_lou_info in ipairs(maxHuFuLouList) do
            fu_lou_info = Json.decode(fu_lou_info)
            maxHuFuLouList[_] = fu_lou_info
            if GameHelper.IsActionChi(fu_lou_info.action_type) then
                GameHelper.SortHands(fu_lou_info.group_cards)
            end
            if GameHelper.IsActionGang(fu_lou_info.action_type) and #fu_lou_info.group_cards < 4 then
                if fu_lou_info.action_type == EMjActionType.ActionBuGang then
                    if #fu_lou_info.group_cards <= 2 then
                        table.insert(fu_lou_info.group_cards, fu_lou_info.bu_gang_peng_card)
                    end
                end
                table.insert(fu_lou_info.group_cards, fu_lou_info.card)
            end
            
            if fu_lou_info.action_type == EMjActionType.ActionPeng and #fu_lou_info.group_cards < 3 then
                table.insert(fu_lou_info.group_cards, fu_lou_info.card)
            end
            if GameHelper.IsActionChi(fu_lou_info.action_type) and #fu_lou_info.group_cards < 3 then
                table.insert(fu_lou_info.group_cards, fu_lou_info.card)
                GameHelper.SortHands(fu_lou_info.group_cards)
            end
        end
        GameHelper.SortFuLouList2(maxHuFuLouList)
        for _, fu_lou_info in ipairs(maxHuFuLouList) do
            --暗杠红色在中间
            if fu_lou_info.action_type == EMjActionType.ActionAnGang then
                for __, flag in ipairs(fu_lou_info.group_cards) do
                    if GameHelper.IsChiBaoPai(flag) and (__ ~= 2 or __ ~= 3) then
                        local swap_card = fu_lou_info.group_cards[2]
                        fu_lou_info.group_cards[2] = flag
                        fu_lou_info.group_cards[__] = swap_card
                        break
                    end
                end
            end
            for __, flag in ipairs(fu_lou_info.group_cards) do
                cardIdx = cardIdx + 1
                local is_cover = fu_lou_info.action_type == EMjActionType.ActionAnGang and (__ == 1 or __ == 4)
                self:ShowHandCard(handsRoot, cardBg, cardIdx, flag, false, is_cover)
            end
        end
    end
    cardIdx = cardIdx + 1
    self:ShowHandCardSpace(handsRoot, cardSpace, cardIdx)
    --胡牌
    cardIdx = cardIdx + 1
    self:ShowHandCard(handsRoot, cardBg, cardIdx, maxHuCard, true)
end

--[[
    翻页效果
]]
function M:ShowTurnPageEff(is_forward, to_out_go, to_in_go, to_out_binder, to_in_binder)
    local distance = 2000
    local move_t = 0.6
    to_out_go.transform:DOKill()
    to_in_go.transform:DOKill()
    if self.alpha_tween ~= nil then
        self.alpha_tween:Kill()
        self.alpha_tween = nil
    end
    --禁用上面的动画
    if to_out_binder.animator ~= nil then
        to_out_binder.animator.enabled = false
    end
    if to_in_binder.animator ~= nil then
        to_in_binder.animator.enabled = true
    end
    
    if is_forward then
        to_out_go:SetActive(true)
        local tween = to_out_go.transform:DOLocalMove(cache_vec3:Set(-distance, 0, 0), move_t)
        tween:SetEase(csharp.Ease.OutCubic)
        tween:OnComplete(function()
            to_out_go.transform.localPosition = cache_vec3:Set(0, 0, 0)
            to_out_go:SetActive(false)
        end)
        local property = FunctionUtil.GetCanvasGroupAlphaProperty()
        local alpha_tween = csharp.Util.DOTweenFloatTo(function(x)
            property:Set(to_out_binder.canvasGroup, x, nil)
        end, 1, 0, move_t)
        alpha_tween:SetEase(csharp.Ease.InSine)
        self.alpha_tween = alpha_tween
        alpha_tween:OnComplete(function()
            property:Destroy()
            self.alpha_tween = nil
        end)

        to_in_go.transform.localPosition = cache_vec3:Set(distance, 0, 0)
        local tween2 = to_in_go.transform:DOLocalMove(cache_vec3:Set(0, 0, 0), move_t)
        tween2:SetEase(csharp.Ease.OutCubic)
    else
        to_out_go:SetActive(true)
        local tween = to_out_go.transform:DOLocalMove(cache_vec3:Set(distance, 0, 0), move_t)
        tween:SetEase(csharp.Ease.OutCubic)
        tween:OnComplete(function()
            to_out_go.transform.localPosition = cache_vec3:Set(0, 0, 0)
            to_out_go:SetActive(false)
        end)
        local property = FunctionUtil.GetCanvasGroupAlphaProperty()
        local alpha_tween = csharp.Util.DOTweenFloatTo(function(x)
            property:Set(to_out_binder.canvasGroup, x, nil)
        end, 1, 0, move_t)
        alpha_tween:SetEase(csharp.Ease.InSine)
        self.alpha_tween = alpha_tween
        alpha_tween:OnComplete(function()
            self.alpha_tween = nil
            property:Destroy()
        end)

        to_in_go.transform.localPosition = cache_vec3:Set(-distance, 0, 0)
        local tween2 = to_in_go.transform:DOLocalMove(cache_vec3:Set(0, 0, 0), move_t)
        tween2:SetEase(csharp.Ease.OutCubic)
    end
end

function M:ShowContent(content_key, contentType, on_play_end, eff_delay_t)
    --storyBinder.storyContent.text = i18NStr[content_key]
    if contentType == 1 and self.transitionBinder then
        self.transitionBinder.contentTxt.text = ""
    elseif contentType == 2 and self.dialog_binder then
        self.dialog_binder.contentTxt.text = ""
        --print("正在打印contentType为2的数据")
        if self.transition_timer ~= nil then
            self.uiElemsBinder.menuBtn.gameObject:SetActive(true)
            self.transition_timer:Stop()
        end
    end
    self.contentType = contentType
    if self.play_story_cor ~= nil then
        coroutine.stop(self.play_story_cor)
        self.play_story_cor = nil
    end
    self.play_story_cor = coroutine.start(self.PrintStoryContent, self, i18NStr[content_key], contentType, on_play_end, eff_delay_t)
end

--打字机效果
function M:PrintStoryContent(content, contentType, on_play_end, eff_delay_t)
    if eff_delay_t ~= nil and eff_delay_t > 0 then
        coroutine.wait(eff_delay_t)
    end
    local tb = {}
    for char in string.gmatch(content,"[%z\1-\127\194-\244][\128-\191]*") do
        table.insert(tb,char)
    end
    self.can_play_next = false
    local str = ""
    for k,v in pairs(tb) do
        str = str..v
        if self.contentType == 1 and self.transitionBinder then
            self.transitionBinder.contentTxt.text = str
        elseif self.contentType == 2 and self.dialog_binder then
            self.dialog_binder.contentTxt.text = str
        end
        --print("正在打印："..str.."    当前的type："..self.contentType.."    函数的type："..contentType)
        coroutine.wait(0.004)
    end
    --TODO 引用问题
    self.can_play_next = true
    if on_play_end ~= nil then
        on_play_end()
    end
end

function M:RefreshMenuIdx()
    for idx, node in ipairs(self.menu_idx_to_node) do
        if idx == self.menu_idx then
            node:SetActive(true)
        else
            node:SetActive(false)
        end
    end
    local idx = self.menu_idx
    local uiElemsBinder = self.uiElemsBinder
    if idx == EMenuType.HomePage then
        uiElemsBinder.canvasGroup:SetActive(true)
        --隐藏公用箭头
        uiElemsBinder.leftArrow:SetActive(false)
        uiElemsBinder.rightArrow:SetActive(false)
        local homeBinder = self.homeBinder
        homeBinder.timeTxt.text =DateUtil.TransLocalTimeByStr(i18NStr.ANNUAL4_DESCRIPTION_TEXT1)
        self.transition_idx = 1
        --暂停背景音乐播放
        SoundManager.StopAudioByType(SoundType.AnnualReport)
        --封面不显示二维码
        uiElemsBinder.lookNode:SetActive(false)
    elseif idx == EMenuType.MyReport then
        --强制跳转到首页
        self.my_report_idx = 1
        self.my_report_pre_idx = nil
        self.transition_idx = 3
        self:RefreshMyReport()
        self:PlayActMusic()
        uiElemsBinder.lookNode:SetActive(true)
    elseif idx == EMenuType.BigEvent then
        self.big_event_idx = 1
        self.big_event_pre_idx = nil
        self.transition_idx = 2
        self:RefreshBigEvent()
        self:PlayActMusic()
        uiElemsBinder.lookNode:SetActive(true)
    elseif idx == EMenuType.KeyWord then
        self.transition_idx = 3
        self:RefreshKeyWord()
        self:PlayActMusic()
        uiElemsBinder.lookNode:SetActive(true)
        CommonHelper.GameFlowLog("activity_report2022_keyword_display")
        if self.activity_data.showType ~= 1 then
            self.activityModel:annualReportMarkRead(self.activity_data.activityId)
        end
    end
    self.menu_tab_comp:SetSelect(idx)
end

--[[
    过场
]]
function M:RefreshTransition()
    local uiElemsBinder = self.uiElemsBinder
    local transitionBinder = self.transitionBinder
    uiElemsBinder.canvasGroup:SetActive(false)
    uiElemsBinder.transitionPanel:SetActive(true)
    transitionBinder.firstShowNode:SetActive(false)
    local idx = self.transition_idx
    uiElemsBinder.menuBtn.gameObject:SetActive(true)
    if idx == 1 then
        transitionBinder.firstShowNode:SetActive(true)
        transitionBinder.reportNode:SetActive(false)
        uiElemsBinder.menuBtn.gameObject:SetActive(false)
        SoundManager.PlayWithPath(EResType.Audios_annualreport, "report_enter", SoundType.AnnualReportUI, false)
        if self.transition_timer ~= nil then
            self.transition_timer:Stop()
        end
        self.transition_timer = Timer.New(function()
            transitionBinder.reportNode:SetActive(true)
            --开始过场后都page_idx 都是从1开始播放
            self.transition_page_idx = 1
            self:RefreshTransitionPage(0.8)
            uiElemsBinder.menuBtn.gameObject:SetActive(true)
        end, 2.2, false, true)
        self.transition_timer:Start()
        --后续用动画代替
        -- Timer.New(function()
        --     transitionBinder.firstShowNode:SetActive(false)
        -- end, 0.5, false, true):Start()
    else
        transitionBinder.reportNode:SetActive(true)
        --开始过场后都page_idx 都是从1开始播放
        self.transition_page_idx = 1
        self:RefreshTransitionPage(0.8)
    end
    
end

function M:OnTransitionEnd()
    local idx = self.transition_idx
    local uiElemsBinder = self.uiElemsBinder
    self.transition_idx = self.transition_idx + 1
    uiElemsBinder.canvasGroup:SetActive(true)
    uiElemsBinder.transitionPanel:SetActive(false)
    if idx == 1 then
        self.menu_idx = EMenuType.BigEvent
        self.menu_tab_comp:SetSelect(self.menu_idx)
    elseif idx == 2 then
        self.menu_idx = EMenuType.MyReport
        self.menu_tab_comp:SetSelect(self.menu_idx)
    elseif idx == 3 then
        self.menu_idx = EMenuType.KeyWord
        self.menu_tab_comp:SetSelect(self.menu_idx)
    end
    self:RefreshMenuIdx()
end

function M:RefreshTransitionPage(eff_delay_t)
    local uiElemsBinder = self.uiElemsBinder
    local idx = self.transition_idx
    local transitionBinder = self.transitionBinder
    local page_idx = self.transition_page_idx
    transitionBinder.arrow:SetActive(false)
    if idx == 1 then
        if page_idx == 1 then
            self:ShowContent("ANNUAL2_TRANSITION_1", 1, function()
                transitionBinder.arrow:SetActive(true)
            end, eff_delay_t)
        elseif page_idx == 2 then
            --transitionBinder.contentTxt.text = i18NStr.ANNUAL_TRANSITION_2
            self:ShowContent("ANNUAL2_TRANSITION_2", 1, function()
                transitionBinder.arrow:SetActive(true)
            end, eff_delay_t)
        elseif page_idx == 3 then
            --transitionBinder.contentTxt.text = i18NStr.ANNUAL_TRANSITION_3
            self:ShowContent("ANNUAL2_TRANSITION_3", 1, function()
                transitionBinder.arrow:SetActive(true)
            end, eff_delay_t)
        else
            --播放完成， 进入下一个Menu
            self:OnTransitionEnd()
        end
    elseif idx == 2 then
        if page_idx == 1 then
            --transitionBinder.contentTxt.text = i18NStr.ANNUAL_TRANSITION_4
            self:ShowContent("ANNUAL_TRANSITION_4", 1, function()
                transitionBinder.arrow:SetActive(true)
            end, eff_delay_t)
        elseif page_idx == 2 then
            --transitionBinder.contentTxt.text = i18NStr.ANNUAL_TRANSITION_5
            self:ShowContent("ANNUAL_TRANSITION_5", 1, function()
                transitionBinder.arrow:SetActive(true)
            end, eff_delay_t)
        else
            --播放完成， 进入下一个Menu
            self:OnTransitionEnd()
        end
    elseif idx == 3 then
        if page_idx == 1 then
            --transitionBinder.contentTxt.text = i18NStr.ANNUAL_TRANSITION_6
            self:ShowContent("ANNUAL_TRANSITION_6", 1, function()
                transitionBinder.arrow:SetActive(true)
            end, eff_delay_t)
        elseif page_idx == 2 then
            --transitionBinder.contentTxt.text = i18NStr.ANNUAL_TRANSITION_7
            local login_data = GameModules.ModelMgr:GetModel(EModelType.SDK):GetLoginData()
            local strConent
            if login_data.user.registerAt <= 1735891140 then
                strConent = "ANNUAL2_TRANSITION_6"
            else
                strConent = "ANNUAL2_TRANSITION_7"
            end
            self:ShowContent(strConent, 1, function()
                transitionBinder.arrow:SetActive(true)
            end, eff_delay_t)
        else
            --播放完成， 进入下一个Menu
            self:OnTransitionEnd()
        end
    end
    
end

function M:RefreshBigEvent(is_forward)
    local annual_report_data = self.annual_report_data
    local report_data = annual_report_data.data[1]
    local uiElemsBinder = self.uiElemsBinder
    local bigEventBinder = self.bigEventBinder
    for idx, node in ipairs(bigEventBinder.nodes) do
        if idx == self.big_event_idx then
            node:SetActive(true)
        else
            node:SetActive(false)
        end
    end
    local cur_binder = self.big_event_node_binders[self.big_event_idx]
    FunctionUtil.SetCanvasGroupAlpha(cur_binder.canvasGroup, 1)
    cur_binder.titleName.text = i18NStr.ANNUAL_COMMON_6
    cur_binder.titleName2.text = i18NStr.ANNUAL_NEWS_TITLE3

    local dialog_binder = self.dialog_binder
    dialog_binder.nameTxt.text = i18NStr.ANNUAL_NEWS_REPORTER
    local idx = self.big_event_idx
    --更新箭头
    if idx <= 1 then
        uiElemsBinder.leftBtn.gameObject:SetActive(false)
        uiElemsBinder.leftArrow:SetActive(false)
    else
        uiElemsBinder.leftBtn.gameObject:SetActive(true)
        uiElemsBinder.leftArrow:SetActive(true)
    end
    --右边箭头需要一直显示， 进入下一个Menu
    uiElemsBinder.rightBtn.gameObject:SetActive(true)
    uiElemsBinder.rightArrow:SetActive(true)
    -- if idx >= #self.big_event_node_binders then
    --     uiElemsBinder.rightBtn.gameObject:SetActive(false)
    --     uiElemsBinder.rightArrow:SetActive(false)
    -- else
    --     uiElemsBinder.rightBtn.gameObject:SetActive(true)
    --     uiElemsBinder.rightArrow:SetActive(true)
    -- end
    local eff_delay_t = 0.6
    dialog_binder.arrow:SetActive(false)
    if idx == 1 then
        self:ShowContent("ANNUAL4_3_1_TEXT", 2, function()
            --显示箭头
            dialog_binder.arrow:SetActive(true)
        end, 0)
--[[        if LocalizationUtil.GetLanguage() == LanguageType.Chinese or LocalizationUtil.GetLanguage() == LanguageType.ChineseSimplified or LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
            cur_binder.sixteen.gameObject:SetActive(true)
        else
            cur_binder.sixteen.gameObject:SetActive(false)
        end]]
        for k,v in pairs(cur_binder.lans) do
            csharp.Util.ForceRebuildLayoutImmediate(v:GetComponent("RectTransform"))
        end
    elseif idx == 2 then
        --一番街成立 删掉
        --版本更新记录
        --dialog_binder.contentTxt.text = i18NStr.ANNUAL_NEWS_1
        self:ShowContent("ANNUAL4_3_2_TEXT", 2, function()
            --显示箭头
            dialog_binder.arrow:SetActive(true)
        end, 0)
    --[[elseif idx == 4 then
        cur_binder.lanList[1].text = i18NStr.ANNUAL3_FEEDBACK_STATS_1
        cur_binder.lanList[2].text = i18NStr.ANNUAL3_FEEDBACK_STATS_2
        cur_binder.lanList[3].text = i18NStr.ANNUAL3_FEEDBACK_STATS_3
        cur_binder.lanList[4].text = i18NStr.ANNUAL2_FEEDBACK_1
        cur_binder.lanList[5].text = i18NStr.ANNUAL2_FEEDBACK_2
        cur_binder.lanList[6].text = i18NStr.ANNUAL2_FEEDBACK_3
        --重要功能回溯
        self:ShowContent("ANNUAL3_FEEDBACK_POPUP", 2, function()
            dialog_binder.arrow:SetActive(true)
        end, eff_delay_t)]]
    elseif idx == 4 then
        cur_binder.lanList[1].text = i18NStr.ANNUAL3_USERS_STATS_1
        cur_binder.lanList[2].text = i18NStr.ANNUAL3_USERS_STATS_2
        cur_binder.lanList[3].text = i18NStr.ANNUAL3_USERS_STATS_3
        --人口发展
        --dialog_binder.contentTxt.text = i18NStr.ANNUAL_NEWS_2
        self:ShowContent("ANNUAL4_4_TEXT", 2, function()
            dialog_binder.arrow:SetActive(true)
        end, eff_delay_t)
    elseif idx == 3 then
        --一年活动
        cur_binder.titleTxt.text = i18NStr.ANNUAL_NEWS_JOIN
        local all_acitivtys = {4001, 4002, 4003, 4004, 4005, 4006, 4007, 4008, 4009}
        local loginInActivities = {}
        if report_data ~= nil then
            loginInActivities = report_data.loginInActivities
        end
        for _, t in ipairs(all_acitivtys) do
            local go = UIHelper.GetChildObj(cur_binder.activitysNode, cur_binder.activity, _)
            local binder = CommonHelper.GetUIElemBinder(go)
            binder.nameTxt.text = i18NStr["ANNUAL4_NEWS_ACTIVITY_" .. _]
            binder.nameTxt.color = big_event_color[1]
            local bg_res_name = "activity_frame_milepost_lamp02"
            for __, t2 in ipairs(loginInActivities) do
                if t2 == t then
                    bg_res_name = "activity_frame_milepost_lamp01"
                    binder.nameTxt.color = big_event_color[2]
                    break
                end
            end
            binder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.AnnualReportBigNews, bg_res_name)
        end
        UIHelper.HideLeftObj(cur_binder.activitysNode, #all_acitivtys)
        if #loginInActivities > 2 then
            --dialog_binder.contentTxt.text = i18NStr.ANNUAL_NEWS_7
            self:ShowContent("ANNUAL4_3_3_TEXT1", 2, function()
                dialog_binder.arrow:SetActive(true)
            end, eff_delay_t)
        else
            --dialog_binder.contentTxt.text = i18NStr.ANNUAL_NEWS_8
            self:ShowContent("ANNUAL4_3_3_TEXT2", 2, function()
                dialog_binder.arrow:SetActive(true)
            end, eff_delay_t)
        end
    end

    --滑动效果
    if is_forward ~= nil then
        local to_out_go
        local to_in_go
        local to_out_binder
        local to_in_binder
        local pre_idx = self.big_event_pre_idx
        if is_forward then
            if pre_idx == nil then
                pre_idx = idx - 1
            end
            to_out_go = bigEventBinder.nodes[pre_idx]
            to_out_binder = self.big_event_node_binders[pre_idx]
            to_in_go= bigEventBinder.nodes[idx]
            to_in_binder = self.big_event_node_binders[idx]
        else
            if pre_idx == nil then
                pre_idx = idx + 1
            end
            to_out_go = bigEventBinder.nodes[pre_idx]
            to_out_binder = self.big_event_node_binders[pre_idx]
            to_in_go = bigEventBinder.nodes[idx]
            to_in_binder = self.big_event_node_binders[idx]
        end
        self:ShowTurnPageEff(is_forward, to_out_go, to_in_go, to_out_binder, to_in_binder)
        self.big_event_pre_idx = idx
    else
        if cur_binder.animator ~= nil then
            cur_binder.animator.enabled = true
        end
    end
end

--[[
    获取当前展示的信息
    1.优先展示有数据的页
    2.优先展示4麻
]]
function M:GetBiggestShowInfo(playercount_to_info, data, cur_player_count, key)
    if key == nil then
        key = "cardList"
    end
    local show_info = playercount_to_info[cur_player_count]
    local player_count
    if not self.is_from_logview and not self.is_not_change_data then
        --优先展示有数据的页
        if key == nil or key == "cardList" then
            if show_info == nil or #show_info.cardList <= 0 then
                for k, v in ipairs(data) do
                    if #v.cardList > 0 then
                        show_info = v
                        player_count = v.playerCount
                        break
                    end
                end
            else
                if cur_player_count ~= 4 then
                    --优先展示4麻
                    local info_4 = playercount_to_info[4]
                    if info_4 ~= nil and #info_4.cardList > 0 then
                        player_count = 4
                        show_info = info_4
                    end
                end
            end
        elseif key == "roomCnt" then
            if show_info == nil or show_info.roomCnt <= 0 then
                for k, v in ipairs(data) do
                    if v.roomCnt > 0 then
                        show_info = v
                        player_count = v.playerCount
                        break
                    end
                end
            else
                if cur_player_count ~= 4 then
                    --优先展示4麻
                    local info_4 = playercount_to_info[4]
                    if info_4 ~= nil and info_4.roomCnt > 0 then
                        player_count = 4
                        show_info = info_4
                    end
                end
            end
        end

        --切换标签
        if player_count ~= nil then
            if player_count == 4 then
                self:UpdatePersonComp(1)
            elseif player_count == 3 then
                self:UpdatePersonComp(2)
            else
                self:UpdatePersonComp(3)
            end
        end
    end
    return show_info, player_count
end

function M:RefreshMyReport(is_forward)
    local annual_report_data = self.annual_report_data
    local report_data = annual_report_data.data[1]
    local uiElemsBinder = self.uiElemsBinder
    local myReportBinder = self.myReportBinder
    for idx, node in ipairs(myReportBinder.nodes) do
        if idx == self.my_report_idx then
            node:SetActive(true)
        else
            node:SetActive(false)
        end
    end
    --myReportBinder.commonPersonNode:SetActive(false)
    local cur_binder = self.my_report_node_binders[self.my_report_idx]
    FunctionUtil.SetCanvasGroupAlpha(cur_binder.canvasGroup, 1)
    local idx = self.my_report_idx
    --更新箭头
    if idx <= 1 then
        uiElemsBinder.leftBtn.gameObject:SetActive(false)
        uiElemsBinder.leftArrow:SetActive(false)
    else
        uiElemsBinder.leftBtn.gameObject:SetActive(true)
        uiElemsBinder.leftArrow:SetActive(true)
    end
    --右边箭头需要一直显示， 进入下一个Menu
    uiElemsBinder.rightBtn.gameObject:SetActive(true)
    uiElemsBinder.rightArrow:SetActive(true)
    -- if idx >= #self.my_report_node_binders then
    --     uiElemsBinder.rightBtn.gameObject:SetActive(false)
    --     uiElemsBinder.rightArrow:SetActive(false)
    -- else
    --     uiElemsBinder.rightBtn.gameObject:SetActive(true)
    --     uiElemsBinder.rightArrow:SetActive(true)
    -- end
    local person_tab_comp = self.person_tab_comps[idx]
    if idx == 1 then
        if report_data == nil then
            self:JumpShow(is_forward)
            return
        end
        --注册
        local login_data = GameModules.ModelMgr:GetModel(EModelType.SDK):GetLoginData()
        --local date_t = os.date("*t", login_data.user.registerAt)
        --local regist_day_str = LuaUtil.StringFormat(, date_t.year, date_t.month, date_t.day)
        --cur_binder.registDay.text = regist_day_str
        cur_binder.registDay.text =string.format(i18NStr.ANNUAL_REGIST_DAY,DateUtil.FormatServerTime(login_data.user.registerAt))

        local registerDays = report_data.registerDays or 1
        if registerDays < 31 then
            cur_binder.welcomeTxt1.text = string.format(i18NStr.ANNUAL4_6_TEXT_DAY,registerDays)
        elseif registerDays < 365 then
            local month = math.floor(registerDays / 30)
            cur_binder.welcomeTxt1.text = string.format(i18NStr.ANNUAL4_6_TEXT_MONTH,month)
        elseif registerDays >= 365 then
            local year = math.floor(registerDays / 365)
            local month = math.floor((registerDays - (year * 365)) / 30)
            if month == 0 then
                cur_binder.welcomeTxt1.text = string.format(i18NStr.ANNUAL4_6_TEXT_YEAR_ONLY,year)
            else
                cur_binder.welcomeTxt1.text = string.format(i18NStr.ANNUAL4_6_TEXT_YEAR,year,month)
            end
        end

        --cur_binder.welcomeTxt.text = i18NStr.ANNUAL3_REGIST_DES
        cur_binder.desTxt.text = i18NStr.ANNUAL4_6_TEXT
        local skin_id = self.playerModel:GetUseSkinID()
        local role_id = self.playerModel:GetCurRoleID()
        local model = 0--self.playerModel:GetUseModel()

        UIHelper.LoadRoleImg(role_id, skin_id, model, self.uiResLoaderCmptCache, cur_binder.roleImg, EnumDefine.ShowRolePanel.AnnualReportHead)
        cur_binder.tagName.text = i18NStr.ANNUAL_REGIST_NAME
        cur_binder.tagUID.text = i18NStr.ANNUAL_REGIST_UID
        cur_binder.tagDay.text = i18NStr.ANNUAL_REGIST_DATE
        cur_binder.nameTxt.text = self.playerModel:GetNickName()
        if self.hide_uid_toggle:IsSelect() then
            cur_binder.uIDTxt.text = hide_uid_str
        else
            cur_binder.uIDTxt.text = self.playerModel:GetUserID()
        end
        --local regist_day_str = LuaUtil.StringFormat(i18NStr.ANNUA_COMMON_DAY, date_t.year, date_t.month, date_t.day)
        --cur_binder.registDay2.text = regist_day_str
        cur_binder.registDay2.text =string.format(i18NStr.ANNUA_COMMON_DAY,DateUtil.FormatServerTime(login_data.user.registerAt))
    elseif idx == 2 then
        --游戏生涯
        --1月15日 00:00前 日区时间注册用户展示
        if report_data == nil then
            self:JumpShow(is_forward)
            return
        end
        if report_data.gameCnt > 0 then
            cur_binder.style1:SetActive(false)
            cur_binder.style2:SetActive(true)

            local style2_binder = CommonHelper.GetUIElemBinder(cur_binder.style2)
            style2_binder.contentTxt1.text = string.format(i18NStr.ANNUAL_OVERVIEW_1, report_data.loginDays)
            style2_binder.contentTxt2.text = string.format(i18NStr.ANNUAL_OVERVIEW_2, FormatUtil.FormatThreeNum(report_data.gameCnt))
            style2_binder.contentTxt3.text = string.format(i18NStr.ANNUAL_OVERVIEW_3, FormatUtil.FormatThreeNum(report_data.outCards))
            -- local think_time_t = DateUtil.Sec2HMS(130)
            -- if think_time_t.hour > 0 then
            --     style2_binder.contentTxt4.text = string.format(i18NStr.ANNUAL_OVERVIEW_4, think_time_t.hour, think_time_t.min, think_time_t.sec)
            -- elseif think_time_t.min > 0 then
            --     style2_binder.contentTxt4.text = string.format(i18NStr.ANNUAL_OVERVIEW_5, think_time_t.min, think_time_t.sec)
            -- else
            --     style2_binder.contentTxt4.text = string.format(i18NStr.ANNUAL_OVERVIEW_6, think_time_t.sec)
            -- end
            style2_binder.contentTxt4.text = string.format(i18NStr.ANNUAL_OVERVIEW_7, report_data.avgThinkTime)
        else
            cur_binder.style1:SetActive(true)
            cur_binder.style2:SetActive(false)
            local style1_binder = CommonHelper.GetUIElemBinder(cur_binder.style1)
            style1_binder.contentTxt.text = string.format(i18NStr.ANNUAL_OVERVIEW_1, report_data.loginDays)
            style1_binder.contentTxt2.text = i18NStr.ANNUAL_OVERVIEW_8
        end
    elseif idx ==3 then
        --最喜欢玩法
        if report_data == nil or report_data.mostPlayType <= 0 then
            self:JumpShow(is_forward)
            return
        end
        cur_binder.title.text=i18NStr.ANNUAL3_PLAY_1
    --Stage4   = 1, // 段位战 - 4人
    --Stage3   = 2, // 段位战 - 3人
    --Official = 3, // 休闲场 - 大会战
    --Taiwan   = 4, // 休闲场 - 16张
    --OneGame  = 5, // 休闲场 - 一局战
    --TwoGame  = 6, // 休闲场 - 清一色试炼
    --Command  = 7, // 休闲场 - 指令战
    --Friend   = 8, // 自建场 - 友人战
    --Self     = 9, // 自建场 - 自设赛
    --StageAll     = 10, // 段位战 - all
    --Seventeen     = 11, // 休闲场 - 十七步
    --Bleeding     = 12, // 休闲场 - 怒涛站
        if report_data.mostPlayType ==1 then
            cur_binder.gamesTitle.text=i18NStr.LOG_VIEW_TAB_NAME_2.."・"..MatchTypeName[report_data.mostPlayType]
        elseif report_data.mostPlayType ==2 then
            cur_binder.gamesTitle.text=i18NStr.LOG_VIEW_TAB_NAME_2.."・"..MatchTypeName[report_data.mostPlayType]
        elseif report_data.mostPlayType ==3 then
            cur_binder.gamesTitle.text=i18NStr.LOG_VIEW_TAB_NAME_6.."・"..MatchTypeName[report_data.mostPlayType]
        elseif report_data.mostPlayType ==4 then
            cur_binder.gamesTitle.text=i18NStr.LOG_VIEW_TAB_NAME_6.."・"..MatchTypeName[report_data.mostPlayType]
        elseif report_data.mostPlayType ==5 then
            cur_binder.gamesTitle.text=i18NStr.LOG_VIEW_TAB_NAME_6.."・"..MatchTypeName[report_data.mostPlayType]
        elseif report_data.mostPlayType ==6 then
            cur_binder.gamesTitle.text=i18NStr.LOG_VIEW_TAB_NAME_6.."・"..MatchTypeName[report_data.mostPlayType]
        elseif report_data.mostPlayType ==7 then
            cur_binder.gamesTitle.text=i18NStr.LOG_VIEW_TAB_NAME_6.."・"..MatchTypeName[report_data.mostPlayType]
        elseif report_data.mostPlayType ==8 then
            cur_binder.gamesTitle.text=i18NStr.LOG_VIEW_TAB_NAME_7.."・"..MatchTypeName[report_data.mostPlayType]
        elseif report_data.mostPlayType ==9 then
            cur_binder.gamesTitle.text=i18NStr.LOG_VIEW_TAB_NAME_7.."・"..MatchTypeName[report_data.mostPlayType]
        elseif report_data.mostPlayType ==10 then
            cur_binder.gamesTitle.text=i18NStr.LOG_VIEW_TAB_NAME_2
        elseif report_data.mostPlayType ==11 then
            cur_binder.gamesTitle.text=i18NStr.LOG_VIEW_TAB_NAME_6.."・"..MatchTypeName[report_data.mostPlayType]
        elseif report_data.mostPlayType ==12 then
            cur_binder.gamesTitle.text=i18NStr.LOG_VIEW_TAB_NAME_6.."・"..MatchTypeName[report_data.mostPlayType]
        else
            cur_binder.gamesTitle.text=string.format("没有实现玩法：%s",report_data.mostPlayType)
        end


        cur_binder.gamesDes.text=string.format(i18NStr.ANNUAL3_PLAY_2,report_data.mostPlayRatio)
    elseif idx == 4 then
        --最喜欢的玩法 - 段位战
        local isJump = self:RefershBestRankShow(cur_binder,report_data,is_forward)
        if isJump then
            return
        end
    elseif idx == 5 then
        --最喜欢的玩法 - 其他玩法
        local isJump = self:RefershBestOtherShow(cur_binder,report_data,is_forward)
        if isJump then
            return
        end
    elseif idx == 6 then
         --最高段位
        --任意玩法段位战次数>0
        local total_room_cnt = 0
        local player_count = idx_to_playercount[person_tab_comp:GetSelectIdx()]
        local playercount_to_info = {}
        if report_data ~= nil then
            local show_stage_info = report_data.stageInfoList[1]
            for k, v in ipairs(report_data.stageInfoList) do
                playercount_to_info[v.playerCount] = v
                ----先展示四麻
                if v.playerCount == 4 then
                    show_stage_info = v
                end
                total_room_cnt = total_room_cnt + v.roomCnt
            end
        end
        if total_room_cnt <= 0 then
            self:JumpShow(is_forward)
            return
        end
        --myReportBinder.commonPersonNode:SetActive(true)
        for i = 1, 3 do
            cur_binder["style" .. i]:SetActive(false)
        end
        local show_info, change_player_count = self:GetBiggestShowInfo(playercount_to_info, report_data.stageInfoList, player_count, "roomCnt")
        if change_player_count ~= nil then
            player_count = change_player_count
        end
        local has_data = show_info ~= nil and show_info.roomCnt > 0
        if has_data then
            local highestTime = show_info.highestTime
            local dataStartTime = self.annual_report_data.dataStartTime
            local dataEndTime = self.annual_report_data.dataEndTime
            local play_count = show_info.roomCnt

            --最高段位是本年度产生的
            --logError("highestTime:"..tostring(highestTime).."    dataStartTime:"..tostring(dataStartTime).."   dataEndTime:"..tostring(dataEndTime))
            if highestTime >= dataStartTime and highestTime <= dataEndTime then
                local date_t = os.date("*t", show_info.highestTime)
                local style_binder
                --小于初段
                if show_info.highestPhase <= 11 then
                    cur_binder.style2:SetActive(true)
                    style_binder = CommonHelper.GetUIElemBinder(cur_binder.style2)
                    local formte_str = string.format(i18NStr.ANNUAL_RANK_1, FormatUtil.FormatThreeNum(play_count), i18NStr["PLAY_NAME_" .. player_count])
                    style_binder.contentTxt.text = LuaUtil.StringFormat(formte_str, DateUtil.FormatServerTime(show_info.highestTime))
                else
                    cur_binder.style3:SetActive(true)
                    style_binder = CommonHelper.GetUIElemBinder(cur_binder.style3)
                    --段位大于天下一番时
                    if show_info.highestPhase >=21 then
                        style_binder.contentTxt.text = LuaUtil.StringFormat(i18NStr.ANNUAL2_RANK_3,i18NStr["PLAY_NAME_" .. player_count], DateUtil.FormatServerTime(show_info.highestTime))
                        style_binder.contentTxt2.text=""
                    else
                        local formte_str = string.format(i18NStr.ANNUAL_RANK_1, FormatUtil.FormatThreeNum(play_count), i18NStr["PLAY_NAME_" .. player_count])
                        style_binder.contentTxt.text = LuaUtil.StringFormat(formte_str, DateUtil.FormatServerTime(show_info.highestTime))
                        style_binder.contentTxt2.text = string.format(i18NStr.ANNUAL_RANK_2, i18NStr["STAGE_NAME_" .. show_info.fastFromPhase], i18NStr["STAGE_NAME_" .. show_info.fastToPhase], FormatUtil.FormatThreeNum(show_info.fastRoomCnt), show_info.fastRatio)
                    end
                end
                --style_binder.rankIcon.sprite = self.uiResLoaderCmptCache:LoadRankedIcon(show_info.highestPhase, player_count)
                UIHelper.LoadRankedIcon(style_binder.commRankIconStar,show_info.highestPhase, player_count,self.uiResLoaderCmptCache)

            else
                cur_binder.style2:SetActive(true)
                local style_binder = CommonHelper.GetUIElemBinder(cur_binder.style2)
                local date_t = os.date("*t", show_info.highestTime)
                if show_info.highestPhase < 14 then
                    style_binder.contentTxt.text = LuaUtil.StringFormat(i18NStr.ANNUAL2_RANK_5, i18NStr["PLAY_NAME_" .. player_count],i18NStr["STAGE_NAME_" .. show_info.highestPhase], DateUtil.FormatServerTime(show_info.highestTime))
                elseif show_info.highestPhase <= 20 then
                    style_binder.contentTxt.text = LuaUtil.StringFormat(i18NStr.ANNUAL2_RANK_4, i18NStr["PLAY_NAME_" .. player_count],i18NStr["STAGE_NAME_" .. show_info.highestPhase], DateUtil.FormatServerTime(show_info.highestTime))
                else
                    --style_binder.contentTxt.text = LuaUtil.StringFormat(i18NStr.ANNUAL2_RANK_3,i18NStr["PLAY_NAME_" .. player_count], date_t.year, date_t.month, date_t.day)
                    style_binder.contentTxt.text = LuaUtil.StringFormat(i18NStr.ANNUAL2_RANK_3,i18NStr["PLAY_NAME_" .. player_count], DateUtil.FormatServerTime(show_info.highestTime))
                end

                UIHelper.LoadRankedIcon(style_binder.commRankIconStar,show_info.highestPhase, player_count,self.uiResLoaderCmptCache)
                --style_binder.rankIcon.sprite = self.uiResLoaderCmptCache:LoadRankedIcon(show_info.highestPhase, player_count)
            end

        else
            cur_binder.style1:SetActive(true)
            local style1_binder = CommonHelper.GetUIElemBinder(cur_binder.style1)
            style1_binder.contentTxt.text = i18NStr.ANNUAL2_RANK_6
        end
    elseif idx == 7 then
        --段位战高光数据
        local isJump = self:RefershHighLightShow(cur_binder,report_data,is_forward)
        if isJump then
            return
        end
    elseif idx == 8 then
        local login_data = GameModules.ModelMgr:GetModel(EModelType.SDK):GetLoginData()
        --下克数据
        --下克数据， 没有不显示，直接跳过
        if login_data.user.registerAt > CurRegisterTime or report_data == nil or report_data.betterRoomCnt <= 0 or report_data.betterFirstTimes <= 0 then
            self:JumpShow(is_forward)
            return
        end
        if report_data.winBest then
            cur_binder.contentTxt3.text = i18NStr.ANNUAL_DEFEAT_3
        else
            cur_binder.contentTxt3.text = i18NStr.ANNUAL_DEFEAT_4
        end
        cur_binder.contentTxt1.text = string.format(i18NStr.ANNUAL_DEFEAT_1, FormatUtil.FormatThreeNum(report_data.betterRoomCnt))
        cur_binder.contentTxt2.text = string.format(i18NStr.ANNUAL_DEFEAT_2, report_data.betterFirstTimes)

        --判断段位是否大于天下一番 （21）
        if report_data.bestPhase <= 21 then
            cur_binder.contentTxt2_1.text = string.format(i18NStr.ANNUAL_DEFEAT_2_1, i18NStr["STAGE_NAME_" .. report_data.bestPhase])
            cur_binder.starLayout:SetActive(false)
        else
            cur_binder.contentTxt2_1.text = string.format(i18NStr.ANNUAL_DEFEAT_2_1, i18NStr["STAGE_NAME_21"])
            cur_binder.starLayout:SetActive(true)
            cur_binder.starNumText.text=tostring(report_data.bestPhase-21)
            csharp.Util.ForceRebuildLayoutImmediate(cur_binder.starLayout.transform.parent.transform:GetComponent("RectTransform"))
        end


--[[
    elseif idx == 6 then
        --大会战
        --大会战决赛桌数 少于0, 不显示
        if report_data == nil or report_data.officialFinalTimes <= 0 then
            self:JumpShow(is_forward)
            return
        end
        cur_binder.contentTxt1.text = string.format(i18NStr.ANNUAL_TOURNAMENT_1, FormatUtil.FormatThreeNum(report_data.officialTimes))
        cur_binder.contentTxt2.text = string.format(i18NStr.ANNUAL_TOURNAMENT_2, FormatUtil.FormatThreeNum(report_data.officialFinalTimes), FormatUtil.FormatThreeNum(report_data.officialTitleTimes))
]]
    elseif idx == 9 then
        --智雀学院
        local isJump = self:RefershMahjongStudyShow(cur_binder,report_data,is_forward)
        if isJump then
            return
        end
    elseif idx == 10 then
        --对局最多的一天
        --单日最多场数
        if report_data == nil or report_data.mostRoomCnt < 10 then
            self:JumpShow(is_forward)
            return
        end
        --local date_t = os.date("*t", os.time())
        local mostRoomCntDate = report_data.mostRoomCntDate
        --4/2/2
        local year = string.sub(mostRoomCntDate, 1, 4)
        local month = string.sub(mostRoomCntDate, 5, 6)
        local day = string.sub(mostRoomCntDate, 7, 8)
        cur_binder.contentTxt1.text = LuaUtil.StringFormat(i18NStr.ANNUAL_GAMENUM_1, year, month, day)
        cur_binder.contentTxt2.text = string.format(i18NStr.ANNUAL3_GAMENUM_2, FormatUtil.FormatThreeNum(report_data.mostRoomCnt))
    elseif idx == 11 then
        --最晚打牌时间
        if report_data == nil or report_data.nightRoomCnt <= 0 then
            self:JumpShow(is_forward)
            return
        end
        cur_binder.contentTxt1.text = string.format(i18NStr.ANNUAL_GAMETIME_1, FormatUtil.FormatThreeNum(report_data.nightDays))
        --local date_t = os.date("*t", report_data.latestPlayTime)
        --local formte_str = string.format(i18NStr.ANNUAL_GAMETIME_2, date_t.hour, string.format("%02d", date_t.min))
        --cur_binder.contentTxt2.text = LuaUtil.StringFormat(formte_str, date_t.year, date_t.month, date_t.day)
        cur_binder.contentTxt2.text =string.format(i18NStr.ANNUAL_GAMETIME_2,DateUtil.FormatServerTime(report_data.latestPlayTime))
        if report_data.nightRoomCnt >= 3 then
            cur_binder.contentTxt3.text = i18NStr.ANNUAL_GAMETIME_3
        else
            cur_binder.contentTxt3.text = i18NStr.ANNUAL_GAMETIME_6
        end

    elseif idx == 12 then
        --单局最大点数
        --全部玩法和牌次数>0
        local roomCnt = 0
        local player_count = idx_to_playercount[person_tab_comp:GetSelectIdx()]
        local playercount_to_info = {}
        if report_data ~= nil then
            local gameBiggestHuInfoList = report_data.gameBiggestHuInfoList
            for k, v in ipairs(gameBiggestHuInfoList) do
                if #v.cardList > 0 then
                    roomCnt = roomCnt + v.roomCnt
                end
                playercount_to_info[v.playerCount] = v
            end
        end
        if roomCnt <= 0 then
            self:JumpShow(is_forward)
            return
        end
        --myReportBinder.commonPersonNode:SetActive(true)
        for i = 1, 2 do
            cur_binder["style" .. i]:SetActive(false)
        end
        local show_info, change_player_count = self:GetBiggestShowInfo(playercount_to_info, report_data.gameBiggestHuInfoList, player_count)
        if change_player_count ~= nil then
            player_count = change_player_count
        end
        local is_hu = show_info ~= nil and show_info.points > 0
        if is_hu then
            cur_binder.style2:SetActive(true)
            local date_t = os.date("*t", show_info.statsTime)
            local style2_binder = CommonHelper.GetUIElemBinder(cur_binder.style2)
            --style2_binder.contentTxt1.text = LuaUtil.StringFormat(i18NStr.ANNUAL_HUPOINTS_2, date_t.year, date_t.month, date_t.day)
            style2_binder.contentTxt1.text =DateUtil.FormatServerTime(show_info.statsTime)
            local gameType = show_info.gamePlay
            local round = show_info.round
            local stage_type = show_info.stageType
            local match_type = show_info.matchType
            local max_points = show_info.points
            local maxHuCard = show_info.card
            local maxHuFuLouList = {}
            if show_info.fuLouList ~= "" then
                maxHuFuLouList = Json.decode(show_info.fuLouList)
            end
            local maxHuHandCards = show_info.cardList

            style2_binder.contentTxt2.text =self:GetMyReportGameModeName(player_count,gameType,match_type,round,stage_type)
            style2_binder.contentTxt3.text = string.format(i18NStr.ANNUAL_HUPOINTS_5, i18NStr["PLAY_NAME_" .. player_count])
            style2_binder.contentTxt4.text = string.format(i18NStr.ANNUAL_HUPOINTS_6, FormatUtil.FormatThreeNum(max_points))
            style2_binder.contentTxt5.text = i18NStr.ANNUAL_HUPOINTS_7
            self:ShowHuCards(style2_binder.handsRoot, style2_binder.cardBg, style2_binder.cardSpace, maxHuCard, maxHuHandCards, maxHuFuLouList)
            --记录牌谱id
            self.paipu_id = show_info.paiPuId
        else
            cur_binder.style1:SetActive(true)
            local style1_binder = CommonHelper.GetUIElemBinder(cur_binder.style1)
            if show_info~=nil and  show_info.roomCnt > 0 then
                style1_binder.contentTxt.text = i18NStr.ANNUAL_GAMEPOINTS_6
            else
                style1_binder.contentTxt.text = i18NStr.ANNUAL_HUPOINTS_1
            end
        end
    elseif idx == 13 then
        --单局最大铳
        --任意玩法对战次数>0
        local roomCnt = 0
        local player_count = idx_to_playercount[person_tab_comp:GetSelectIdx()]
        local playercount_to_info = {}
        if report_data ~= nil then
            for k, v in ipairs(report_data.gameBiggestChongInfoList) do
                playercount_to_info[v.playerCount] = v
                roomCnt = roomCnt + v.roomCnt
            end
        end
        if roomCnt <= 0 then
            self:JumpShow(is_forward)
            return
        end
        local show_info, change_player_count = self:GetBiggestShowInfo(playercount_to_info, report_data.gameBiggestChongInfoList, player_count)
        if change_player_count ~= nil then
            player_count = change_player_count
        end
        --myReportBinder.commonPersonNode:SetActive(true)
        local player_count = idx_to_playercount[person_tab_comp:GetSelectIdx()]
        for i = 1, 3 do
            cur_binder["style" .. i]:SetActive(false)
        end
        local play_count = 0
        if show_info ~= nil then
            play_count = show_info.roomCnt
        end
        local is_chong = show_info ~= nil and show_info.points ~= 0
        if play_count <= 0 then
            cur_binder.style1:SetActive(true)
            local style1_binder = CommonHelper.GetUIElemBinder(cur_binder.style1)
            style1_binder.contentTxt.text = i18NStr.ANNUAL_RANK_3
        else
            if is_chong then
                local gameType = show_info.gamePlay
                local round = show_info.round
                local stage_type = show_info.stageType
                local match_type = show_info.matchType
                local max_points = math.abs(show_info.points)
                --local date_t = os.date("*t", show_info.statsTime)
                local card = show_info.card
                cur_binder.style2:SetActive(true)
                local style2_binder = CommonHelper.GetUIElemBinder(cur_binder.style2)
                --style2_binder.contentTxt1.text = LuaUtil.StringFormat(i18NStr.ANNUAL_CHONG_4, date_t.year, date_t.month, date_t.day)
                style2_binder.contentTxt1.text=string.format(i18NStr.ANNUAL_CHONG_4,DateUtil.FormatServerTime(show_info.statsTime))
                local gameModeStr=self:GetMyReportGameModeName(player_count,gameType,match_type,round,stage_type)
                if LocalizationUtil.GetLanguage() == LanguageType.Korean  then
                    style2_binder.contentTxt2.text ="<size=28>"..gameModeStr.."</size>"
                else
                    style2_binder.contentTxt2.text =gameModeStr
                end
                style2_binder.contentTxt3.text = string.format(i18NStr.ANNUAL_CHONG_7, i18NStr["CARD_NAME_" .. card], i18NStr["PLAY_NAME_" .. player_count])
                style2_binder.contentTxt4.text = string.format(i18NStr.ANNUAL_CHONG_8, FormatUtil.FormatThreeNum(max_points))
                style2_binder.contentTxt5.text = i18NStr.ANNUAL3_CHONG_9
                UIHelper.ShowCardFlag(style2_binder.cardBg, card, self.uiResLoaderCmptCache)
            else
                cur_binder.style3:SetActive(true)
                local style3_binder = CommonHelper.GetUIElemBinder(cur_binder.style3)
                style3_binder.contentTxt1.text = i18NStr.ANNUAL_CHONG_1
                style3_binder.contentTxt2.text = string.format(i18NStr.ANNUAL_CHONG_2, i18NStr["PLAY_NAME_" .. player_count])
                style3_binder.contentTxt3.text = i18NStr.ANNUAL_CHONG_3
            end
        end
    elseif idx == 14 then
        --单场最高点数
        --任意玩法对战次数>0，且起码有1场对战终局得分为正。
        local max_points = -1
        local playercount_to_info = {}
        local player_count = idx_to_playercount[person_tab_comp:GetSelectIdx()]
        if report_data ~= nil then
            for k, v in ipairs(report_data.roomBiggestInfoList) do
                if v.points > max_points then
                    max_points = v.points
                end
                playercount_to_info[v.playerCount] = v
            end
        end
        if max_points <= 0 then
            self:JumpShow(is_forward)
            return
        end
        local show_info, change_player_count = self:GetBiggestShowInfo(playercount_to_info, report_data.roomBiggestInfoList, player_count)
        if change_player_count ~= nil then
            player_count = change_player_count
        end

        --myReportBinder.commonPersonNode:SetActive(true)
        for i = 1, 3 do
            cur_binder["style" .. i]:SetActive(false)
        end
        local play_count = 0
        if show_info ~= nil then
            play_count = show_info.roomCnt
        end
        local is_win = show_info ~= nil and show_info.points > 0
        if play_count <= 0 then
            cur_binder.style1:SetActive(true)
            local style1_binder = CommonHelper.GetUIElemBinder(cur_binder.style1)
            style1_binder.contentTxt.text = i18NStr.ANNUAL_RANK_3
        else
            if is_win then
                local gameType = show_info.gamePlay
                local round = show_info.round
                local stage_type = show_info.stageType
                local match_type = show_info.matchType
                local max_points = show_info.points
                --local date_t = os.date("*t", show_info.statsTime)
                cur_binder.style3:SetActive(true)
                local style3_binder = CommonHelper.GetUIElemBinder(cur_binder.style3)
                --style3_binder.contentTxt1.text = LuaUtil.StringFormat(i18NStr.ANNUAL_GAMEPOINTS_1, date_t.year, date_t.month, date_t.day)
                style3_binder.contentTxt1.text = DateUtil.FormatServerTime(show_info.statsTime)
                style3_binder.contentTxt2.text =self:GetMyReportGameModeName(player_count,gameType,match_type,round,stage_type)
                style3_binder.contentTxt3.text = i18NStr.ANNUAL_GAMEPOINTS_4
                style3_binder.contentTxt4.text = string.format(i18NStr.ANNUAL_CHONG_8, FormatUtil.FormatThreeNum(max_points))
                style3_binder.contentTxt5.text = string.format(i18NStr.ANNUAL_GAMEPOINTS_5, show_info.beyondRatio)
            else
                cur_binder.style2:SetActive(true)
                local style2_binder = CommonHelper.GetUIElemBinder(cur_binder.style2)
                style2_binder.contentTxt.text = i18NStr.ANNUAL_GAMEPOINTS_6
            end
        end
    elseif idx == 15 then
        --稀有役
        --有和出稀有役种的记录则展示
        if report_data == nil or report_data.rareYi == 0 then
            self:JumpShow(is_forward)
            return
        end
        local date_t = os.date("*t", report_data.rareYiTime)
        local maxHuCard = report_data.rareYiCard
        local maxHuFuLouList = {}
        if report_data.rareYiFuLouList ~= "" then
            maxHuFuLouList = Json.decode(report_data.rareYiFuLouList)
        end
        local maxHuHandCards = report_data.rareYiCardList
        local yi_type = report_data.rareYi
        local style2_binder = CommonHelper.GetUIElemBinder(cur_binder.style2)
        --style2_binder.contentTxt1.text = LuaUtil.StringFormat(i18NStr.ANNUAL_YI_1, date_t.year, date_t.month, date_t.day)
        style2_binder.contentTxt1.text =string.format(i18NStr.ANNUAL_YI_1,DateUtil.FormatServerTime(report_data.rareYiTime))
        style2_binder.contentTxt2.text = string.format(i18NStr.ANNUAL_YI_2, report_data.rareYiRatio)
        style2_binder.contentTxt3.text = i18NStr["GAME_FANG_NAME_"..yi_type]
        style2_binder.contentTxt4.text = i18NStr.ANNUAL_HUPOINTS_7
        self:ShowHuCards(style2_binder.handsRoot, style2_binder.cardBg, style2_binder.cardSpace, maxHuCard, maxHuHandCards, maxHuFuLouList)
        --记录牌谱id
        self.paipu_id = report_data.rareYiPaiPuId
    elseif idx == 16 then
        --常和役种
        --和牌役种中，存在单个役种和出次数≥3则展示
        --2026年1月19日 00:00前日区时间注册 展示
        local minTimes = 0
        if report_data then
            for i,v in pairs(report_data.oftenYiList) do
                if v.times > minTimes then
                    minTimes = v.times
                end
            end
        end
        local login_data = GameModules.ModelMgr:GetModel(EModelType.SDK):GetLoginData()
        if login_data.user.registerAt > CurRegisterTime or report_data == nil or minTimes < 3 then
            self:JumpShow(is_forward)
            return
        end
        cur_binder.contentTxt1.text = i18NStr.ANNUAL4_21_TEXT1
        for i,v in pairs(cur_binder.itemLayout) do
            local binder = CommonHelper.GetUIElemBinder(v)
            local data = report_data.oftenYiList[i]
            if data then
                binder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AnnualReport", "4thanniv_frame_yi_01")
                local imgStr
                if i >= 10 then
                    imgStr = "4thanniv_bluetext_top"
                else
                    imgStr = "4thanniv_bluetext_top0"
                end
                binder.topImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AnnualReport", imgStr..i)
                local yiName = ""
                if data.fangType == 9 then
                    yiName = i18NStr.ai_study_mahjong_learning_mahjong_dragon
                else
                    yiName = i18NStr["GAME_FANG_NAME_"..data.fangType]
                end
                binder.itemText.text = string.format("<color=#FFFFFF>%s</color>",yiName)
                binder.timesText.text = string.format(i18NStr.ANNUAL4_21_TEXT3, data.times)
            else
                local imgStr
                if i >= 10 then
                    imgStr = "4thanniv_graytext_top"
                else
                    imgStr = "4thanniv_graytext_top0"
                end
                binder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AnnualReport", "4thanniv_frame_yi_02")
                binder.topImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AnnualReport", imgStr..i)
                binder.itemText.text = string.format("<color=#8FA6B4>%s</color>",i18NStr.ANNUAL4_21_TEXT2)
                binder.timesText.text = "? ?"
            end
        end
    elseif idx == 17 then
        --幸运牌
        --和牌中，存在单张牌和出次数≥3则展示
        if report_data == nil or report_data.luckyCardTimes < 3 then
            self:JumpShow(is_forward)
            return
        end
        local luck_card = report_data.luckyCard
        local style2_binder = CommonHelper.GetUIElemBinder(cur_binder.style2)
        style2_binder.contentTxt1.text = i18NStr.ANNUAL_LUCKCARD_3
        style2_binder.contentTxt2.text = string.format(i18NStr.ANNUAL_LUCKCARD_1, FormatUtil.FormatThreeNum(report_data.luckyCardTimes), report_data.luckyCardRatio, FormatUtil.FormatThreeNum(report_data.luckyCardTotalPoints))
        style2_binder.contentTxt3.text = i18NStr.ANNUAL_LUCKCARD_2
        UIHelper.ShowCardFlag(style2_binder.cardBg, luck_card, self.uiResLoaderCmptCache)
    elseif idx == 18 then
        --招募情况
        --1月15日 00:00前 日区时间注册用户展示
        if report_data == nil then
            self:JumpShow(is_forward)
            return
        end
        local isAllNormal
        --10024	钰烛   2
        --10029	风间雫  1
        --10030	萌木原葵 5
        --10034	艾尔茜   4
        --10035	如月璃纱 3
        --10036	冷泉绘芽子 6
        --10040	森流歌  7
        local all_role_list = {10041, 10043, 10042, 10044, 10048, 10049, 10050, 10051}--, 10051}
        local drawRoleIdList = report_data.drawRoleIdListThis or {}
        local drawRoleIdMap = {}
        for i,roleId in pairs(drawRoleIdList) do
            drawRoleIdMap[roleId] = true
        end
        local normalNum = 0
        for i,roleId in pairs(all_role_list) do
            if drawRoleIdMap[roleId] then
                normalNum = normalNum + 1
            end
        end
        cur_binder.contentTxt1.text = i18NStr.ANNUAL2_2023CHARACTER_1
        if normalNum > 0 then
            cur_binder.contentTxt2.text = string.format(i18NStr.ANNUAL2_2023CHARACTER_2, normalNum)
        else
            cur_binder.contentTxt2.text = i18NStr.ANNUAL2_2023CHARACTER_3
            isAllNormal = true
        end
        for index, role_id in ipairs(all_role_list) do
            local res_idx = index
            local idx_suffix = string.format("%02d", res_idx)
            local res_name = "4thanniv_role_" .. idx_suffix .. "_dark"
            if isAllNormal then
                res_name = "4thanniv_role_" .. idx_suffix .. "_nor"
            else
                if drawRoleIdMap[role_id] then
                    res_name = "4thanniv_role_" .. idx_suffix .. "_nor"
                    --提到最高层级
                    --cur_binder.roles[_].transform:SetAsLastSibling()
                end
            end
            cur_binder.roles[index].sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.AnnualReportRole, res_name)
            cur_binder.roles[index]:SetNativeSize()
        end
    elseif idx == 19 then
        if report_data == nil then
            self:JumpShow(is_forward)
            return
        end
        cur_binder.rolesList:SetActive(false)
        self.timerTable:Append(function()
            cur_binder.rolesList:SetActive(true)

        end,1.7,1)
        local all_role_list = { 10001,10002,10003,10004,10005,20001,20002,10006,10007,20003,10008,10009,10010,10011,10012,
                                10013,20004,10014,10015,10016,10021,10022,10023,20005,10024,10030,10029,10034,10035,10036,10040,10041,
                                10042,10043,10044,10048,10049,10050,10051}
        local drawRoleIdList = report_data.drawRoleIdList
        local drawRoleIdListThis = report_data.drawRoleIdListThis or {}
        cur_binder.contentTxt1.text = string.format(i18NStr.ANNUAL_DRAW_1, #drawRoleIdListThis)
        cur_binder.contentTxt2.text = string.format(i18NStr.ANNUAL3_DRAW_3, #drawRoleIdList)
        local isHaveRoleMap = {}
        for i,roleId in pairs(drawRoleIdList) do
            isHaveRoleMap[roleId] = true
        end
        for index, roleId in ipairs(all_role_list) do
            local roleBinder = CommonHelper.GetUIElemBinder(cur_binder.roles[index])
            local isHaveRole = isHaveRoleMap[roleId]
            roleBinder.headImg.gameObject:SetActive(isHaveRole)
            roleBinder.grayHeadImg.gameObject:SetActive(not isHaveRole)
        end
    elseif idx == 20 then
        --常用队员
        --任意玩法对局>0
        if report_data == nil or report_data.favorRoleGameCnt <= 0 then
            self:JumpShow(is_forward)
            return
        end
        local favorRoleId = report_data.favorRoleId
        local favorRoleGameCnt = report_data.favorRoleGameCnt
        cur_binder.contentTxt1.text = i18NStr.ANNUAL_LIKEROLE_1
        cur_binder.contentTxt2.text = i18NStr["role_name_" .. favorRoleId]
        cur_binder.contentTxt3.text = string.format(i18NStr.ANNUAL_LIKEROLE_2, report_data.favorRoleUseRatio)
        local model = 0--self.playerModel:GetUseModel()
        UIHelper.LoadRoleImg(favorRoleId, 0, model, self.uiResLoaderCmptCache, cur_binder.roleImg, EnumDefine.ShowRolePanel.AnnualReportRole)
    elseif idx == 21 then
        --最佳队员
        --任意玩法对局>0
        if report_data == nil or report_data.bestRoleWinGameCnt <= 0 then
            self:JumpShow(is_forward)
            return
        end
        local bestRoleId = report_data.bestRoleId
        local bestRoleGameCnt = report_data.bestRoleGameCnt
        local bestRoleWinGameCnt = report_data.bestRoleWinGameCnt
        cur_binder.contentTxt1.text = i18NStr.ANNUAL_BESTROLE_1
        cur_binder.contentTxt2.text =  i18NStr["role_name_" .. bestRoleId]
        cur_binder.contentTxt3.text = string.format(i18NStr.ANNUAL_BESTROLE_2, FormatUtil.FormatThreeNum(bestRoleWinGameCnt), report_data.bestRoleWinRatio)
        local model = 0--self.playerModel:GetUseModel()
        UIHelper.LoadRoleImg(bestRoleId, 0, model, self.uiResLoaderCmptCache, cur_binder.roleImg, EnumDefine.ShowRolePanel.AnnualReportRole)
    end

    cur_binder.titleName.text = i18NStr.ANNUAL_COMMON_7

    --滑动效果
    if is_forward ~= nil then
        local to_out_go
        local to_in_go
        local to_out_binder
        local to_in_binder
        local pre_idx = self.my_report_pre_idx
        if is_forward then
            if pre_idx == nil then
                pre_idx = idx - 1
            end
            to_out_go = myReportBinder.nodes[pre_idx]
            to_out_binder = self.my_report_node_binders[pre_idx]
            to_in_go = myReportBinder.nodes[idx]
            to_in_binder = self.my_report_node_binders[idx]
        else
            if pre_idx == nil then
                pre_idx = idx + 1
            end
            to_out_go = myReportBinder.nodes[pre_idx]
            to_out_binder = self.my_report_node_binders[pre_idx]
            to_in_go = myReportBinder.nodes[idx]
            to_in_binder = self.my_report_node_binders[idx]
        end
        self:ShowTurnPageEff(is_forward, to_out_go, to_in_go, to_out_binder, to_in_binder)
        self.my_report_pre_idx = idx
    else
        if cur_binder.animator ~= nil then
            cur_binder.animator.enabled = true
        end
    end
end

function M:JumpShow(is_forward)
    if is_forward == false then
        self:OnClickLeft()
    else
        self:OnClickRight()
    end
end

function M:RefershBestRankShow(cur_binder,report_data,is_forward)
    if report_data == nil then
        self:JumpShow(is_forward)
        return true
    end
    local isJump
    local allRoomCnt = 0
    for i,v in pairs(report_data.stageInfoList) do
        allRoomCnt = allRoomCnt + v.roomCnt
    end
    if allRoomCnt <= 10 then
        isJump = true
    end
    local login_data = GameModules.ModelMgr:GetModel(EModelType.SDK):GetLoginData()
    if login_data.user.registerAt > CurRegisterTime or isJump then
        self:JumpShow(is_forward)
        return true
    end

    local favorStageType = report_data.favorStageType
    local rankPlayCountMap = {}
    for i,v in pairs(report_data.stageInfoList) do
        rankPlayCountMap[v.playerCount] = v
    end
    local playCount = 3
    local stage = 1
    if favorStageType == 0 then
        local maxRoomCnt = 0
        for i,v in pairs(report_data.stageInfoList) do
            if v.dongFengCnt > maxRoomCnt then
                playCount = v.playerCount
                stage = 1
                maxRoomCnt = v.dongFengCnt
            end
            if v.dongNanCnt > maxRoomCnt then
                playCount = v.playerCount
                stage = 2
                maxRoomCnt = v.dongNanCnt
            end
        end
    elseif favorStageType == 1 then
        playCount = 4
        stage = 1
    elseif favorStageType == 3 then
        playCount = 4
        stage = 2
    elseif favorStageType == 2 then
        playCount = 3
        stage = 1
    elseif favorStageType == 4 then
        playCount = 3
        stage = 2
    end
    local rankNameI18Map = {
        [3] = {
            [1] = i18NStr.ANNUAL4_3p_east,
            [2] = i18NStr.ANNUAL4_3p_south
        },
        [4] = {
            [1] = i18NStr.ANNUAL4_4p_east,
            [2] = i18NStr.ANNUAL4_4p_south
        }
    }

    local rankName = rankNameI18Map[playCount][stage]
    cur_binder.conentText1.text=i18NStr.ANNUAL4_9_TEXT_1
    if favorStageType == 0 then
        cur_binder.gamesTitle.text=i18NStr.ANNUAL4_9_TEXT_2_2
    else
        cur_binder.gamesTitle.text=string.format(i18NStr.ANNUAL4_9_TEXT_2_1,rankName)
    end

    local aimCount = 0
    local rate = 0
    local rankData = rankPlayCountMap[playCount]
    if stage == 1 then
        aimCount = rankData.dongFengCnt
        rate = rankData.dongFengRatio
    elseif stage == 2 then
        aimCount = rankData.dongNanCnt
        rate = rankData.dongNanRatio
    end
    cur_binder.conentText2.text = string.format(i18NStr.ANNUAL4_9_TEXT_3,report_data.loginDays,aimCount,rankName)
    cur_binder.conentText3.text = string.format(i18NStr.ANNUAL4_9_TEXT_4,rate)
    local itemDataMap = {}
    for i,v in pairs(rankPlayCountMap) do
        if itemDataMap[v.playerCount] == nil then
            itemDataMap[v.playerCount] = {}
        end
        itemDataMap[v.playerCount][1] = v.dongFengCnt
        itemDataMap[v.playerCount][2] = v.dongNanCnt
    end

    for i,go in pairs(cur_binder.dataItemList) do
        local binder = CommonHelper.GetUIElemBinder(go)
        local itemPlayerCount,itemStage
        if i == 1 then
            itemPlayerCount = 4
            itemStage = 1
        elseif i == 2 then
            itemPlayerCount = 4
            itemStage = 2
        elseif i == 3 then
            itemPlayerCount = 3
            itemStage = 1
        elseif i == 4 then
            itemPlayerCount = 3
            itemStage = 2
        end
        local itemNum = itemDataMap[itemPlayerCount][itemStage]
        local isLight = itemNum == aimCount
        binder.titleImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AnnualReport", isLight and "4thanniv_frame_wanfa_02" or  "4thanniv_frame_wanfa_01")
        binder.titleText.text = rankNameI18Map[itemPlayerCount][itemStage]
        binder.dataText.text = string.format(isLight and "<color=#48A9FF>%s</color>" or "<color=#2E3B56>%s</color>",itemDataMap[itemPlayerCount][itemStage])
    end
end

function M:RefershBestOtherShow(cur_binder,report_data,is_forward)
    if report_data == nil then
        self:JumpShow(is_forward)
        return true
    end
    local allRoomCnt = 0
    local isJump
    for i,v in pairs(report_data.casualGameList) do
        allRoomCnt = allRoomCnt + v.roomCnt
    end
    if allRoomCnt <= 10 then
        isJump = true
    end
    local login_data = GameModules.ModelMgr:GetModel(EModelType.SDK):GetLoginData()
    if login_data.user.registerAt > CurRegisterTime or isJump then
        self:JumpShow(is_forward)
        return true
    end
    local minData
    local maxData
    local rateTypeMap = {}
    for i,v in pairs(report_data.casualGameList) do
        allRoomCnt = allRoomCnt + v.roomCnt
        rateTypeMap[v.playType] = v.roomCnt
        if minData == nil then
            minData = {}
            minData.playType = v.playType
            minData.roomCnt = 0
        end
        if maxData == nil then
            maxData = {}
            maxData.playType = v.playType
            maxData.roomCnt = v.roomCnt
        end
        if v.roomCnt < minData.roomCnt then
            minData.playType = v.playType
            minData.roomCnt = v.roomCnt
        end
        if v.roomCnt > maxData.roomCnt then
            maxData.playType = v.playType
            maxData.roomCnt = v.roomCnt
        end
    end

    if report_data.favorCasualType == 0 then
        cur_binder.conentText1.text = i18NStr.ANNUAL4_10_TEXT_1_2
        cur_binder.gamesTitle.text = i18NStr.ANNUAL4_10_TEXT_1_3
    else
        cur_binder.gamesTitle.text = MatchTypeName[report_data.favorCasualType]
        cur_binder.conentText1.text = i18NStr.ANNUAL4_10_TEXT_1_1
    end

    for i,v in pairs(report_data.casualGameList) do
        local binder = CommonHelper.GetUIElemBinder(cur_binder.dataItemList[i])
        local isLight = v.roomCnt == maxData.roomCnt
        binder.titleImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AnnualReport", isLight and "4thanniv_frame_wanfa_02" or  "4thanniv_frame_wanfa_01")
        binder.titleText.text = MatchTypeName[v.playType]
        binder.dataText.text = string.format(isLight and "<color=#48A9FF>%s</color>" or "<color=#2E3B56>%s</color>",v.roomCnt)
    end
end

function M:RefershHighLightShow(cur_binder,report_data,is_forward)
    if report_data == nil then
        self:JumpShow(is_forward)
        return true
    end
    local isStageTopEnough = report_data.stageTopTimes >= 10
    local isStageHuEnough = report_data.stageHuTimes >= 10
    local isStageYiManEnough = report_data.stageYiManTimes >= 1
    local isStageReverseEnough = report_data.stageReverseTimes >= 1
    local isJump = isStageTopEnough == false and isStageHuEnough == false and isStageYiManEnough == false and isStageReverseEnough == false
    local login_data = GameModules.ModelMgr:GetModel(EModelType.SDK):GetLoginData()
    if login_data.user.registerAt > CurRegisterTime or isJump then
        self:JumpShow(is_forward)
        return true
    end

    local noneStr = "? ? ?"
    cur_binder.conentText.text = i18NStr.ANNUAL4_12_TEXT
    cur_binder.conentTextList[1].text = isStageTopEnough and string.format(i18NStr.ANNUAL4_12_TEXT1,report_data.stageTopTimes) or noneStr
    cur_binder.conentTextList[2].text = isStageHuEnough and string.format(i18NStr.ANNUAL4_12_TEXT2,report_data.stageHuTimes) or noneStr
    cur_binder.conentTextList[3].text = isStageYiManEnough and string.format(i18NStr.ANNUAL4_12_TEXT3,report_data.stageYiManTimes) or noneStr
    cur_binder.conentTextList[4].text = isStageReverseEnough and string.format(i18NStr.ANNUAL4_12_TEXT4,report_data.stageReverseTimes) or noneStr
end

function M:RefershMahjongStudyShow(cur_binder,report_data,is_forward)
    local login_data = GameModules.ModelMgr:GetModel(EModelType.SDK):GetLoginData()
    if report_data == nil or login_data.user.registerAt > CurRegisterTime or report_data.mjPracticeTotalSign < 10 then
        self:JumpShow(is_forward)
        return true
    end

    cur_binder.desc.text = i18NStr.ANNUAL4_14_TEXT5
    local isSimple = report_data.mjBattleTimes < 10
    cur_binder.stateLayout1:SetActive(isSimple)
    cur_binder.stateLayout2:SetActive(not isSimple)
    if isSimple then
        cur_binder.state1Conent1.text = string.format(i18NStr.ANNUAL4_14_TEXT1,report_data.mjPracticeTotalSign)
        cur_binder.state1Conent2.text = string.format(i18NStr.ANNUAL4_14_TEXT2,report_data.mjPracticeTimes)
    else
        cur_binder.state2Conent1.text = string.format(i18NStr.ANNUAL4_14_TEXT1,report_data.mjPracticeTotalSign)
        cur_binder.state2Conent2.text = string.format(i18NStr.ANNUAL4_14_TEXT2,report_data.mjPracticeTimes)
        cur_binder.state2Conent3.text = string.format(i18NStr.ANNUAL4_14_TEXT3,report_data.mjBattleTimes)
        cur_binder.state2Conent4.text = string.format(i18NStr.ANNUAL4_14_TEXT4,report_data.mjBattleWinTimes)
    end
end

function M:GetMyReportGameModeName(player_count,gameType,match_type,round,stage_type)

    local gamesModeName=""
    if player_count==4 or  player_count==3  then
        --四麻格式
        --① 段位战  - 霞月- 半庄 对战中；
        --② 休闲场 - 大会战 - 大奖赛/每日赛对战中；
        --③ 自建场 - 友人战对战中  --- 只取普通模式4麻
        --④ 自建场 - 自设赛对战中

        --三麻格式
        --① 段位战 - 半庄 - 下月对战中；
        --② 休闲场 - 大会战 - 大奖赛/每日赛对战中；
        --③ 休闲场 - 一局战对战中
        --④ 自建场 - 友人战对战中  --- 只取普通模式3麻
        --⑤ 自建场 - 自设赛对战中
        if gameType == EnumDefine.GamePlayType.Rank then
            --段位赛
            local roundName = FormatUtil.Trim(i18NStr["MATCHING_VIEW_ROUND_" .. round])
            gamesModeName= string.format(i18NStr.ANNUAL_HUPOINTS_3,  i18NStr.WATCH_VIEW_GAME_TYPE_NAME_1, i18NStr["RULE_STATE_TYPE_" .. stage_type],roundName)
        elseif gameType ==EnumDefine.GamePlayType.Match then
            if match_type ==1 then
                --自建场  自设赛
                gamesModeName = string.format(i18NStr.ANNUAL_HUPOINTS_4, i18NStr.LOG_VIEW_TAB_NAME_7, i18NStr.TOURNAMENT_NAME_1)
            elseif match_type ==4 then
                --自建场 风林山火
                gamesModeName=string.format(i18NStr.ANNUAL_HUPOINTS_4,i18NStr.TOURNAMENT_NAME_5,i18NStr["TOURNAMENT_NAME_" .. match_type])
            else
                --休闲场 大会战
                gamesModeName= string.format(i18NStr.ANNUAL_HUPOINTS_3,i18NStr.TOURNAMENT_NAME_5, i18NStr.PERSONAL_TAB_MATCH, i18NStr["TOURNAMENT_NAME_" .. match_type])
            end
        elseif gameType == EnumDefine.GamePlayType.Friend then
            --自建场 友人战
            gamesModeName= string.format(i18NStr.ANNUAL_HUPOINTS_4, i18NStr.LOG_VIEW_TAB_NAME_7,i18NStr.GAME_TYPE_FRIEND)
        elseif gameType == EnumDefine.GamePlayType.OneRoundFight or gameType == EnumDefine.GamePlayType.OneRoundFightLobby then
            gamesModeName =string.format(i18NStr.ANNUAL_HUPOINTS_4,i18NStr.TOURNAMENT_NAME_5,i18NStr.ANNUAL2_1ROUND)
        else
            logError(string.format("没有适配对应的玩法类型   player_count：%s  gamePlay:%s  matchType:%s  stageType:%s   round:%s",player_count,gameType,match_type,stage_type,round))
        end
    elseif player_count==2 then
        --（3）二麻：
        --① 休闲场 - 清一色试炼对战中
        --② 自建场 - 友人房 - 清一色试炼对战中
        --③ 自建场 - 自设赛 - 清一色试炼对战中
        if gameType == EnumDefine.GamePlayType.LeisureQingYiSeTrial then
            --休闲场 - 清一色试炼
            gamesModeName =string.format(i18NStr.ANNUAL_HUPOINTS_4,i18NStr.TOURNAMENT_NAME_5,i18NStr.PLAY_NAME_5)
        elseif gameType == EnumDefine.GamePlayType.Match then
            --自建场 - 自设赛
            gamesModeName =string.format(i18NStr.ANNUAL_HUPOINTS_3,i18NStr.LOG_VIEW_TAB_NAME_7,i18NStr.TOURNAMENT_NAME_1,i18NStr.PLAY_NAME_5)
        elseif gameType == EnumDefine.GamePlayType.Friend then
            --自建场 -友人房
            gamesModeName =string.format(i18NStr.ANNUAL_HUPOINTS_3,i18NStr.LOG_VIEW_TAB_NAME_7,i18NStr.GAME_TYPE_FRIEND,i18NStr.PLAY_NAME_5)
        elseif gameType == EnumDefine.GamePlayType.Seventeen then
            gamesModeName =string.format(i18NStr.ANNUAL_HUPOINTS_4,i18NStr.LOG_VIEW_TAB_NAME_6,i18NStr.ANNUAL4_SYSTEM_NAME6)
        end
    end
    return gamesModeName
end

function M:RefreshKeyWord()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.leftBtn.gameObject:SetActive(false)
    uiElemsBinder.leftArrow:SetActive(false)
    uiElemsBinder.rightBtn.gameObject:SetActive(false)
    uiElemsBinder.rightArrow:SetActive(false)
    local annual_report_data = self.annual_report_data
    local report_data = annual_report_data.data[1]

    local keyWordBinder = self.keyWordBinder
    local all_key_word_ids = {}
    for i = 1, 38 do
        if i ~= 8 then
            table.insert(all_key_word_ids, i)
        end
    end
    local roleInfoBinder = self.roleInfoBinder
    local skin_id = self.playerModel:GetUseSkinID()
    local role_id = self.playerModel:GetCurRoleID()
    local model = 0--self.playerModel:GetUseModel()
    UIHelper.LoadRoleImg(role_id, skin_id, model, self.uiResLoaderCmptCache, roleInfoBinder.roleImg, EnumDefine.ShowRolePanel.AnnualReportHead)
    roleInfoBinder.tagName.text = i18NStr.ANNUAL_REGIST_NAME
    roleInfoBinder.tagUID.text = i18NStr.ANNUAL_REGIST_UID
    roleInfoBinder.tagDay.text = i18NStr.ANNUAL_REGIST_DATE
    roleInfoBinder.nameTxt.text = self.playerModel:GetNickName()
    if self.hide_uid_toggle2:IsSelect() then
        roleInfoBinder.uIDTxt.text = hide_uid_str
    else
        roleInfoBinder.uIDTxt.text = self.playerModel:GetUserID()
    end
    local login_data = GameModules.ModelMgr:GetModel(EModelType.SDK):GetLoginData()
    --local date_t = os.date("*t", login_data.user.registerAt)
    --local regist_day_str = LuaUtil.StringFormat(i18NStr.ANNUA_COMMON_DAY, date_t.year, date_t.month, date_t.day)
    roleInfoBinder.registDay2.text =string.format(i18NStr.ANNUA_COMMON_DAY,DateUtil.FormatServerTime(login_data.user.registerAt))
    keyWordBinder.titleName.text = i18NStr.ANNUAL_COMMON_8
    keyWordBinder.contentTxt1.text = i18NStr.ANNUAL_KEYWORDS_1
    local keywordList = self.annual_report_data.keywordList
    local mainKeyword = self.annual_report_data.mainKeyword
    local secondKeywordList = {}
    for i = 1, #keywordList do
        if mainKeyword ~= keywordList[i] then
            table.insert(secondKeywordList, keywordList[i])
        end
    end
    self.secondKeywordList = secondKeywordList
    if self.selectKeywordList ~= nil then
        secondKeywordList = self.selectKeywordList
    end

    keyWordBinder.contentTxt2.text = get_keyword_name(mainKeyword, report_data) --i18NStr["ANNUAL_KEYWORDS_NAME_" .. keywordList[1]]
    --有些词条是修改的  先获取有没有修改的词条  没有则获取默认词条
    local desStr=i18NStr["ANNUAL_KEYWORDS_DES_" .. mainKeyword.."_1"]
    if desStr == nil then
        desStr=i18NStr["ANNUAL_KEYWORDS_DES_" .. mainKeyword]
    end
    keyWordBinder.contentTxt3.text = desStr
    keyWordBinder.contentTxt4.text = i18NStr.ANNUAL_KEYWORDS_2
    --最多是能显示8个
    local key_len = #secondKeywordList
    -- if key_len > 1 then
    --     table.sort(secondKeywordList, keyword_sort_fun)
    -- end
    if key_len > 8 then
        key_len = 8
    end
    for i = 1, key_len do
        local go = keyWordBinder.word_list[i]
        go:SetActive(true)
        local binder = CommonHelper.GetUIElemBinder(go)
        binder.nameTxt.text = get_keyword_name(secondKeywordList[i], report_data)--i18NStr["ANNUAL_KEYWORDS_NAME_" .. secondKeywordList[i]]
        local res_idx = annual_keyid_to_bgidx[secondKeywordList[i]]
        binder.word.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr("AnnualReportKeyWord", string.format("activity_1stanniv_frame_keywords_medium_0%sn5", res_idx))
    end
    for i = key_len + 1, 8 do
        local go = keyWordBinder.word_list[i]
        go:SetActive(false)
    end
    keyWordBinder.changeWordBtn.gameObject:SetActive(#keywordList > 9)
end

function M:RefreshShareAward()
    local shareBinder = self.shareBinder
    local annual_report_data = self.annual_report_data
    if annual_report_data == nil then
        return
    end
    local award = annual_report_data.awardList[1]
    if award ~= nil then
        shareBinder.tipsTxt.text = string.format(i18NStr.ANNUAL_SHARE_AWARD, i18NStr["item_name_" .. award.itemId], award.count)
    end
end

function M:OnGetRoomData(data, req_data)
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    if not req_data.isObserve then
        --牌谱
        replayModel:SetIsWatching(false)
        local cur_room_data = replayModel:GetCurRoomData()
        cur_room_data.options.viewDef = UIViewDef.AnnualReport
        cur_room_data.options.viewParams = {menu_idx = self.menu_idx, person_idx = self.person_idx, my_report_idx = self.my_report_idx}
        GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom, false, cur_room_data.options)
    end
end

function M:OnAnnualReport(data, req_data)
    local annual_report_data = self.activityModel:GetAnnualReportData()
    self.annual_report_data = annual_report_data
    self:RefreshMenuIdx()
    if self.my_report_idx ~= 1 then
        self:RefreshMyReport()
    --else
        --self:RefreshTransition()
    end
    UIHelper.HideView(UIViewDef.Waiting)
    self:RefreshShareAward()
end

function M:OnAnnualReportReceiveAward(data, req_data)
    if self.annual_report_data ~= nil then
        CommonHelper.ShowReward(self.annual_report_data.awardList)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.lookTxt.text = i18NStr.ANNUAL_COMMON_10
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder, self.uiResLoaderCmptCache)
    LocalizationUtil.UpdateUILanguage(self.homeBinder, self.uiResLoaderCmptCache)
    LocalizationUtil.UpdateUILanguage(self.keyWordBinder, self.uiResLoaderCmptCache)

    local menuBinder = self.menuBinder
    menuBinder.closeTxt.text = i18NStr.ANNUAL_COMMON_9

    local bigEventBinder = self.bigEventBinder
    LocalizationUtil.UpdateUILanguage(bigEventBinder, self.uiResLoaderCmptCache)
    bigEventBinder.titleName.text = i18NStr.ANNUAL_COMMON_6
    bigEventBinder.titleName2.text = i18NStr.ANNUAL_NEWS_TITLE3
    for i = 1, 3 do
        local binder = self.event_list_binder[i]
        local lan_idx  = i
        binder.dayTxt.text = i18NStr["ANNUAL4_NEWS_DAY" .. lan_idx]
        binder.eventName.text = i18NStr["ANNUAL4_NEWS_" .. lan_idx]
    end

    local myReportBinder = self.myReportBinder
    myReportBinder.titleName.text = i18NStr.ANNUAL_COMMON_7

    --self.person_tab_comp:UpdateName({i18NStr.PLAY_NAME_4, i18NStr.PLAY_NAME_3})
    for __, comp in pairs(self.person_tab_comps) do
        comp:UpdateName({i18NStr.PLAY_NAME_4, i18NStr.PLAY_NAME_3,i18NStr.PLAY_NAME_2})
    end
    self.menu_tab_comp:UpdateName({i18NStr.ANNUAL_COMMON_5, i18NStr.ANNUAL_COMMON_6, i18NStr.ANNUAL_COMMON_7, i18NStr.ANNUAL_COMMON_8})
    local shareBinder = self.shareBinder

    local transitionBinder = self.transitionBinder
    transitionBinder.lookTxt.text = i18NStr.ANNUAL_COMMON_10
    LocalizationUtil.UpdateUILanguage(self.transitionBinder, self.uiResLoaderCmptCache)
    for k,v in pairs(bigEventBinder.nodes)do
        LocalizationUtil.UpdateUILanguage(CommonHelper.GetUIElemBinder(v), self.uiResLoaderCmptCache)
    end
    if MatchTypeName then
        MatchTypeName = {
            [1] = i18NStr.LOG_VIEW_TAB_NAME_2,
            [2] = i18NStr.LOG_VIEW_TAB_NAME_6,
            [3] = i18NStr.LOG_VIEW_TAB_NAME_3,
            [4] = i18NStr.PLAY_NAME_7,
            [5] = i18NStr.ANNUAL4_SYSTEM_NAME9,
            [6] = i18NStr.PLAY_NAME_5,
            [7] = i18NStr.PLAY_NAME_6,
            [8] = i18NStr.TOURNAMENT_NAME_6,
            [9] = i18NStr.ANNUAL4_SYSTEM_NAME14,
            [11] = i18NStr.ANNUAL4_SYSTEM_NAME6,
            [12] = i18NStr.ANNUAL4_SYSTEM_NAME7,
        }
    end
end

return M
