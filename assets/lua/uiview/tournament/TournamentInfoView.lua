--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/28 20:29:01
    Comment: 自建賽設置詳情顯示界面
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

function M:OnShow(matchInfo)
    --self.timerTable = TimerTable.new()
    local tips_str = string.format("%s%s", i18NStr.MATCHING_VIEW_PLYAER_4, GameHelper.RoundTypeToName(matchInfo.round))
    tips_str = tips_str .. string.format("，%s+%s%s", matchInfo.operFixedTime, matchInfo.operVarTime, i18NStr.COMMON_NAME_SECOND)
    tips_str = tips_str .. string.format("，%s", i18NStr["TOURNAMENT_CREATE_CHI_" .. matchInfo.numRedCard])
    if matchInfo.isChiDuan then
        tips_str = tips_str .. string.format("，%s%s", i18NStr.BUILD_MAINPAGE_SHI_DAUN_1)
    else
        tips_str = tips_str .. string.format("，%s%s", i18NStr.BUILD_MAINPAGE_SHI_DAUN_2)
    end
    self.uiElemsBinder.contentText.text = tips_str
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

return M
