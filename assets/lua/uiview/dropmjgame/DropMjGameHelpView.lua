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
function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DropMjGameHelpBinder
---@field right_switch_arrowObj UnityEngine.GameObject
---@field left_switch_arrowObj UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field pageView PageView
---@field scrollView UnityEngine.UI.ScrollRect
---@field titleText UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type DropMjGameHelpBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

local drag_start_pos
local page_width = 1413
local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(index)
    self.uiElemsBinder.animRoot:Update(0)

    self.banner_idx = index or 1
    self.isOpen = true
    self:UpdateActivityBannerRes(self.banner_idx)
end

function M:OnRight()
    self:ChangeActivityBanner(true)
end

function M:OnLeft()
    self:ChangeActivityBanner()
end

--订阅事件
function M:OnInitEvent()
    csharp.EventHandlerComp.GetOrAdd(self.uiElemsBinder.scrollView).onBeginDrag = function(comp, eventData)
        drag_start_pos = eventData.position
    end
    csharp.EventHandlerComp.GetOrAdd(self.uiElemsBinder.scrollView).onEndDrag = function(comp, eventData)
        local delta_pos = eventData.position - drag_start_pos
        self:ChangeActivityBanner(delta_pos.x < 0)
    end

    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.left_switch_arrowObj,self.OnLeft);
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.right_switch_arrowObj,self.OnRight);
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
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
            preBanner:DOLocalMove(cache_vec3:Set(page_width, 0, 0), 1)
        else
            preBanner:DOLocalMove(cache_vec3:Set(-page_width, 0, 0), 1)
        end
    end

    if not self.isOpen then
        --动画移动
        curBanner:DOKill()
        if isLeft then
            curBanner.anchoredPosition = cache_vec2:Set(-page_width, 0)
        else
            curBanner.anchoredPosition = cache_vec2:Set(page_width, 0)
        end
        curBanner:DOLocalMove(cache_vec3:Set(0, 0, 0), 1)
    else
        for i, v in ipairs(self.uiElemsBinder.banner_imgs) do
            if i == self.banner_idx then
                v.anchoredPosition = cache_vec2:Set(0, 0)
            else
                v.anchoredPosition = cache_vec2:Set(page_width, 0)
            end
        end
        self.isOpen = false
    end

    self.uiElemsBinder.titleText.text = string.format(i18NStr.activity_2_5anniv_guidelines_013, banner_idx, #self.uiElemsBinder.banner_imgs)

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
