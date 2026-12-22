--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/12/5 11:16:02
    Comment: 圣诞节 转盘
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
    local uiElemsBinder = self.uiElemsBinder
    local award_binders = {}
    self.award_binders = award_binders
    for _, go in ipairs(uiElemsBinder.award_list) do
        award_binders[_] = CommonHelper.GetUIElemBinder(go)
    end
end

--[[
    0 require commontars::Category category; // 物品类别
    1 require int                  itemId;   // 物品id
    2 require int                  count;    // 物品数量
]]
function M:OnShow(activity_data, data, step_info, finish_cb)
    --self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    self.data = data
    self.step_info = step_info
    self.finish_cb = finish_cb
    local christmasModel = GameModules.ModelMgr:GetModel(EModelType.ChristmasModel)
    self.christmasModel = christmasModel
    local uiElemsBinder = self.uiElemsBinder
    for i = 1, 4 do
        local binder = self.award_binders[i]
        local award = data[i]
        local item_cfg = Configuration.item_config[award.itemId]
        binder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon) 
        binder.numTxt.text = "X" .. award.count
    end
    self.is_spin = false
    uiElemsBinder.select:SetActive(false)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.quitBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.okBtn, self.OnClickOk)

    Event.AddSelfListener(self, NetEvt.xmasSpin, self.OnxmasSpin)
    Event.AddSelfListener(self, NetEvt.xmasQuit, self.OnxmasQuit)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.show_result_timer ~= nil then
        self.show_result_timer:Stop()
        self.show_result_timer = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self.christmasModel:xmasQuit(self.activity_data.activityId)
end

function M:OnClickOk()
    if self.is_spin then
        return
    end
    local floor_info = self.christmasModel:GetFloorInfo()
    if self.step_info.needLife > floor_info.life then
        CommonHelper.ShowTips(i18NStr.AC_CHRISTMAS_SPIN_LIFE_LIMIT)
        return
    end
    self.christmasModel:xmasSpin(self.activity_data.activityId)
    self.spin_start_t = Time.realtimeSinceStartup
end

function M:ShowResultAnim(idx)
    SoundManager.PlayWithPath(EResType.Audios_christmas, "zhuanpan", SoundType.UIBg)
    self.select_award_idx = idx + 1
    local offset = 90 * idx
    local tween = self.uiElemsBinder.spinNode:DORotate(Vector3(0, 0, offset - 360 * 5), 5, csharp.RotateMode.FastBeyond360)
    tween:SetEase(csharp.Ease.OutExpo)
    tween:OnStart(function()
    end)
    tween:OnComplete(function()
        self.uiElemsBinder.select:SetActive(true)
        local award = self.data[idx + 1]
        CommonHelper.ShowReward({award}, function()
            if self.finish_cb then
                self.finish_cb(award)
            end
            self:Close()
        end)
    end)
end

--[[
    data; // 中奖标识 - 奖品列表的数组索引 0 开始
]]
function M:OnxmasSpin(data, req_data)
    self.is_spin = true
    --local floor_info = self.christmasModel:GetFloorInfo()
    --floor_info.life = floor_info.life - self.step_info.needLife
    self:ShowResultAnim(data)

    -- --转盘动画分为2部分， 点击后开始旋转， 3s后显示结果
    -- local elapse_time = Time.realtimeSinceStartup - self.spin_start_t
    -- if elapse_time >= 3 then
    --     --显示结果动画
    --     self:ShowResultAnim(data)
    -- else
    --     if self.show_result_timer ~= nil then
    --         self.show_result_timer:Stop()
    --     end
    --     self.show_result_timer = Timer.New(function()
    --         self.show_result_timer = nil
    --         self:ShowResultAnim(data)
    --     end, 3 - elapse_time, 1, true)
    --     self.show_result_timer:Start()
    -- end
end

function M:OnxmasQuit()
    if self.finish_cb then
        self.finish_cb()
    end
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    uiElemsBinder.quitBtnTxt.text = i18NStr.AC_CHRISTMAS_SPIN_LEAVE
    uiElemsBinder.okBtnTxt.text = i18NStr.AC_CHRISTMAS_SPIN_OK
    uiElemsBinder.costName.text = i18NStr.AC_CHRISTMAS_SPIN_COSTNAME
end

return M
