
local BannerCmp = require "UIView/Common/BannerCmp"
local M         = class(BannerCmp)

local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0,0,0)


function M:Init()
    self.super.Init(self)
    local elemsBinder = self.elemsBinder
    self.banner_eles ={}
    for k,v in pairs(elemsBinder.banner_gos or {}) do
        self.banner_eles[k] = CommonHelper.GetUIElemBinder(v)
    end
    self.isFirstShow = true
end

function M:UpdateBannerRes(banner_idx, backoff)

    local elemsBinder = self.elemsBinder
    local layout_banner = elemsBinder.layout_banner
    local cfg_item_here = self.banner_list[banner_idx]
    if cfg_item_here == nil then
        return
    end
    self.banner_idx = banner_idx

    if self.banner_count == 1 then
        self.banner_eles[2].bannerIcon.sprite = LocalizationUtil.GetLanSprite(cfg_item_here.banner, self.srcFolder, self.uiResLoaderCmptCache)
        layout_banner.anchoredPosition = cache_vec2:Set(-self.bannerWith, 0)
    else
        local pre_banner_idx
        local last_banner_idx
        if self.banner_count == 2 then
            if banner_idx == 1 then
                pre_banner_idx = 2
                last_banner_idx = 2
            else
                pre_banner_idx = 1
                last_banner_idx = 1
            end
        else
            last_banner_idx = banner_idx + 1
            if last_banner_idx > self.banner_count then
                last_banner_idx = 1
            end
            pre_banner_idx = banner_idx - 1
            if pre_banner_idx < 1 then
                pre_banner_idx = self.banner_count
            end
        end
        local cfg_item = self.banner_list[pre_banner_idx]
        self.banner_eles[1].bannerIcon.sprite = LocalizationUtil.GetLanSprite(cfg_item.banner, self.srcFolder, self.uiResLoaderCmptCache)
        self.banner_eles[2].bannerIcon.sprite = LocalizationUtil.GetLanSprite(cfg_item_here.banner, self.srcFolder, self.uiResLoaderCmptCache)
        cfg_item = self.banner_list[last_banner_idx]
        self.banner_eles[3].bannerIcon.sprite = LocalizationUtil.GetLanSprite(cfg_item.banner, self.srcFolder, self.uiResLoaderCmptCache)
    end

    if self.pre_bannder_pos_idx ~= nil and self.banner_count > 1 and not self.isFirstShow then
        --动画移动
        layout_banner:DOKill()
        if backoff then
            layout_banner.anchoredPosition = cache_vec2:Set(-self.bannerWith * 2, 0)
        else
            layout_banner.anchoredPosition = cache_vec2:Set(0, 0)
        end
        local ac1 =  layout_banner:DOLocalMove(cache_vec3:Set(-self.bannerWith, 0, 0), 0.6)
        ac1:SetEase(csharp.Ease.InSine)
    else
        layout_banner.anchoredPosition = cache_vec2:Set(-self.bannerWith, 0)
    end

    --banner下的圆点
    local banner_dots = self.banner_dots
    for _, binder in ipairs(banner_dots) do
        binder.solid:SetActive(_ == banner_idx)
    end

    self.isFirstShow = false
    self.pre_bannder_pos_idx = banner_idx
    
    if self.banner_swipe_callback then
        self.banner_swipe_callback(self.banner_idx,cfg_item_here)
    end
end


return M