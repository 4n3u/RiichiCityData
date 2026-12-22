local M = class()


local get_time_step = function(nTime)
    local d, h, m, s
    d = math.floor(nTime / 3600 / 24)
    nTime = nTime - 3600 * 24 * d
    h = math.floor(nTime / 3600)
    nTime = nTime - 3600 * h
    m = math.floor(nTime / 60)
    s = nTime - 60 * m
    return d,h,m,s
end

--instane:演员

function M:ctor(go,cfg,uiResLoaderCmptCache,idx,parent)
    self.go = go
    self.parent = parent
    self.cfg = cfg
    self.is_select = false
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.idx = idx
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.selectBinder = CommonHelper.GetUIElemBinder(self.elemsBinder.select)
    self.normalBinder = CommonHelper.GetUIElemBinder(self.elemsBinder.normal)
    self.timerTable = nil
    self.left_time = nil
    self:InitEvent()
    self:Init()
end

function M:InitEvent()
    
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil then
        return
    end
    UITools.AddSelfClickHandle(self,elemsBinder.go,self.OnClickSelect) 
end

function M:GetIdx()
    return self.idx
end

function M:SetLeftTime(left_time)
    self.left_time = left_time
end

function M:GetLeftTime()
    return self.left_time
end

function M:ReduceLeftTime()
    if self.left_time == nil then
        return
    end
     self.left_time = self.left_time - 1
     return self.left_time <= 0
end

function M:GetCfg()

    return self.cfg
end

function M:Init()
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil then
        return
    end
    elemsBinder.select:SetActive(false)
    elemsBinder.normal:SetActive(true)
    self:InitTabs()
end

function M:InitTabs()
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil then
        return
    end
    LocalizationUtil.UpdateFont(self.go,self.elemsBinder)
    local cfg = self.cfg
    local select_ele = self.selectBinder
    local normal_ele = self.normalBinder

    if cfg.pool_type == EnumDefine.CardPoolType.MoPool and LocalizationUtil.GetLanguage() == LanguageType.English then
        select_ele.tabName.text = string.format("<size=30>%s</size>",i18NStr[cfg.name])
        normal_ele.tabName.text = string.format("<size=25>%s</size>",i18NStr[cfg.name])
    else
        select_ele.tabName.text = i18NStr[cfg.name]
        normal_ele.tabName.text = i18NStr[cfg.name]
    end

    local selectLimitBg = select_ele.limitBg or select_ele.limitBgdown
    local normalLimitBg = normal_ele.limitBg or normal_ele.limitBgdown
    if cfg.limit_name == "" then
        if selectLimitBg then
            selectLimitBg:SetActive(false)
        end
        if normalLimitBg then
            normalLimitBg:SetActive(false)
        end
        if select_ele.limitWay then
            select_ele.limitWay.text = ""
        end
        if normal_ele.limitWay then
            normal_ele.limitWay.text = ""
        end
    else
        if selectLimitBg then
            selectLimitBg:SetActive(true)
        end
        if normalLimitBg then
            normalLimitBg:SetActive(true)
        end
        if select_ele.limitWay then
            select_ele.limitWay.text = i18NStr[cfg.limit_name]
        end
        if normal_ele.limitWay then
            normal_ele.limitWay.text = i18NStr[cfg.limit_name]
        end
    end

    if cfg.pool_type == EnumDefine.CardPoolType.NewbePool then
        local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
        if shopModel:IsNewPoolDrawed() then
            elemsBinder.normalImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawNewPool", "card_xinshou_btn_weixuanzhong2")
            elemsBinder.selectImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawNewPool", "card_xinshou_btn_xuanzhong2")
        else
            elemsBinder.normalImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawNewPool", "card_xinshou_btn_weixuanzhong1")
            elemsBinder.selectImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawNewPool", "card_xinshou_btn_xuanzhong1")
        end
        elemsBinder.normalImg:SetNativeSize()
        elemsBinder.selectImg:SetNativeSize()
        self.parent.parent:CheckNewPoolDrawRed()
    end
end

function M:RefreshLessTimeShow()
    local select_ele = self.selectBinder
    local normal_ele = self.normalBinder
    if self.left_time == nil then
        if normal_ele.timeBg and normal_ele.timeBg.activeSelf == true then
            normal_ele.timeBg:SetActive(false)
        end
        if select_ele.timeBg and select_ele.timeBg.activeSelf == true  then
            select_ele.timeBg:SetActive(false)
        end
        return
    end

    local d,h,m = get_time_step(self.left_time)
    local time_str = ""
    if d > 0  then
        --显示天数 
        time_str = string.format(i18NStr.SHOP_LESS_TIME_1,d,h,m)
    else
        --显示小时
        if m > 0 then
            time_str = string.format(i18NStr.SHOP_LESS_TIME_2,h,m)
        else
            --不足一分钟
            time_str = string.format(i18NStr.SHOP_LESS_TIME_2,h,1)
        end
    end
    normal_ele.limitTime.text = time_str
    select_ele.limitTime.text = time_str

    if self.cfg.pool_type == EnumDefine.CardPoolType.NewbePool then
        local root = self.parent.parent.uiElemsBinder.newPoolRoot
        if root then
            local root_ele = CommonHelper.GetUIElemBinder(root)
            root_ele.timeShowNum.text = time_str
        end
    end
    if normal_ele.timeBg and normal_ele.timeBg.activeSelf == false then
        normal_ele.timeBg:SetActive(true)
    end
    if select_ele.timeBg  and select_ele.timeBg.activeSelf == false then
        select_ele.timeBg:SetActive(true)
    end

end

function M:OnClickSelect()
    self.parent:SetSelect(self.cfg.pool_type)
end

function M:SetSelect(flag)
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil then
        return
    end
    elemsBinder.normal:SetActive(not flag)
    elemsBinder.select:SetActive(flag)
    self.is_select = flag
end

function M:Destroy()
    csharp.GameObject.Destroy(self.go)
end

function M:UpdateLanguage()
    self:InitTabs()
end

function M:CleanCacheKey()
    local cfg = self.cfg
    if cfg then
        if cfg.enter_replay == 1 then
            if cfg.cache_key then
                csharp.PlayerPrefs.SetInt(cfg.cache_key,0) 
            end
        end
    end
end

function M:GetAtlasNames()
    if self.cfg == nil then
        return
    end
    local tab_sprite = self.cfg.tab_sprite
    local names = {}
    for part in tab_sprite:gmatch("[^/]+") do
        table.insert(names,part)
    end
    if #names >= 2 then
        return names[1],names[2]
    else
        return "DrawNew",tab_sprite
    end
end



return M