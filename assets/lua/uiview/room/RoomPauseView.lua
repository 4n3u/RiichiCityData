--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/6/15 16:59:27
    Comment: 房間暫停提示
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local is_replay = true
    if game ~= nil and game.game_type == EGameType.Normal then
        is_replay = false
    end
    self.uiElemsBinder.exitBtn:SetActive(is_replay)
   
    local is_pause = game.is_pause 
    if is_pause then
        self.uiElemsBinder.pauseBtn:SetActive(false)
        self.uiElemsBinder.reStartBtn:SetActive(true)
    else
        self.uiElemsBinder.reStartBtn:SetActive(true)
        self.uiElemsBinder.reStartBtn:SetActive(false)
    end
    self.uiElemsBinder.menuBox:SetActive(false)
    local room_data = GameModules.ProceMgr:GetCurrProce():GetGame():GetEnterRoomData()
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    local options = room_data.options
    local is_master = false
    if options.game_play == EnumDefine.GamePlayType.Match and not is_replay then
        if options.match_type == EnumDefine.MatchType.SelfBuild then
            --是否是管理员
            for k,v in pairs(room_data.players or {}) do
                if v.user.user_id == my_user_id then
                    is_master = v.user.is_self_manager
                    break
                end
            end
        end
    end
    self.uiElemsBinder.menuBtn:SetActive(is_master)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.exitBtn, self.OnClickExitBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.settingBtn, self.OnClickSetting)
    UITools.AddSelfClickHandle(self, uiElemsBinder.menuBtn, self.OnClickMenuBox)

    UITools.AddSelfClickHandle(self, uiElemsBinder.pauseBtn, self.OnClickPasue)
    UITools.AddSelfClickHandle(self, uiElemsBinder.reStartBtn, self.OnClickReStart)
    UITools.AddSelfClickHandle(self, uiElemsBinder.endBtn, self.OnClickEnd)
    UITools.AddSelfClickHandle(self, uiElemsBinder.eventMask, self.OnClickMask)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickExitBtn()
    local room_data = GameModules.ProceMgr:GetCurrProce():GetGame():GetEnterRoomData()
    local viewDef = room_data.options.viewDef
    local viewParams = room_data.options.viewParams
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, viewDef, viewParams)
end

function M:OnClickSetting()
    UIHelper.ShowView(UIViewDef.GameSet)
end

function M:OnClickMenuBox()
    local uiElemsBinder = self.uiElemsBinder
    local is_show = uiElemsBinder.menuBox.activeSelf
    uiElemsBinder.menuBox:SetActive(not is_show)
end

function M:OnClickPasue()
    local room_data = GameModules.ProceMgr:GetCurrProce():GetGame():GetEnterRoomData()
    CommonHelper.ShowConfirm(i18NStr.MAKE_PAUSE_ASK,function()
        local options =room_data.options 
        local normalModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
        self.matchModel:controlSelfRoom(1, normalModel.room_id, options.self_match_id)
    end)

    -- UIHelper.ShowView(UIViewDef.CommonConfirmBig,i18NStr.MAKE_PAUSE_TIT,i18NStr.MAKE_PAUSE_ASK,function()
    --     local options =room_data.options 
    --     local normalModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    --     self.matchModel:controlSelfRoom(1, normalModel.room_id, options.self_match_id)
    -- end)
end

function M:OnClickReStart()

    local room_data = GameModules.ProceMgr:GetCurrProce():GetGame():GetEnterRoomData()
    CommonHelper.ShowConfirm(i18NStr.MAKE_RS_ASK,function()
        local options =room_data.options 
        local normalModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
        self.matchModel:controlSelfRoom(2, normalModel.room_id, options.self_match_id)
    end)

    -- UIHelper.ShowView(UIViewDef.CommonConfirmBig,i18NStr.MAKE_RS_TIT,i18NStr.MAKE_RS_ASK,function()
    --     local options =room_data.options 
    --     local normalModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    --     self.matchModel:controlSelfRoom(2, normalModel.room_id, options.self_match_id)
    -- end)
end

function M:OnClickEnd()
    local room_data = GameModules.ProceMgr:GetCurrProce():GetGame():GetEnterRoomData()

    CommonHelper.ShowConfirm(i18NStr.MAKE_END_ASK,function()
        local options =room_data.options 
        local normalModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
        self.matchModel:controlSelfRoom(3, normalModel.room_id, options.self_match_id)
    end)
    
    -- UIHelper.ShowView(UIViewDef.CommonConfirmBig,i18NStr.MAKE_END_TIT,i18NStr.MAKE_END_ASK,function()
    --     local options =room_data.options 
    --     local normalModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    --     self.matchModel:controlSelfRoom(3, normalModel.room_id, options.self_match_id)
    -- end)
end

function M:OnClickMask()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.menuBox:SetActive(false)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
