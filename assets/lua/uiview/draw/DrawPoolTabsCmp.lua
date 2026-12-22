local M = class()
local PoolTabCmp = require "UIView/Draw/PoolTabCmp"
local TimerTable = require "Common/TimerTable"

--instane:卡池tabs

function M:ctor(go,uiResLoaderCmptCache,prefabLoader,parent)
    self.go = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.prefabLoader = prefabLoader
    self.parent = parent
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.cfgs = nil
    self.tabs = {}
    self.net_list = {}
    self.cur_select_type = nil
    self.timerTable = TimerTable.new()
    self.count_down_timer = nil
end

function M:InitTabs(pool_list)
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil or pool_list == nil or #pool_list == 0 then
        return
    end
    local tabContainer = elemsBinder.tabContainer
    if tabContainer == nil then
        return
    end
    self:StopTimer()
    for k,v in pairs(self.tabs or {}) do
        local cfg = v:GetCfg()
        if cfg.pool_type == EnumDefine.CardPoolType.NewbePool then
            v.go:SetActive(false)
        else
            v:Destroy()
        end
    end
    self.net_list = pool_list or {}
    self.tabs = {}
    local all_cfg =  Configuration.draw_pool_config
    local cfg_list = {}
    local leftTimes = {}
    for k,v in pairs(pool_list or {}) do
        if all_cfg[v.pool] then
            table.insert(cfg_list,all_cfg[v.pool])
            --哪些是需要倒计时的
            if v.pool ~= EnumDefine.CardPoolType.CommonGril
                    and v.pool ~= EnumDefine.CardPoolType.CommonMale
                and (v.pool ~= EnumDefine.CardPoolType.optionPool or v.isStart)--自选卡池开始后才需要倒计时
            then
                if v.pool == EnumDefine.CardPoolType.NewbePool then
                    if not self.shopModel:IsNewPoolDrawed() then
                    else
                        leftTimes[v.pool] = v.leftTime
                    end
                else
                    leftTimes[v.pool] = v.leftTime
                end
            end
        end
    end
    self.cfgs = cfg_list
    for _,v in pairs(cfg_list or {}) do
        if v.pool_type == EnumDefine.CardPoolType.NewbePool then
            local tab_go = self.parent.uiElemsBinder.subTabNewPool
            tab_go:SetActive(true)
            tab_go.transform.parent = elemsBinder.tabContainer
            local ins = PoolTabCmp.new(tab_go,v,self.uiResLoaderCmptCache,_,self)
            ins:SetLeftTime(leftTimes[v.pool_type])
            ins:RefreshLessTimeShow()
            self.tabs[v.pool_type] = ins
        else
            local tab_pf = self.prefabLoader:Load(EResType.CardPools,v.tab)
            local tab_go = FunctionUtil.newObject(tab_pf,elemsBinder.tabContainer)
            local ins = PoolTabCmp.new(tab_go,v,self.uiResLoaderCmptCache,_,self)
            ins:SetLeftTime(leftTimes[v.pool_type])
            ins:RefreshLessTimeShow()
            self.tabs[v.pool_type] = ins
        end
    end

    self.count_down_timer = self.timerTable:Append(function ()
        local to_refresh = false
        for k,v in pairs(self.tabs or {}) do
            local is_end = v:ReduceLeftTime()
            if is_end then
                --//有个卡池结束了,且是当前选中的
                local cfg = v:GetCfg()
                if self.cur_select_type == cfg.pool_type then
                    CommonHelper.ShowTips(i18NStr.DRAW_ANN_END)
                    self.parent:CloseCurPoolPanel(cfg.pool_type)
                else
                    to_refresh = true
                end
            else
                v:RefreshLessTimeShow()
            end
        end
        --请求刷新
        if to_refresh then
            self.shopModel:getDraw()
        end
    end,1,-1)
end

function M:StopTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function  M:SetSelectByType()

end

function M:SetSelect(pool_type,fouce,scroll)
    if self.cur_select_type == pool_type and not fouce then
        return
    end

    if self.cur_select_type then
        local pre_ins = self.tabs[self.cur_select_type]
        if pre_ins then
            pre_ins:SetSelect(false)
        end
    end

    local ins = self.tabs[pool_type]
    if ins == nil then
        return
    end
    ins:SetSelect(true)
    self.cur_select_type = pool_type
    local cfg = ins:GetCfg()
    self.parent:OnPoolTabChange(pool_type,cfg)
    local folder,tb_name = ins:GetAtlasNames()
    self.elemsBinder.leftBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(folder, tb_name)
    --默認帶滾動
    if scroll == nil or scroll then
        local cur_select_idx = ins:GetIdx()
        local cut_num = cur_select_idx >= (#self.net_list / 2) and 0 or  1
        self.elemsBinder.scrollView.verticalNormalizedPosition = 1 - (cur_select_idx - cut_num) / #self.net_list
    end
end

function M:GetCurSelectPoolType()
    return self.cur_select_type
end

function M:GetCurSelectPoolCfg()

    if self.cur_select_type then        
        local tab = self.tabs[self.cur_select_type]
        if tab then
            return tab:GetCfg()
        end
    end
    return nil
end

function M:ScrollTo()

end

function M:CleanCacheKey()
    for k,v in pairs(self.tabs or {} ) do
        v:CleanCacheKey()
    end
end


function M:Destroy()
    self:StopTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:UpdateLanguage()

    for k,v in pairs(self.tabs or {}) do
        v:UpdateLanguage()
    end
end

return M