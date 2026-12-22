
local BannerCmp = require "UIView/Common/BannerCmp"
local M         = class(BannerCmp)

local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0,0,0)


local point_configs = {
    [7] = {orgin = 10000,to = 648}
}

local activity_txt_color = {
    [111] = Color.New(83 / 255, 186 / 255, 238 / 255),
    [222] = Color.New(83 / 255, 186 / 255, 238 / 255),
    [36002] = Color.New(1, 224 / 255, 157 / 255),
}

local activityTxtDefaultColor = Color.New(1,1,1,1)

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
    local point_config = point_configs[7]
    local cfg_item_here = self.banner_list[banner_idx]
    if cfg_item_here == nil then
        return
    end
    self.banner_idx = banner_idx

    if self.banner_count == 1 then
        if cfg_item_here.type == 4 then
            self.banner_eles[2].pointNode:SetActive(true)
            self.banner_eles[2].pointNum.text = string.format(i18NStr.WELFARE_POINT_FORMAT,point_config.orgin, point_config.to)
        else
            self.banner_eles[2].pointNode:SetActive(false)
        end
        self.banner_eles[2].bannerIcon.sprite = LocalizationUtil.LoadSingleLanSprite(cfg_item_here.banner, self.srcFolder, self.uiResLoaderCmptCache,false,self.banner_eles[2].bannerIcon)
        layout_banner.anchoredPosition = cache_vec2:Set(-self.bannerWith, 0)
        self:UpdateSpecialBanner(2,cfg_item_here)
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
        if cfg_item.type == 4 then
            self.banner_eles[1].pointNode:SetActive(true)
            self.banner_eles[1].pointNum.text = string.format(i18NStr.WELFARE_POINT_FORMAT,point_config.orgin, point_config.to)
        else
            self.banner_eles[1].pointNode:SetActive(false)
        end
        self.banner_eles[1].bannerIcon.sprite = LocalizationUtil.LoadSingleLanSprite(cfg_item.banner, self.srcFolder, self.uiResLoaderCmptCache,false,self.banner_eles[1].bannerIcon)
        self:UpdateSpecialBanner(1,cfg_item)
        
        if cfg_item_here.type == 4 then
            self.banner_eles[2].pointNode:SetActive(true)
            self.banner_eles[2].pointNum.text = string.format(i18NStr.WELFARE_POINT_FORMAT,point_config.orgin, point_config.to)
        else
            self.banner_eles[2].pointNode:SetActive(false)
        end
        self.banner_eles[2].bannerIcon.sprite = LocalizationUtil.LoadSingleLanSprite(cfg_item_here.banner, self.srcFolder, self.uiResLoaderCmptCache,false,self.banner_eles[2].bannerIcon)
        self:UpdateSpecialBanner(2,cfg_item_here)
        
        cfg_item = self.banner_list[last_banner_idx]
        if cfg_item.type == 4 then
            self.banner_eles[3].pointNode:SetActive(true)
            self.banner_eles[3].pointNum.text = string.format(i18NStr.WELFARE_POINT_FORMAT,point_config.orgin, point_config.to)
        else
            self.banner_eles[3].pointNode:SetActive(false)
        end
        self.banner_eles[3].bannerIcon.sprite = LocalizationUtil.LoadSingleLanSprite(cfg_item.banner, self.srcFolder, self.uiResLoaderCmptCache,false,self.banner_eles[3].bannerIcon)
        self:UpdateSpecialBanner(3,cfg_item)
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


--特殊Banner处理
function M:UpdateSpecialBanner(index, data)
    local ele = self.banner_eles[index]
    --活动时间设置
    if data.startTime and data.endTime and data.activityId ~= 105001 and data.activityId ~= 162001 then
        local color = activity_txt_color[data.activityId] or activityTxtDefaultColor
        local str = "<#"..data.startTime.."#4#>    <#"..data.endTime.."#2#>"
        ele.timeText.text = DateUtil.TransLocalTimeByStr(str)
        ele.timeText.color = color
    else
        ele.timeText.text = ""
    end
    --月卡Banner显示前往按钮
    if data.id == 200000 then
        ele.buyMonthTxt.text = self.parent.BuyMonthTxt
        ele.buyMonthObj:SetActive(true)
    else
        ele.buyMonthObj:SetActive(false)
    end
end

return M