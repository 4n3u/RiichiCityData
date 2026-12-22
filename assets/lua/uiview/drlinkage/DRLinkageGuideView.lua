--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DRLinkageGuideViewBinder
---@field mask UnityEngine.GameObject
---@field preBtn UnityEngine.GameObject
---@field nextBtn UnityEngine.GameObject
---@field listView UnityEngine.UI.ListView

function M:OnBindVariable()
    ---@type DRLinkageGuideViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local banner_dots = {}
    local len = #self.uiElemsBinder.dots
    if len > 0 then
        for i = 1, len do
            banner_dots[i] = CommonHelper.GetUIElemBinder(self.uiElemsBinder.dots[i])
        end
    end
    self.banner_dots = banner_dots
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.banner_idx = 1
    self.isOpen = true
    self:UpdateActivityBannerRes(self.banner_idx)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    local drag_start_pos
    csharp.EventHandlerComp.GetOrAdd(self.uiElemsBinder.bannerBtn).onBeginDrag = function(comp, eventData)
        drag_start_pos = eventData.position
    end
    csharp.EventHandlerComp.GetOrAdd(self.uiElemsBinder.bannerBtn).onEndDrag = function(comp, eventData)
        local delta_pos = eventData.position - drag_start_pos
        self:ChangeActivityBanner(delta_pos.x < 0)
    end

    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.preBtn,self.OnClickPreBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.nextBtn,self.OnClickNextBtn)
end

function M:OnClickPreBtn()
    self:ChangeActivityBanner()
end


function M:OnClickNextBtn()
    self:ChangeActivityBanner(true)
end


function M:OnClickClose()
    self:Close()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:ChangeActivityBanner(forward)
    if forward then
        self.banner_idx = self.banner_idx + 1
        if self.banner_idx > #self.uiElemsBinder.banner_imgs then
            self.banner_idx = 1
        end
    else
        self.banner_idx = self.banner_idx - 1
        if self.banner_idx < 1 then
            self.banner_idx = #self.uiElemsBinder.banner_imgs
        end
    end
    self:UpdateActivityBannerRes(self.banner_idx, not forward)
end

function M:UpdateActivityBannerRes(banner_idx, isLeft)
    --当前banner移动过来，之前的banner移动出去
    self.banner_idx = banner_idx
    local preBannerCount
    if self.banner_idx - 1 < 1 then
        preBannerCount = #self.uiElemsBinder.banner_imgs
    else
        preBannerCount = self.banner_idx - 1
    end
    local curBanner = self.uiElemsBinder.banner_imgs[self.banner_idx]

    if self.pre_bannder_pos_idx ~= nil then
        local preBanner = self.uiElemsBinder.banner_imgs[self.pre_bannder_pos_idx]
        preBanner:DOKill()
        preBanner.anchoredPosition = cache_vec2:Set(0, 0)
        if isLeft then
            preBanner:DOLocalMove(cache_vec3:Set(1541, 0, 0), 1)
        else
            preBanner:DOLocalMove(cache_vec3:Set(-1541, 0, 0), 1)
        end
    end

    if not self.isOpen then
        --动画移动
        curBanner:DOKill()
        if isLeft then
            curBanner.anchoredPosition = cache_vec2:Set(-1541, 0)
        else
            curBanner.anchoredPosition = cache_vec2:Set(1541, 0)
        end
        curBanner:DOLocalMove(cache_vec3:Set(0, 0, 0), 1)
    else
        curBanner.anchoredPosition = cache_vec2:Set(0, 0)
    end
    self.isOpen = false
    --banner下的圆点
    for _, binder in ipairs(self.banner_dots) do
        binder.solid:SetActive(_ == banner_idx)
    end
    self.pre_bannder_pos_idx = banner_idx
end

function M:OnClose()
    self.pre_bannder_pos_idx = nil
    self.banner_idx = 1
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
