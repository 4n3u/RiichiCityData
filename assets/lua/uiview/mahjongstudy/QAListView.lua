--- 通用Banner组件
--- banner_click_callback 注册Banner点击事件
--- banner_swipe_callback 注册Banner Swipe事件
--- bannerWith Banner的宽度 
--- 模板：Template/BannerNodeTemp 
local M          = class()
local QAItem     = require "UIView/MahjongStudy/QAItem"
local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0,0,0)

function M:ctor(go,uiResLoaderCmptCache,bannerWith,bannerHeight,parent)
    self.go                      = go
    self.parent                  = parent
    self.uiResLoaderCmptCache    = uiResLoaderCmptCache
    self.elemsBinder             = CommonHelper.GetUIElemBinder(self.go)
    self.bannerWith              = bannerWith
    self.bannerHight             = bannerHeight
    self.datas                   = nil
    self.banner_count            = 0
    self.list_data               = {}
    self.banner_idx              = 1
    self.pre_bannder_pos_idx     = nil
    self.banner_click_callback   = nil
    self.banner_swipe_callback   = nil
    self.qa_ins                  = {}
    self.move_done               = true
    self.is_change_size          = false
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    elemsBinder.grid.cellSize = Vector2.New(self.bannerWith,self.bannerHight)
end

function M:SetResolution(width,height)
    local elemsBinder = self.elemsBinder
    self.bannerWith = width
    self.bannerHight = height
    local layout_banner = elemsBinder.layout_banner
    elemsBinder.grid.cellSize = Vector2.New(self.bannerWith,self.bannerHight)
    if self.move_done then
        self.is_change_size = false
        layout_banner.localPosition = cache_vec3:Set(-self.bannerWith, 0, 0)
    else
        self.is_change_size = true
    end
end

function M:InitQAIns()
    local elemsBinder = self.elemsBinder
    for k, go in pairs(elemsBinder.qa_items or {}) do
        local ins = QAItem.new(go,self.uiResLoaderCmptCache,self.parent)
        table.insert(self.qa_ins,ins)
    end
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder 
    local drag_start_pos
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
function M:UpdateListData( list_data ,refresh)
    local elemsBinder = self.elemsBinder
    self.list_data = list_data
    if list_data == nil then
        for _, go in ipairs(elemsBinder.qa_items) do
            go:SetActive(false)
        end
        return
    end
    for _, go in ipairs(elemsBinder.qa_items) do
        go:SetActive(true)
    end
    self.banner_count = #self.list_data
    if refresh then
        self:UpdateBannerRes(self.banner_idx)
    end
end

--不做
function M:SmoothScrollTo(idx,_forward)

    local forward = _forward
    if forward == nil then
        forward = false
        if idx >= self.banner_idx  then
            forward = true
        end
    end
    self.banner_idx = idx
    if self.banner_idx > #self.list_data then
        self.banner_idx = 1
    end
    self:UpdateBannerRes(self.banner_idx, not forward)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SwipeBanner(forward)
    if forward then
        self.banner_idx = self.banner_idx + 1
        if self.banner_idx > #self.list_data then
            self.banner_idx = 1
        end
    else
        self.banner_idx = self.banner_idx - 1
        if self.banner_idx < 1 then
            self.banner_idx = #self.list_data
        end
    end
    self:UpdateBannerRes(self.banner_idx, not forward)
end

function M:UpdateBannerRes(banner_idx, backoff)
    local elemsBinder = self.elemsBinder
    local cur_banner_data = self.list_data[banner_idx]
    if cur_banner_data == nil then
        return
    end
    self.banner_idx = banner_idx
    local layout_banner = elemsBinder.layout_banner

    if self.banner_count == 1 then
        self.qa_ins[2]:SetData(cur_banner_data)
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

        local pre_banner_data = self.list_data[pre_banner_idx] 
        local last_banner_data = self.list_data[last_banner_idx]

        self.qa_ins[1]:SetData(pre_banner_data)
        self.qa_ins[2]:SetData(cur_banner_data)
        self.qa_ins[3]:SetData(last_banner_data)
    end

    if self.pre_bannder_pos_idx ~= nil and self.banner_count > 1 then
        --动画移动
        layout_banner:DOKill()
        if backoff then
            layout_banner.anchoredPosition = cache_vec2:Set(-(self.bannerWith * 2), 0)
        else
            layout_banner.anchoredPosition = cache_vec2:Set(0, 0)
        end
        self.move_done = false
        layout_banner:DOLocalMove(cache_vec3:Set(-self.bannerWith, 0, 0), 0.4):OnComplete(function()
            self.move_done = true
            if self.is_change_size then
                layout_banner.localPosition = cache_vec3:Set(-self.bannerWith, 0, 0)
                self.is_change_size = false
            end
        end)
    else
        layout_banner.anchoredPosition = cache_vec2:Set(-self.bannerWith, 0)
    end

    self.pre_bannder_pos_idx = banner_idx
    if self.banner_swipe_callback then
        if not self.parent:IsPreview() then
            self.qa_ins[2]:SetShowed(true)
        end
        self.banner_swipe_callback(self.banner_idx,cur_banner_data,self.qa_ins[2])
    end
end


function M:OnChangeBanner()

    if self.banner_idx == nil then
        self.banner_idx = 1
    else
        self.banner_idx = self.banner_idx + 1
        if self.banner_idx > #self.list_data then
            self.banner_idx = 1
        end
    end
    self:UpdateBannerRes(self.banner_idx)
end

function M:OnClickBanner(go)
    if self.banner_idx == nil then
        return
    end 
    local banner_data = self.list_data[self.banner_idx]
    if self.banner_click_callback then
        self.banner_click_callback(self.banner_idx,banner_data)
    end
end


function M:GetBannerCount()
    return self.banner_count
end

function M:GetBannerIdx()
    return self.banner_idx
end

function M:Destroy()

end


function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder 
end

return M