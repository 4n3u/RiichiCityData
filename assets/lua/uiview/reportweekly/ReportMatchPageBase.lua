-- 周报详情子页面基类，节点由对应的详情容器持有。
local Config = require "UIView/ReportWeekly/ReportMatchDetailConfig"
local M = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.reportWeeklyModel    = parent.reportWeeklyModel
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.player_count         = parent.select_player or 4
    self.is_active            = false
    self.is_destroyed         = false
    self.animated_charts      = {}
    self.go:SetActive(false)
    self:Init()
end

function M:Init()
end

function M:RegisterAnimatedChart(chart)
    table.insert(self.animated_charts,chart)
    chart:SetAnimationActive(false)
end

function M:OnInitEvent()
    for key,go in pairs(self.elemsBinder) do
        if string.match(key,"^tipBtn%d*$") then
            UITools.AddSelfClickHandle(self, go, self.OnClickTipBtn,key)
        end
    end
end

function M:OnUnInitEvent()
    UITools.RemoveSelfClickHandle(self)
    Event.RemoveSelfListener(self)
end

function M:OnClickTipBtn(go,tip_key)
    if self.is_destroyed or not self.is_active or not self.parent.is_show or not self.parent.has_data then
        return
    end
    UIHelper.ShowView(UIViewDef.LeftDirectTips, self:GetTipContent(tip_key), go.transform.position)
end

--临时说明文案，各页面后续可按tip_key替换对应说明。
function M:GetTipContent(tip_key)
    return i18NStr[Config.Tips[self.go.name][tip_key]]
end

function M:GetData()
    return self.parent.has_data and self.reportWeeklyModel:GetMatchDetailData(self.player_count) or nil
end

function M:InitItems(items)
    local eles = {}
    for idx,go in ipairs(items) do
        eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    return eles
end

function M:RefreshItems(eles,fields,data)
    local lan = LocalizationUtil.GetLanguage()
    local font_size = lan == LanguageType.English and 24 or 30
    for idx,ele in ipairs(eles) do
        local field = fields[idx]
        ele.go:SetActive(data ~= nil and field ~= nil)
        ele.name.text = field and i18NStr[field.key] or ""
        ele.name.fontSize = font_size
        local value = data and field and string.format(field.format,data[field.field]) or ""
        if data and field and field.unitKey then
            value = string.format(i18NStr[field.unitKey],value)
        end
        ele.value.text = value
        ele.value.fontSize = font_size
    end
end

function M:RefreshPie(chart,eles,fields,data,center,percent_fields,colors)
    local values = {}
    self:RefreshItems(eles,fields,data)
    local lan = LocalizationUtil.GetLanguage()
    local font_size = lan == LanguageType.English and 24 or 30
    for idx,field in ipairs(fields) do
        values[idx] = {id = idx,value = data and data[percent_fields and percent_fields[idx] or field.field] or 0,
            color = (colors or Config.ResultColors)[idx]}
        if percent_fields then
            eles[idx].percent.text = data and string.format("%.2f%%",values[idx].value) or ""
            eles[idx].percent.fontSize = font_size
        end
    end
    chart:SetEmptyTips(i18NStr.weekly_report_active_no_data)
    chart:SetData(values)
    local text = chart.elemsBinder.contentTxt
    text.text = center or ""
    text.gameObject:SetActive(chart:GetTotalValue() > 0 and text.text ~= "")
end

function M:RefreshData()
end

function M:SetActive(flag)
    if self.is_destroyed or FunctionUtil.IsNil(self.go) then
        return false
    end
    if self.is_active == flag then
        return true
    end
    self.is_active = flag
    if flag then
        self.go:SetActive(true)
        self:OnShow()
    else
        self:OnHide()
        self.go:SetActive(false)
    end
    for _,chart in ipairs(self.animated_charts) do
        chart:SetAnimationActive(flag)
    end
    return true
end

function M:OnShow()
    self:RefreshData()
end

function M:OnHide()
end

function M:SetPlayerCount(player_count)
    if self.is_destroyed or (player_count ~= 3 and player_count ~= 4) then
        return false
    end
    if self.player_count == player_count then
        return true
    end
    local old_count = self.player_count
    self.player_count = player_count
    self:OnPlayerCountChanged(player_count,old_count)
    return true
end

--父界面同步人数并重新判断该模式是否有数据，然后统一刷新四页。
function M:OnPlayerCountChanged(player_count,old_count)
end

function M:Close()
    if self.is_destroyed then
        return
    end
    self:SetActive(false)
    self:OnClose()
    for _,chart in ipairs(self.animated_charts) do
        chart:ResetAnimation()
    end
end

function M:OnClose()
end

function M:UpdateLanguage()
    self:RefreshData()
end

function M:Destroy()
    if self.is_destroyed then
        return
    end
    self.is_destroyed = true
    self.is_active = false
    if not FunctionUtil.IsNil(self.go) then
        self.go:SetActive(false)
    end
    self:OnDestroy()
    self.animated_charts = nil
    self:OnUnInitEvent()
    self.elemsBinder = nil
    self.parent = nil
    self.reportWeeklyModel = nil
    self.uiResLoaderCmptCache = nil
    self.go = nil
end

function M:OnDestroy()
end

return M
