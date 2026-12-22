local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local rewardsIds = {15081,15013,36005,16005,13017,13030,13031,30104,14008,10007,10002};
local tab_clolors = {
    Color.New(88 / 255, 140 / 255, 191 / 255, 1),
    Color.New(1, 1, 1, 1),
}

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.selectIdx = nil
    self.childBinders = {}
    for _, panelGo in ipairs(self.uiElemsBinder.panels) do
        self.childBinders[_] = CommonHelper.GetUIElemBinder(panelGo)
    end
    self.leaderBoardModel = GameModules.ModelMgr:GetModel(EModelType.LeaderBoard);
    for k,v in pairs(self.uiElemsBinder.rewards) do
        UITools.AddSelfClickHandle(self, v, self.OnClickGridInfo, rewardsIds[k]);
    end
end

function M:OnClickGridInfo(go,id)
    local data = {itemID=id,num=0};
    UIHelper.ShowView(UIViewDef.ItemTips, data, go.transform.position)
end

function M:OnShow(selectIdx, tabNames, activityRuleDetail)
    self.activityRuleDetail = activityRuleDetail
    self.tabNames = tabNames
    self.selectIdx = selectIdx and selectIdx or 1
    self:OnInitPanel(selectIdx)
    self.tab_comp:SetSelect(self.selectIdx)
    self:OnTabChange(self.selectIdx)
    --self:OnTabChange(self.selectIdx)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfButtonClick(self,self.uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.titleImg,self.OnClickTitleItemImg)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.selectIdx = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickTitleItemImg()
    UIHelper.ShowView(UIViewDef.TitleTipsPanel, 13003, self.uiElemsBinder.titleImg.transform.position)
end

function M:OnInitPanel(selectIdx)
    self:UpdateTitleName()
    self.uiElemsBinder.tabShow.gameObject:SetActive(true)
    for i,v in pairs(self.activityRuleDetail or {}) do
        local go = FunctionUtil.newObject(self.uiElemsBinder.leaderBoardActivityRulePanel, self.uiElemsBinder.panelsRect)
        local elemsBinder = CommonHelper.GetUIElemBinder(go)
        table.insert(self.uiElemsBinder.panels,go)
        table.insert(self.childBinders,elemsBinder)
    end
    local tabCount = #self.tabNames
    local tabList = {}
    for i=1,tabCount do
        if i == 1 then
            table.insert(tabList,self.uiElemsBinder.tab)
        else
            local tabGo = FunctionUtil.newObject(self.uiElemsBinder.tab, self.uiElemsBinder.tabList)
            table.insert(tabList,tabGo)
        end
    end
    self.tab_comp = MultiToggleComp.new(tabList, self.typeIndex, tab_clolors, self.OnTabChange, self)
    self.tab_comp:UpdateName(self.tabNames,tabCount)
    --self.tab_comp:SetSelect(1)
end

function M:OnTabChange(idx, pre_select_idx)
    if not self.uiElemsBinder then
        return
    end
    self.selectIdx = idx
    --self.uiElemsBinder.contentTxt.text = i18NStr["SET_GAME_RULE_" .. self.select_idx]
    for i = 1,#self.uiElemsBinder.panels do
        if idx ~= i then
            self.uiElemsBinder.panels[i]:SetActive(false)
        end
    end
    local elemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.panels[idx])
    if idx > 3 then
        if elemsBinder.activityRuleTxt then
            elemsBinder.activityRuleTxt.text = DateUtil.TransLocalTimeByStr(self.activityRuleDetail[idx])
        end
    else
        if elemsBinder.timeContentTxt1 then
            elemsBinder.timeContentTxt1.text = DateUtil.TransLocalTimeByStr(i18NStr.RANK_RULER1)
        end
        if elemsBinder.timeContentTxt2 then
            elemsBinder.timeContentTxt2.text = DateUtil.TransLocalTimeByStr(i18NStr.RANK_RULER3)
        end
    end
    self.uiElemsBinder.panels[idx]:SetActive(true)
    self:UpdateTitleName()
end

function M:UpdateTitleName(selectIdx)
    selectIdx = selectIdx or self.selectIdx
    if not self.selectIdx then
        return
    end
    local titleName = string.gsub(self.tabNames[selectIdx],"\n","")
    self.uiElemsBinder.titleTxt.text = titleName
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(0.5)
end

function M:UpdateLanguage()
    for i,v in pairs(self.childBinders) do
        LocalizationUtil.UpdateUILanguage(v)
    end
end

return M
