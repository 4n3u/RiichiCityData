--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/27 20:38:44
    Comment: 自建賽管理
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
end

function M:OnInitChildView()
    self.randomView = self:CreateChildView(
        self.ViewGo.transform,
        UISubViewDef.BuildManageRandom,
        self.uiElemsBinder.randomRoot
    )

    self.setView = self:CreateChildView(
        self.ViewGo.transform,
        UISubViewDef.BuildManageSet,
        self.uiElemsBinder.setRoot
    )
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    local cur_enter_build_data = matchModel:GetCurBuildData()
    self.matchModel = matchModel
    matchModel:getSelfManageInfo(cur_enter_build_data.matchID)
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    --1：随机匹配 2：指定匹配 3：高级匹配
    --test
    --cur_enter_build_data.matchInfo.matchRulesType = 2
    if cur_enter_build_data.matchInfo.matchRulesType == 1 then
        self.randomView:Show()
    else
        self.setView:Show()
    end
end

function M:OnRefresh()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    self.matchModel:getSelfManageInfo(cur_enter_build_data.matchID)
    if cur_enter_build_data.matchInfo.matchRulesType == 1 then
        self.randomView:Show()
        self.setView:Close()
    else
        self.setView:Show()
        self.randomView:Close()
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.change_btn, self.OnClickChange)
    UITools.AddSelfClickHandle(self, uiElemsBinder.reset_btn, self.OnClickReset)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    Event.AddSelfListener(self, NetEvt.getSelfManageInfo, self.OnGetSelfManageInfo)
    Event.AddSelfListener(self, NetEvt.resetSelfMatch, self.OnResetSelfMatch)

    Event.AddSelfListener(self, NetEvt.kickSelfUser, self.OnKickSelfUser)
    Event.AddSelfListener(self, NetEvt.changeSelfCfg, self.OnChangeSelfCfg)

    Event.AddSelfListener(self, NetEvt.enterSelfBuild, self.OnEnterSelfBuild)
    Event.AddSelfListener(self, NetEvt.delSelfBuild, self.OndDelSelfBuild)
    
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

function M:OnGetSelfManageInfo()
end

function M:OnResetSelfMatch()
    --self.ready_list_view:UpdateListData({})
end

function M:OnClickChange()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    UIHelper.ShowView(UIViewDef.TournamentCreate, function(match_info)
        self.matchModel:changeSelfCfg(match_info, cur_enter_build_data.matchID)
    end, cur_enter_build_data.matchInfo,cur_enter_build_data.matchID)
end

function M:OnClickReset()
    UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.BUILD_MANAGE_RESET_TIPS, function()
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        self.matchModel:resetSelfMatch(cur_enter_build_data.matchID)
    end)
end

function M:OnKickSelfUser(data, req_data)
    local user_data = self.matchModel:GetCurBuildUserData()
    for _, user in ipairs(user_data) do
        if user.userID == req_data.userID then
            table.remove(user_data, _)
            break
        end
    end
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    if cur_enter_build_data.matchInfo.matchRulesType == 1 then
        self.randomView:OnKickSelfUser(data, req_data)
    else
        self.setView:OnKickSelfUser(data, req_data)
    end

    self:OnRefresh()
end

function M:OnChangeSelfCfg(ret_data)
    --重新刷新下配置
    --self:OnRefresh()

    if ret_data and ret_data.code == ErrorCode.OK then
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        self.matchModel:enterSelfBuild(cur_enter_build_data.matchID)
    end
end

function M:OnEnterSelfBuild()
    self:OnRefresh()
end

function M:OndDelSelfBuild(data,req_data)
    
    
end

function M:UpdateLanguage()
    --self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
