--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/28 18:45:42
    Comment: 比賽搜索框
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
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    --Vector2.New(940, 440), Vector2.New(940, 675)
    --self.uiElemsBinder.bg.sizeDelta = Vector2.New(940, 440)
    self:ShowResult(false)
    self.uiElemsBinder.inputField.text = ""
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.matchModel = matchModel
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.enterBtn, self.OnClickEnter)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancleBtn, self.OnClickCancle)

    Event.AddSelfListener(self, NetEvt.readSelfList, self.OnReadSelfList)
    Event.AddSelfListener(self, NetEvt.enterSelfBuild, self.OnEnterSelfBuild)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.search_result_data = nil
end

--界面销毁
function M:OnDestroy()
end

function M:ShowResult(is_show_result)
    self.uiElemsBinder.searchResultRoot:SetActive(is_show_result)
    self.uiElemsBinder.searchRoot:SetActive(not is_show_result)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickOk()
    local seatch_str = self.uiElemsBinder.inputField.text
    if seatch_str == nil or seatch_str == "" then
        CommonHelper.ShowTips(i18NStr.SEARCH_INPUT_TIPS_ERR)
        return
    end

    local id = tonumber(seatch_str)
    local name
    if id == nil then
        name = seatch_str
    end

    self.matchModel:readSelfList(EnumDefine.MatchTagType.Find, id, 0, 0, name)
end

function M:ReqEnterMatch(id, password)
    local matchModel = self.matchModel
    matchModel:enterSelfBuild(id, password)
end

function M:OnClickEnter()
    
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    local has_enter_pw = false
    if (self.search_result_data.ownerID ~= nil and self.search_result_data.ownerID == my_user_id) or self.search_result_data.isCachePassword == true then
        has_enter_pw = true
    end

    if self.search_result_data.enterRulesType == EnumDefine.MatchEnterRulesType.Password and has_enter_pw == false then
        --弹出密码输入框
        UIHelper.ShowView(UIViewDef.PasswordInput,
        function(password_str)
            self.enterPassWord = password_str
            self:ReqEnterMatch(self.search_result_data.id, password_str) 
        end,
        function()
            self.enterPassWord = nil
        end)
    else
        self:ReqEnterMatch(self.search_result_data.id) 
    end
end

function M:OnClickCancle()
    self:ShowResult(false)
end

function M:OnReadSelfList(tag, data_list)
    local uiElemsBinder = self.uiElemsBinder
    if tag == EnumDefine.MatchTagType.Find then
        self:ShowResult(true)
        if data_list ~= nil and #data_list > 0 then
            local data = data_list[1]
            uiElemsBinder.id_txt.text = string.format("ID:%s", data.id)
            uiElemsBinder.match_title_txt.text = data.name
            uiElemsBinder.enterBtn:SetActive(true)
            if data.enterRulesType == EnumDefine.MatchEnterRulesType.Password then
                uiElemsBinder.enter_txt.text = i18NStr.TOURNAMENT_VIEW_PASSWORD
            else
                uiElemsBinder.enter_txt.text = i18NStr.TOURNAMENT_VIEW_ENTER
            end
            self.search_result_data = data
            uiElemsBinder.cancleBtn.transform.anchoredPosition = Vector2.New(236, -235)
        else
            uiElemsBinder.id_txt.text = ""
            uiElemsBinder.match_title_txt.text = i18NStr.TOURNAMENT_SEARCH_NOT_EXIST
            uiElemsBinder.enterBtn:SetActive(false)
            self.search_result_data = nil
            uiElemsBinder.cancleBtn.transform.anchoredPosition = Vector2.New(0, -235)
        end
        --self.uiElemsBinder.bg.sizeDelta = Vector2.New(940, 675)
    end
end

function M:OnEnterSelfBuild()
    self:Close()
    UIHelper.HideView(UIViewDef.Tournament)
    UIHelper.ShowView(UIViewDef.TournamentBuild)
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.ok_txt.text = i18NStr.COMMON_NAME_QUEREN
    uiElemsBinder.cancle_txt.text = i18NStr.COMMON_NAME_QUXIAO
    uiElemsBinder.title_txt.text = i18NStr.TOURNAMENT_SEARCH_NAME
end

return M
