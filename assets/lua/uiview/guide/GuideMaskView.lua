--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/23 11:49:03
    Comment: 含有遮罩類型的引導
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
local cache_vec2 = Vector2.New(0, 0)
function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.guideTargetBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.guideTarget)
    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.guideModel = guideModel
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self:RefreshGuideStep()
end

function M:OnRefresh()
    self:RefreshGuideStep()
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.eventMask, self.OnClickEventMask)

    local guideTargetBinder = self.guideTargetBinder
    UITools.AddSelfClickHandle(self, guideTargetBinder.guideGachaBtn, self.OnClickGachaBtn)
    UITools.AddSelfClickHandle(self, guideTargetBinder.oneDrawBtn, self.OnClickOneDrawBtn)
    UITools.AddSelfClickHandle(self, guideTargetBinder.setYiTab, self.OnClickSetYiTab)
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

function M:OnClickEventMask()
end

function M:RefreshGuideStep()
    local uiElemsBinder = self.uiElemsBinder
    local cur_cfg_item = self.guideModel:GetCurGuideCfg()
    self.cur_cfg_item = cur_cfg_item
    if cur_cfg_item.open_view ~= nil then
        UIHelper.ShowView(cur_cfg_item.open_view, cur_cfg_item.view_param)
    end

    for _, target_go in pairs(self.guideTargetBinder) do
        target_go:SetActive(false)        
    end
    local offset = 0;
    if cur_cfg_item.guide_target == "oneDrawBtn" and DeviceConfig.IS_WINDOW_CUTOUT then
        offset = -35;
    end
    local guide_target = self.guideTargetBinder[cur_cfg_item.guide_target]
    if guide_target ~= nil then
        guide_target:SetActive(true)
        if offset ~= 0 then
            local rect_trans = guide_target:GetComponent("RectTransform");
            local pos = rect_trans.anchoredPosition
            rect_trans.anchoredPosition = cache_vec2:Set(pos.x + offset, pos.y)
        end
        uiElemsBinder.mask:SquareExecute(uiElemsBinder.mask.gameObject, guide_target.gameObject, self.viewCanvas.gameObject)

    else
        logError("guide_target is nil %s, %s", cur_cfg_item.guide_target, TableUtil.ToString(cur_cfg_item))
    end

    if cur_cfg_item.guide_mask_type == 1 then
        uiElemsBinder.setGuide:SetActive(true)
        uiElemsBinder.fingerGuide:SetActive(false)
    else
        uiElemsBinder.setGuide:SetActive(false)
        uiElemsBinder.fingerGuide:SetActive(true)
        uiElemsBinder.fingerGuide.transform.position = guide_target.transform.position
        local size = guide_target.transform.sizeDelta
        uiElemsBinder.rectSelect.transform.sizeDelta = Vector2.New(size.x + 15+offset, size.y + 15)
        uiElemsBinder.finger.localPosition = Vector3.New(0, 60 + size.y / 2, 0)
    end
end

function M:OnClickGachaBtn()
    if self.cur_cfg_item.open_view ~= nil then
        UIHelper.HideView(self.cur_cfg_item.open_view)
    end
    UIHelper.ShowView(UIViewDef.Draw)
    self.guideModel:GoToNextStep()
    CommonHelper.GameFlowLog("guide_welcome_gacha_click")
end

function M:OnClickOneDrawBtn()
    if self.cur_cfg_item.open_view ~= nil then
        UIHelper.HideView(self.cur_cfg_item.open_view)
    end
    GameModules.ModelMgr:GetModel(EModelType.Guide):SetIsDrawCard(true)
    --模拟抽卡获得一色清美
    GameModules.ModelMgr:GetModel(EModelType.Shop):SetGuideDrawData()
    
    --打点获得 获得环奈
    CommonHelper.GameFlowLog("guide_welcome_gacha_role_display")

    GameModules.ProceMgr:ChangeProce(EProceStateType.Lottery, nil, function()
        --回到大厅场景
        local is_in_guide = GameModules.ModelMgr:GetModel(EModelType.Guide):GetIsGuide()
        if is_in_guide then
            GameModules.ModelMgr:GetModel(EModelType.Guide):GoToNextStep()
            GameModules.ProceMgr:ChangeProce(EProceStateType.Guide)
        else
            GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, nil, nil, nil, function()
            
            end)
        end
    end)
end

function M:OnClickSetYiTab()
    if self.cur_cfg_item.open_view ~= nil then
        UIHelper.HideView(self.cur_cfg_item.open_view)
    end
    --显示役详情界面
    self.guideModel:GoToNextStep()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.contentTxt.text = i18NStr.GUILDE_SET_TIPS
    uiElemsBinder.continueTxt.text = i18NStr.GUIDE_CLICK_HERE
    uiElemsBinder.oneDrawBtnTxt.text = i18NStr.DRAW_ONE_DRAW_BTN
end

return M
