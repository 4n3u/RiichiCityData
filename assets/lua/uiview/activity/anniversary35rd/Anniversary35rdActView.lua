
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)


local rules = {

    [0] = {
        --总的
        {
            title = "activity_3_5anniv_rule_002",
            content = "activity_3_5anniv_rule_003",
            format_time = true,
        },
        {
            title = "activity_3_5anniv_rule_004",
            content = "activity_3_5anniv_rule_005",
        },
        {
            title = "activity_3_5anniv_rule_008",
            content = "activity_3_5anniv_rule_009",
            format_time = true,
        },
        {
            title = "activity_3_5anniv_rule_010",
            content = "activity_3_5anniv_rule_011",
        },
        {
            title = "activity_3_5anniv_rule_012",
            content = "activity_3_5anniv_rule_013",
        },
        {
            title = "activity_3_5anniv_rule_014",
            content = "activity_3_5anniv_rule_015",
        }
    }   
}


function M:ctor()
    
end

function M:OnInit(viewGo)
    local uiElemsBinder  = self.uiElemsBinder
    self.free_list       = {}
    self.use_list        = {}
    self.tempGo          = uiElemsBinder.ruleItem
    self.container       = uiElemsBinder.content
    self.tip_type        = 1
end

function M:OnShow(tip_type)
    self.tip_type = 0
    local uiElemsBinder = self.uiElemsBinder
    self:RefreshContents()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefreshContents()
    local uiElemsBinder = self.uiElemsBinder
    for k,v in pairs(self.use_list or {}) do
        v.go:SetActive(false)
        v.go.transform.parent = self.ViewGo.transform
        table.insert(self.free_list,v)
    end
    self.use_list = {}
    local cfgs = rules[self.tip_type]
    for k,v in ipairs(cfgs or {}) do
        local item = self:GetOrCreateRuleItem()
        table.insert(self.use_list,item)
        item.go:SetActive(true)
        item.go.transform.parent = self.container
        item.titleText.text = i18NStr[v.title]
        if v.format_time then
            item.contentText.text = DateUtil.TransLocalTimeByStr(i18NStr[v.content])
        else
            item.contentText.text = i18NStr[v.content]
        end
    end
end

function M:GetOrCreateRuleItem()
    local item = self.free_list[1]
    if item then
        table.remove(self.free_list,1)
        return item
    end
    local go = FunctionUtil.newObject(self.tempGo,self.container)
    local ele = CommonHelper.GetUIElemBinder(go)
    return ele
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.titleText.text = i18NStr.activity_3_5anniv_rule_001
end

return M
