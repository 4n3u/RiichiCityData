--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/10/26 16:21:49
    Comment: 角色搜索界面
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

function M:OnShow(cb_fun)
    --self.timerTable = TimerTable.new()
    self.cb_fun = cb_fun
    self:ShowResult(false)
    self.uiElemsBinder.inputField.text = ""
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.matchModel = matchModel
    self.uiElemsBinder.inputField:Select()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancleBtn, self.OnClickCancle)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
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

    if self.cb_fun ~= nil then
        local ok = self.cb_fun(seatch_str)
        if not ok then
            self:ShowResult(true)
        else
            self:Close()
        end
    else
        self:Close()
    end
end

function M:OnClickCancle()
    self:ShowResult(false)
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.ok_txt.text = i18NStr.COMMON_NAME_QUEREN
    uiElemsBinder.cancle_txt.text = i18NStr.COMMON_NAME_QUXIAO
    uiElemsBinder.title_txt.text = i18NStr.TOURNAMENT_ROLE_SEARCH_TITLE
    uiElemsBinder.search_title_txt.text = i18NStr.TOURNAMENT_ROLE_SEARCH_TIPS
end

return M
