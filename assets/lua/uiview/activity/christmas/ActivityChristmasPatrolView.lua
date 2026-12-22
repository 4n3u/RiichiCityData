--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/12/5 11:15:06
    Comment: 圣诞节 巡逻警备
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
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(activity_data, step_info, finish_cb)
    --self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    self.step_info = step_info
    self.finish_cb = finish_cb
    local christmasModel = GameModules.ModelMgr:GetModel(EModelType.ChristmasModel)
    self.christmasModel = christmasModel
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.AC_CHRISTMAS_PATROL
    local item_cfg = Configuration.item_config[step_info.award[1].itemId]
    uiElemsBinder.awardImg.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon) 
    uiElemsBinder.costNum.text = step_info.needLife
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.quitBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.awardImg.gameObject, self.OnClickAwardImg)

    Event.AddSelfListener(self, NetEvt.xmasAlertSubmit, self.OnxmasAlertSubmit)
    Event.AddSelfListener(self, NetEvt.xmasQuit, self.OnxmasQuit)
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
    self.christmasModel:xmasQuit(self.activity_data.activityId)
end

function M:OnClickOk()
    local floor_info = self.christmasModel:GetFloorInfo()
    if self.step_info.needLife > floor_info.life then
        CommonHelper.ShowTips(i18NStr.AC_CHRISTMAS_LIFE_LIMIT)
        return
    end
    self.christmasModel:xmasAlertSubmit(self.activity_data.activityId)
end

function M:OnClickAwardImg(go)
    local award = self.step_info.award[1]
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = award.itemId, num = award.num}, go.transform.position)
end

function M:OnxmasAlertSubmit()
    if self.finish_cb ~= nil then
        CommonHelper.ShowReward(self.step_info.award)
        self.finish_cb(true)
    end
    self:Close()
end

function M:OnxmasQuit()
    if self.finish_cb ~= nil then
        self.finish_cb()
    end
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    --LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    uiElemsBinder.title.text = i18NStr.AC_CHRISTMAS_PATROL
    uiElemsBinder.quitBtnTxt.text = i18NStr.AC_CHRISTMAS_PATROL_QUIT
    uiElemsBinder.okBtnTxt.text = i18NStr.AC_CHRISTMAS_PATROL_OK
    uiElemsBinder.costName.text = i18NStr.AC_CHRISTMAS_PATROL_COST
    uiElemsBinder.quitTxt.text = i18NStr.AC_CHRISTMAS_PATROL_BIT_AWARD
end

return M
