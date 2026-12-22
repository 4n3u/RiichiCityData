--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/7/18 17:19:57
    Comment: 兑换码界面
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

function M:OnShow(code)
    --self.timerTable = TimerTable.new()
    if code ~= nil then
        self.uiElemsBinder.inputField.text = code;
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.eventMask, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.cancleBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.okBtn, self.OnClickOk)


    Event.AddSelfListener(self, NetEvt.activateRedeemCode, self.OnActivateRedeemCode)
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

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    local uiElemsBinder = self.uiElemsBinder
    local input_str = uiElemsBinder.inputField.text
    if input_str == nil or input_str == "" then
        CommonHelper.ShowTips(i18NStr.REDEEM_INPUT_ERR_TIPS)
        return
    end

    GameModules.ModelMgr:GetModel(EModelType.Activity):activateRedeemCode(input_str)
end

function M:OnActivateRedeemCode(ret_data, req_data)
    if GameModules.CheckHttpCode(ret_data, false) then
        if ret_data.awards ~= nil then
            ---新增，称号奖励不需要在奖励里展示
            local newReward = {}
            for i,reward in pairs(ret_data.awards or {})do
                if reward.category ~= EnumDefine.Category.Title then
                    table.insert(newReward,reward)
                end
            end
            CommonHelper.ShowReward(newReward)
            self:Close()
        end
    else
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.errorTips.text =  GameModules.ErrorCodeMsg(ret_data.code)
        uiElemsBinder.errorTips.gameObject:SetActive(true)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.inputField.placeholder.text = i18NStr.REDEEM_CODE_PLACEHOLDER
    uiElemsBinder.title_txt.text = i18NStr.REDEEM_CODE_TITLE
end

return M
