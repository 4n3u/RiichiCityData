--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 周报主界面子页面基类，显示和翻页布局由容器管理。
]]
local M = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.reportWeeklyModel    = parent.reportWeeklyModel
    self.elemsBinder          = CommonHelper.GetUIElemBinder(go)
    self.page_id              = go.name
    self.is_selected          = false
    self.is_destroyed         = false
    self.animated_charts      = {}
    self:Init()
end

function M:RegisterAnimatedChart(chart)
    table.insert(self.animated_charts,chart)
    chart:SetAnimationActive(false)
end

function M:Init()
end

function M:OnInitEvent()
end

--由容器统一调用，子页面重写OnInitEvent时也能保留通用说明按钮。
function M:InitTipEvents()
    for key,go in pairs(self.elemsBinder) do
        if string.match(key,"^tipBtn%d*$") and not FunctionUtil.IsNil(go) then
            UITools.AddSelfClickHandle(self,go,self.OnClickTipBtn,key)
        end
    end
end

function M:OnClickTipBtn(go,tip_key)
    if self.is_destroyed or not self.is_selected or not self.parent.is_show then
        return
    end
    UIHelper.ShowView(UIViewDef.LeftDirectTips,self:GetTipContent(tip_key),go.transform.position)
end

function M:GetTipContent(tip_key)
    return "这里是说明内容，具体文案待补充。"
end

function M:OnUnInitEvent()
    UITools.RemoveSelfClickHandle(self)
    Event.RemoveSelfListener(self)
end

--相邻页保留渲染以供拖动预览，只有当前页执行选中状态的业务逻辑。
function M:SetSelected(flag)
    if self.is_destroyed or self.is_selected == flag then
        return
    end
    self.is_selected = flag
    if flag then
        self:OnShow()
    else
        self:OnHide()
    end
    for _,chart in ipairs(self.animated_charts) do
        chart:SetAnimationActive(flag,self.keep_chart_pose)
    end
end

function M:OnShow()
end

function M:OnHide()
end

function M:UpdateLanguage()
end

function M:Close()
    if self.is_destroyed then
        return
    end
    self:SetSelected(false)
    self:OnClose()
    for _,chart in ipairs(self.animated_charts) do
        chart:ResetAnimation()
    end
end

function M:OnClose()
end

function M:Destroy()
    if self.is_destroyed then
        return
    end
    self:SetSelected(false)
    self.is_destroyed = true
    self:OnUnInitEvent()
    self:OnDestroy()
    self.animated_charts = nil
    self.go = nil
    self.parent = nil
    self.elemsBinder = nil
    self.reportWeeklyModel = nil
    self.uiResLoaderCmptCache = nil
end

function M:OnDestroy()
end

return M
