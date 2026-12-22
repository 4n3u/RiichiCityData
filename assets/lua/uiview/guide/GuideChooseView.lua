--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/23 17:47:42
    Comment: 引導選擇界面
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
    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.guideModel = guideModel
    self:RefreshGuideStep()
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.chooseBtnOne, self.OnClickChooseBtnOne)
    UITools.AddSelfClickHandle(self, uiElemsBinder.chooseBtnTwo, self.OnClickChooseBtnTwo)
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

function M:RefreshGuideStep()
    local uiElemsBinder = self.uiElemsBinder
    local cur_cfg_item = self.guideModel:GetCurGuideCfg()
    uiElemsBinder.chooseOneTxt.text = i18NStr[cur_cfg_item.content]
    if cur_cfg_item.content2 ~= nil then
        uiElemsBinder.chooseBtnTwo:SetActive(true)
        uiElemsBinder.chooseTwoTxt.text = i18NStr[cur_cfg_item.content2]
    else
        uiElemsBinder.chooseBtnTwo:SetActive(false)
    end
    if cur_cfg_item.title ~= nil then
        uiElemsBinder.titleRoot:SetActive(true)
        uiElemsBinder.titleTxt.text = i18NStr[cur_cfg_item.title]
    else
        uiElemsBinder.titleRoot:SetActive(false)
    end
end

function M:OnClickChooseBtnOne()
    self.guideModel:GoToNextStep()
    local guide_stage = self.guideModel:GetGuideStage()
    if guide_stage == 5 then
        --打点点击黄色的按钮
        CommonHelper.GameFlowLog("guide_choose_yellow")
    end
end

function M:OnClickChooseBtnTwo()
    local cur_cfg_item = self.guideModel:GetCurGuideCfg()
    if cur_cfg_item.skip_to_stage ~= nil then
        self.guideModel:SkipToStage(cur_cfg_item.skip_to_stage)
    end
    self.guideModel:GoToNextStep()
    local guide_stage = self.guideModel:GetGuideStage()
    if guide_stage == 5 then
        --点击蓝色的按钮
        CommonHelper.GameFlowLog("guide_choose_blue")
    end
end

return M
