--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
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

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class VIPRewardAnimatorViewBinder
---@field mask UnityEngine.GameObject
---@field text1 UnityEngine.UI.Text
---@field text2 UnityEngine.UI.Text
---@field animator UnityEngine.Animator
function M:OnBindVariable()
    ---@type VIPRewardAnimatorViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(vipReward)
    self.timerTable = TimerTable.new()
    --等动画播放2s 然后关闭界面 弹出奖励
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local homeData = playerModel:GetHomeUserData()
    if homeData.vipActiveAt and homeData.vipExpiredAt then
        local serverTime = CommonHelper.GetCurrSrvTime()
        if homeData.vipExpiredAt > 0 and serverTime < homeData.vipExpiredAt then--已拥有
            local d,h,m = DateUtil.TimeToDMS(homeData.vipExpiredAt)
            if d <= 0 then
                d = 1;
            end
            self.uiElemsBinder.text2.text = string.format(i18NStr.VIP_REMAIN_TIME,d);
        end
    end
    self.uiElemsBinder.text1.text = i18NStr.MONTHLY_PASS_CHEKIN_TITLES
    self.timerTable:Append(function()
        CommonHelper.ShowReward(vipReward, nil, "logo")
        self:Close()
    end,2,1)
    SoundManager.Play("yuekaqiandao", SoundType.UI)
end

--订阅事件
function M:OnInitEvent()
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

return M
