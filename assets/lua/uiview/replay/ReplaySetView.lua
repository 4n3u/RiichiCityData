--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/5/13 18:42:28
    Comment: 牌谱设置界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local selectColor = Color.New(169 / 255, 254 / 255, 83 / 255, 1)
local normalColor = Color.New(255 / 255, 255 / 255, 255 / 255, 1)

local outPos = 268
local cache_vec3 = Vector3.New(0, 0, 0)


--废弃
local setting_type_to_idx = {
    [EMjSettingType.ShowHands] = 1,
    [EMjSettingType.ShowChongCards] = 2,
    [EMjSettingType.ShowHeapCards] = 3,
    [EMjSettingType.ShowAnim] = 4,
    [EMjSettingType.HideName] = 5,
    [EMjSettingType.ShowReplayView] = 3,
    [EMjSettingType.ShowTingCardState] = 6,
}

local replay_idx_to_setting_type = {
    [1] = EMjSettingType.ShowHands,
    [2] = EMjSettingType.ShowChongCards,
    [3] = EMjSettingType.ShowHeapCards,
    [4] = EMjSettingType.ShowAnim,
    [5] = EMjSettingType.HideName,
    [6] = EMjSettingType.ShowTingCardState,
}

local watch_idx_to_setting_type = {
    [1] = EMjSettingType.ShowHands,
    [2] = EMjSettingType.ShowChongCards,
    [3] = EMjSettingType.ShowReplayView,
    [4] = EMjSettingType.ShowTingCardState,
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.is_disable_hide_name = false
    self.is_disable_heap_cards = false
end

--[[
    is_watch:是否观战中，观战显示的按钮不同
]]
function M:OnShow(is_watch,is_analyze)
    if CommonHelper.IsWatchingWindow() then
        self.ViewGo:SetActive(false)
    end
    self.is_watch = is_watch
    local operateItemsBinder = {}
    self.operateItemsBinder = operateItemsBinder
    local setList
    if is_watch then
        setList = self.uiElemsBinder.watchSetList
        self.uiElemsBinder.tweenNode.gameObject:SetActive(false)
        self.uiElemsBinder.watchTweenNode.gameObject:SetActive(true)
    else
        setList = self.uiElemsBinder.setList
        self.uiElemsBinder.tweenNode.gameObject:SetActive(true)
        self.uiElemsBinder.watchTweenNode.gameObject:SetActive(false)
    end
    self.setList = setList
    for _, itemGo in ipairs(setList) do
        local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
        operateItemsBinder[_] = elemsBinder
        UITools.AddSelfClickHandle(self, itemGo, self.OnClickToggle, _)
    end
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    local setting_tab
    if is_watch then
        setting_tab = replayModel:GetWatchSet()
        self.idx_to_setting_type = watch_idx_to_setting_type
    else
        setting_tab = replayModel:GetReplaySet()
        self.idx_to_setting_type = replay_idx_to_setting_type
    end

    self.setting_tab = setting_tab

    for setting_type, v in pairs(setting_tab) do

        local idx = self:GetSetIdx(setting_type)
        local elemsBinder = operateItemsBinder[idx]
        --隐藏昵称的牌谱不可操作 add in 2023.3.22
        if not is_watch then
            if setting_type == EMjSettingType.HideName then
                local is_with_user = replayModel:GetCurRoomData().isWithUser
                if not is_with_user then
                    --修改sprite表现
                    elemsBinder.background.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget2,"log_btn_13_kuang2")
                    elemsBinder.checkmarkImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget2, "log_btn_13_gou2")
                    self.is_disable_hide_name = true
                    v = true
                end
            elseif setting_type == EMjSettingType.ShowHeapCards then
                local roomData = replayModel:GetCurRoomData()
                local game_mode = roomData.options.game_mode
                if game_mode == EnumDefine.GameModeType.Seventeen then
                    elemsBinder.background.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget2,"log_btn_13_kuang2")
                    elemsBinder.checkmarkImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget2, "log_btn_13_gou2")
                    self.is_disable_heap_cards = true
                    v = false
                end
            end
        end

        elemsBinder.checkmark:SetActive(v)
        if v then
            elemsBinder.label.color = selectColor
        else
            elemsBinder.label.color = normalColor
        end
    end
    
    if is_analyze then
        self:OnReplayAnalyzeOverWrite(true)
    end

    self:UpdateLanguage()
    self:OnUpdatePaiShanShow()
end

function M:GetSetIdx(set_type)

    for idx,v in pairs(self.idx_to_setting_type or {}) do
        if v == set_type then
            return idx
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.inOutBtn, self.OnClickInOut)
    UITools.AddSelfClickHandle(self, uiElemsBinder.watchInOutBtn, self.OnClickWatchInOut)
    UITools.AddSelfClickHandle(self, uiElemsBinder.hideLeftBtn, self.OnClickHideLeft)
    UITools.AddSelfClickHandle(self, uiElemsBinder.watchHideLeftBtn, self.OnClickWatchHideLeft)
    Event.AddSelfListener(self, InternalEvt.on_update_paishan_show, self.OnUpdatePaiShanShow)
    Event.AddSelfListener(self, InternalEvt.replay_analyze_overwrite, self.OnReplayAnalyzeOverWrite)
end

function M:OnUpdatePaiShanShow()
    local bgRes = "log_di_gongju"
    if GameParam.PaiShanShowType == EMjPaiShanType.Show then
        self.uiElemsBinder.setList[3]:SetActive(true)
        for i, v in pairs(self.uiElemsBinder.setList) do
            local tran = v:GetComponent(typeof(UnityEngine.RectTransform))
            tran.sizeDelta = Vector3(tran.sizeDelta.x, 83, 0)
        end
    else
        self.uiElemsBinder.setList[3]:SetActive(false)
        for i, v in pairs(self.uiElemsBinder.setList) do
            local tran = v:GetComponent(typeof(UnityEngine.RectTransform))
            tran.sizeDelta = Vector3(tran.sizeDelta.x, 82, 0)
        end
        bgRes = "log_di_gongju_5"
    end
    self.uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("LogNew", bgRes)
    self.uiElemsBinder.bg:SetNativeSize()
end

function M:OnReplayAnalyzeOverWrite(isShow)
    if isShow then 
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.tweenNode.transform.localScale = cache_vec3:Set(0.85,0.85,0.85)
        uiElemsBinder.tweenNode.transform.localPosition =  cache_vec3:Set(235,100,0)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickToggle(go, idx)
    
    local setting_type = self.idx_to_setting_type[idx]
    if setting_type == EMjSettingType.ShowHands then
        local gameReplay = GameModules.ProceMgr:GetCurrProce():GetGame()
        if not gameReplay.is_game_start then
            return
        end
    end

    --牌谱如果是隐藏昵称牌谱这个选项无效
    if setting_type == EMjSettingType.HideName and  not self.is_watch and  self.is_disable_hide_name then
        return
    end
    if setting_type == EMjSettingType.ShowHeapCards and self.is_disable_heap_cards then
        return
    end

    local elemsBinder = self.operateItemsBinder[idx]
    local toggle = elemsBinder.checkmark
    local isOn = toggle.activeSelf
    isOn = not isOn
    toggle:SetActive(isOn)
    if isOn then
        elemsBinder.label.color = selectColor
    else
        elemsBinder.label.color = normalColor
    end
    self.setting_tab[setting_type] = isOn
    if not self.is_watch then
        local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
        replayModel:RefreshLocalReplaySetting(setting_type,isOn)
    end
    Event.Brocast(InternalEvt.update_replay_set, setting_type, isOn)
end

function M:OnClickInOut()
    self.uiElemsBinder.replayBg:SetActive(true)
    self.uiElemsBinder.inOutBtn:SetActive(false)
    self.uiElemsBinder.replayAnimator:Play("ReplaySetPanel_open")
end

function M:OnClickHideLeft()
    self.uiElemsBinder.replayBg:SetActive(false)
    self.uiElemsBinder.inOutBtn:SetActive(true)
    self.uiElemsBinder.replayAnimator:Play("ReplaySetPanel_close")
end

function M:OnClickWatchHideLeft()
    self.uiElemsBinder.watchBg:SetActive(false)
    self.uiElemsBinder.watchInOutBtn:SetActive(true)
    self.uiElemsBinder.replayAnimator:Play("ReplaySetPanel_close")
end

function M:OnClickWatchInOut()
    self.uiElemsBinder.watchBg:SetActive(true)
    self.uiElemsBinder.watchInOutBtn:SetActive(false)
    self.uiElemsBinder.replayAnimator:Play("ReplaySetPanel_open")
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    if not self.IsShow then
        return
    end

    local lang = {
        [1] = i18NStr.REPLAYSET_VIEW_OPRATE1,
        [2] = i18NStr.REPLAYSET_VIEW_OPRATE2,
        [3] = i18NStr.REPLAYSET_VIEW_OPRATE3,
        [4] = i18NStr.REPLAYSET_VIEW_OPRATE4,
        [5] = i18NStr.REPLAYSET_VIEW_OPRATE5,
        [6] = i18NStr.REPLAYSET_VIEW_OPRATE7
    }

    if self.is_watch then
        lang = {
            [1] = i18NStr.REPLAYSET_VIEW_OPRATE1,
            [2] = i18NStr.REPLAYSET_VIEW_OPRATE2,
            [3] = i18NStr.REPLAYSET_VIEW_OPRATE6,
            [4] = i18NStr.REPLAYSET_VIEW_OPRATE7,
        }
    end

    for _, elemsBinder in ipairs(self.operateItemsBinder) do
        local name = lang[_]
        elemsBinder.label.text = name
    end
end

return M
