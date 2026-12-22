
local M = class()
local TimerTable = require "Common/TimerTable"
local ColorSelect = Color.New(58 / 255, 191 / 255, 230 / 255, 1)
local ColorNormal = Color.New(45 / 255, 107 / 255, 152 / 255, 1)

function M:ctor(go,uiResLoaderCmptCache,parent,player_count,is_tw)
    self.go                   = go
    self.player_count         = player_count
    self.is_tw                = is_tw
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.isExpand             = false
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.cache_gos            = {}
    self.binder_list          = {}
    self.select_idx           = 0
    self.nav_callback         = nil
    self.context              = nil
    self.nav_list             = nil
    self.goTmp                = nil
    self.container            = nil
    self.timerTable           = nil
    self.delay_timer          = nil
    self:Init()
    self:InitEvent()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.goTmp = elemsBinder.navItem
    self.container = elemsBinder.expandBgRtf
    self.timerTable = TimerTable.new()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickNavGo)
end

function M:SetNavCallBack(context,cb)
    self.nav_callback = cb
    self.context = context
end

function M:SetNavItemActiveByIdx(idx,flag)
    local binder = self.binder_list[idx]
    if binder then
        binder.go:SetActive(flag)
    end
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:OnClickNavGo()
    local elemsBinder = self.elemsBinder
    Event.Brocast(InternalEvt.club_nav_expand)
    self.isExpand = not self.isExpand
    elemsBinder.expandBg:SetActive(self.isExpand)
end

function M:SetNavs(list,default_select_idx,callback)
    
    for k,go in pairs(self.cache_gos or {}) do
        go:SetActive(false)
    end
    self.binder_list = {}
    self.nav_list = list
    for k,v in pairs(list or {}) do
        local go = self.cache_gos[k]
        if go == nil then
            go = FunctionUtil.newObject(self.goTmp,  self.container)
            self.cache_gos[k] = go
        end
        go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.name.text = v.name
        table.insert(self.binder_list,ele)
        UITools.AddSelfClickHandleSafe(self, go, self.OnClickNavItem,k)
        if ele.icon then
            if v.val == 0 then
                ele.icon.gameObject:SetActive(false)
            else
                ele.icon.gameObject:SetActive(true)
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadRankedIcon(v.val, self.player_count,self.is_tw)
            end
        end
  
    end
    self:SetSelect(default_select_idx or 1,callback)
end

function M:OnClickNavItem(go,idx)
    self:SetSelect(idx,true)
    self:Fold()
end

function M:GetSelectIdx()
    return self.select_idx
end

function M:GetSelectVal()
    return self.nav_list[self.select_idx].val
end

function M:SetSelect(idx,callback)
    self.select_idx = idx
    for k, ele in ipairs(self.binder_list or {}) do
        if k == self.select_idx then
            ele.name.color = ColorSelect
        else
            ele.name.color = ColorNormal
        end
    end

    local val = self.nav_list[idx]
    local elemsBinder = self.elemsBinder
    elemsBinder.curName.text = val.name
    if elemsBinder.icon then
        if val.val == 0 then
            elemsBinder.icon.gameObject:SetActive(false)
        else
            elemsBinder.icon.gameObject:SetActive(true)
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadRankedIcon(val.val, self.player_count,self.is_tw)
        end
    end

    if callback then
        if self.nav_callback then
            self.nav_callback(self.context,idx,val.val)
        end
    end
end

function M:SetSelectByVal(val,callback)    
    for k,v in ipairs(self.nav_list or {}) do
        if v.val == val then
            self:SetSelect(k,callback)
            break
        end
    end
end

function M:IsExpand()
    return self.isExpand
end

function M:Fold()
    local elemsBinder = self.elemsBinder
    elemsBinder.expandBg:SetActive(false)
    self.isExpand = false
end

function M:DelayFold()

    self:StopDelayTimer()
    self.delay_timer = self.timerTable:Append(function ()
        self:Fold()
    end,0.25,1)
end

function M:StopDelayTimer()
    if self.delay_timer then
        self.delay_timer:Stop()
        self.delay_timer = nil
    end
end

function M:Destroy()

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

return M