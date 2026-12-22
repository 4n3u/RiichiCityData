--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/3/30 12:22:16
    Comment: 投票彈窗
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
    self.show_nick_name = nil
    self.data = nil
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(data)
    --self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    self.count_time = data.LeftTime
    self.count_down_timer = Timer.New(self.OnCountDownTimer, 1, self.count_time, false, self)
    self.count_down_timer:Start()
    uiElemsBinder.countDown.text = self.count_time
    local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game,data)
    if data.player_count == 2 then
        uiElemsBinder.tipsTxt.text = string.format(i18NStr.VOTE_TIPS,show_nick_name)
    else
        uiElemsBinder.tipsTxt.text = string.format(i18NStr.VOTE_TIPS_1,show_nick_name)
    end
    self.show_nick_name = show_nick_name
    self.data = data
end

function M:OnRefresh()
    self:PutAway(false)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.confirmBtn, self.OnClickConfirm)
    UITools.AddSelfButtonClick(self, uiElemsBinder.cancleBtn, self.OnClickCancle)
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.count_down_timer ~= nil then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickConfirm()
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqTerminationVote(true)
end

function M:OnClickCancle()
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqTerminationVote(false)
end

function M:OnClickClose()
    --只是收起的操作
    self:PutAway(true)
end

function M:PutAway(b)
    local uiElemsBinder = self.uiElemsBinder
    if b then
        uiElemsBinder.mask:SetActive(false)
        uiElemsBinder.offset.localPosition = Vector3.New(100000, 0, 0)
    else
        uiElemsBinder.mask:SetActive(true)
        uiElemsBinder.offset.localPosition = Vector3.New(0, 0, 0)
    end
end

function M:OnCountDownTimer()
    self.count_time = self.count_time - 1
    if self.count_time < 0 then
        self.count_time = 0
    else
        self.uiElemsBinder.countDown.text = self.count_time
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    
    if self.show_nick_name then        
        if self.data.player_count == 2 then
            uiElemsBinder.tipsTxt.text = string.format(i18NStr.VOTE_TIPS,self.show_nick_name)
        else
            uiElemsBinder.tipsTxt.text = string.format(i18NStr.VOTE_TIPS_1,self.show_nick_name)
        end
    end

end

return M
