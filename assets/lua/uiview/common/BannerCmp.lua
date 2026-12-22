--- 通用Banner组件
--- banner_click_callback 注册Banner点击事件
--- banner_swipe_callback 注册Banner Swipe事件
--- srcFolder Banner资源所在目录
--- bannerWith Banner的宽度 
--- 模板：Template/BannerNodeTemp 
--- 喂数据：UpdateBannerList

local TimerTable = require "Common/TimerTable"
local M          = class()
local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0,0,0)

function M:ctor(go,uiResLoaderCmptCache,srcFolder,bannerWith,parent)
    self.go                      = go
    self.parent                  = parent
    self.uiResLoaderCmptCache    = uiResLoaderCmptCache
    self.elemsBinder             = CommonHelper.GetUIElemBinder(self.go)
    self.srcFolder               = srcFolder
    self.bannerWith              = bannerWith
    self.datas                   = nil
    self.banner_count            = 0
    self.banner_list             = {}
    self.banner_dots             = {}
    self.banner_idx              = 1
    self.pre_bannder_pos_idx     = nil
    self.banner_click_callback   = nil
    self.banner_swipe_callback   = nil
    self.timerTable              = nil
    self.change_banner_timer     = nil
    self.last_change_banner_time = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    self.timerTable = TimerTable.new()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder 
    local drag_start_pos
    csharp.EventHandlerComp.GetOrAdd(elemsBinder.bannerBtn).onBeginDrag = function(comp, eventData)
        drag_start_pos = eventData.position
    end
    csharp.EventHandlerComp.GetOrAdd(elemsBinder.bannerBtn).onEndDrag = function(comp, eventData)
        local delta_pos = eventData.position - drag_start_pos
        if self.banner_count > 1 then
            self:OnSwipeBanner(delta_pos.x < 0)
        end
        SoundManager.Play(EnumDefine.SoundName.TabSwitch, SoundType.UI)
    end
    csharp.EventHandlerComp.GetOrAdd(elemsBinder.bannerBtn).onPointerUp = function(comp, eventData)
        if not eventData.dragging then
            if self.banner_count > 1 then
                self:OnClickBanner()
            end
            SoundManager.Play(EnumDefine.SoundName.BtnClick, SoundType.UI)
        end
    end
end

--绑定点击事件
function M:BindClickCallBack(banner_click_callback)
    self.banner_click_callback = banner_click_callback
end

--绑定swipe事件
function M:BindSwipeCallBack(banner_swipe_callback)
    self.banner_swipe_callback = banner_swipe_callback
end

--更新Banner
function M:UpdateBannerList( banner_list )
    local pre_banners = nil
    local elemsBinder = self.elemsBinder
    if self.change_banner_timer ~= nil then
        self.change_banner_timer:Stop()
        self.change_banner_timer = nil
    end
    if self.banner_list ~= nil then
        pre_banners = self.banner_list
    end
    self.banner_list = banner_list
    if banner_list == nil then
        for _, img in ipairs(elemsBinder.banner_imgs) do
            img.gameObject:SetActive(false)
        end
        UIHelper.HideLeftObj(elemsBinder.banner_dot_root, 0)
        return
    end
    for _, img in ipairs(elemsBinder.banner_imgs) do
        img.gameObject:SetActive(true)
    end

    if pre_banners ~= nil then
        if #pre_banners == #self.banner_list then
            local is_change = false
            for i = 1, #pre_banners do
                if pre_banners[i].activityType ~= self.banner_list[i].activityType then
                    is_change = true
                    break
                end
            end
            if not is_change then
                if #self.banner_list > 0 then
                    if self.banner_count > 1 then
                        self.change_banner_timer = self.timerTable:Append(self.OnChangeBanner, 2.5, -1, self, true)
                    end
                end
                return
            end
        end
    end
    self.banner_count = #self.banner_list
    if #self.banner_list > 0 then
        if self.banner_count > 1 then
            self.change_banner_timer = self.timerTable:Append(self.OnChangeBanner, 4, -1, self, true)
        end
        self.banner_idx = 1
    end
    local banner_dots = {}
    local len = #self.banner_list
    if len > 0 then
        for i = 1, len do
            local go = UIHelper.GetChildObj(elemsBinder.layout_dot_root, elemsBinder.dot, i)
            banner_dots[i] = CommonHelper.GetUIElemBinder(go)
        end
    end
    self.banner_dots = banner_dots
    if len == 1 then
        len = 0
    end
    UIHelper.HideLeftObj(elemsBinder.layout_dot_root, len)
    self:UpdateBannerRes(self.banner_idx)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:OnSwipeBanner(forward)
    if forward then
        self.banner_idx = self.banner_idx + 1
        if self.banner_idx > #self.banner_list then
            self.banner_idx = 1
        end
    else
        self.banner_idx = self.banner_idx - 1
        if self.banner_idx < 1 then
            self.banner_idx = #self.banner_list
        end
    end
    self:UpdateBannerRes(self.banner_idx, not forward)
    self.last_change_banner_time = Time.realtimeSinceStartup
end

function M:UpdateBannerRes(banner_idx, backoff)

    local elemsBinder = self.elemsBinder
    local cur_banner_data = self.banner_list[banner_idx]
    if cur_banner_data == nil then
        return
    end

    self.banner_idx = banner_idx
    
    local banner_imgs = elemsBinder.banner_imgs
    local layout_banner = elemsBinder.layout_banner

    if self.banner_count == 1 then
        banner_imgs[2].sprite = LocalizationUtil.LoadSingleLanSprite(cur_banner_data.banner, self.srcFolder, self.uiResLoaderCmptCache,false,banner_imgs[2])
        --banner_imgs[2].sprite = LocalizationUtil.GetLanSprite(cur_banner_data.banner, self.srcFolder, self.uiResLoaderCmptCache)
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
        local pre_banner_data = self.banner_list[pre_banner_idx] 
        local last_banner_data = self.banner_list[last_banner_idx]
        banner_imgs[1].sprite = LocalizationUtil.LoadSingleLanSprite(pre_banner_data.banner, self.srcFolder, self.uiResLoaderCmptCache,false,banner_imgs[1])
        banner_imgs[2].sprite = LocalizationUtil.LoadSingleLanSprite(cur_banner_data.banner, self.srcFolder, self.uiResLoaderCmptCache,false,banner_imgs[2])
        banner_imgs[3].sprite = LocalizationUtil.LoadSingleLanSprite(last_banner_data.banner,self.srcFolder, self.uiResLoaderCmptCache,false,banner_imgs[3])
    end
    if self.pre_bannder_pos_idx ~= nil and self.banner_count > 1 then
        --动画移动
        layout_banner:DOKill()
        if backoff then
            layout_banner.anchoredPosition = cache_vec2:Set(-(self.bannerWith * 2), 0)
        else
            layout_banner.anchoredPosition = cache_vec2:Set(0, 0)
        end
        layout_banner:DOLocalMove(cache_vec3:Set(-self.bannerWith, 0, 0), 1)
    else
        layout_banner.anchoredPosition = cache_vec2:Set(-self.bannerWith, 0)
    end
    --banner下的圆点
    local banner_dots = self.banner_dots
    for _, binder in ipairs(banner_dots) do
        binder.solid:SetActive(_ == banner_idx)
    end
    self.pre_bannder_pos_idx = banner_idx
    if self.banner_swipe_callback then
        self.banner_swipe_callback(self.banner_idx,cur_banner_data)
    end
end


function M:OnChangeBanner()
    if self.last_change_banner_time == nil then
        self.last_change_banner_time = Time.realtimeSinceStartup
    else
        --防止退后台后过度刷新
        if Time.realtimeSinceStartup - self.last_change_banner_time  < 2 then
            return
        end
        self.last_change_banner_time = Time.realtimeSinceStartup
    end

    if self.banner_idx == nil then
        self.banner_idx = 1
    else
        self.banner_idx = self.banner_idx + 1
        if self.banner_idx > #self.banner_list then
            self.banner_idx = 1
        end
    end
    self:UpdateBannerRes(self.banner_idx)
end

function M:OnClickBanner(go)
    if self.banner_idx == nil then
        return
    end 
    local banner_data = self.banner_list[self.banner_idx]
    if self.banner_click_callback then
        self.banner_click_callback(self.banner_idx,banner_data)
    end
end

function M:RefreshLastChangeTime(last_change_banner_time)
    self.last_change_banner_time = Time.realtimeSinceStartup
end

function M:GetBannerCount()
    return self.banner_count
end

function M:GetBannerIdx()
    return self.banner_idx
end

function M:Destroy()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.change_banner_timer then
        self.change_banner_timer:Stop()
        self.change_banner_timer = nil
    end
end


function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder 
end

return M