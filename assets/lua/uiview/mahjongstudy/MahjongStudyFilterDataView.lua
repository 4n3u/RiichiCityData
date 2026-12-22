--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/21 14:31:59
    Comment: 
]]
local UIToggleComp = require "UIView/Common/UIToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

local toggle_colors = {
    [1] = Color.New(1 ,1,1),
    [2] = Color.New(52 / 255,115 / 255,159 / 255),
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.call_back = nil
    self.cfgs = nil
    self.dongfengToggle = nil
    self.banzhuangToggle = nil
    self.easyToggle = nil
    self.middleToggle = nil
    self.diffToggle = nil
    self.theLastToogle = nil
    self.allToggle = nil

end

function M:OnShow(cfgs,call_back)
   self.cfgs = cfgs
   self.call_back = call_back
   self:InitItems()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.okbtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)

 
end

function M:InitItems()
    local cfg = self.cfgs


    local uiElemsBinder = self.uiElemsBinder
    self.dongfengToggle = UIToggleComp.new(uiElemsBinder.dongfengList[1], cfg.dong_feng, toggle_colors,function(is_select)
        cfg.dong_feng = is_select
        if is_select then
            self.banzhuangToggle:DisableEditor(false)
        else
            self.banzhuangToggle:DisableEditor(true)
        end
    end,self)
    self.banzhuangToggle = UIToggleComp.new(uiElemsBinder.dongfengList[2], cfg.ban_zhuang, toggle_colors,function(is_select)
        cfg.ban_zhuang = is_select

        if is_select then
            self.dongfengToggle:DisableEditor(false)
        else
            self.dongfengToggle:DisableEditor(true)
        end
    end,self)


    self.easyToggle = UIToggleComp.new(uiElemsBinder.changciList[1],cfg.jian_dan, toggle_colors,function(is_select)
        cfg.jian_dan = is_select

        local toggle = self:GetOnlyOneToggle()
        if toggle then
            toggle:DisableEditor(true)
        else
            self.easyToggle:DisableEditor(false)
            self.diffToggle:DisableEditor(false)
            self.middleToggle:DisableEditor(false)
        end
    end,self)
    self.middleToggle = UIToggleComp.new(uiElemsBinder.changciList[2], cfg.shi_zhong, toggle_colors,function(is_select)
        cfg.shi_zhong = is_select
        local toggle = self:GetOnlyOneToggle()
        if toggle then
            toggle:DisableEditor(true)
        else
            self.easyToggle:DisableEditor(false)
            self.diffToggle:DisableEditor(false)
            self.middleToggle:DisableEditor(false)
        end
    end,self)
    self.diffToggle = UIToggleComp.new(uiElemsBinder.changciList[3], cfg.kun_nan, toggle_colors,function(is_select)
        cfg.kun_nan = is_select
        local toggle = self:GetOnlyOneToggle()
        if toggle then
            toggle:DisableEditor(true)
        else
            self.easyToggle:DisableEditor(false)
            self.diffToggle:DisableEditor(false)
            self.middleToggle:DisableEditor(false)
        end
    end,self)

    self.theLastToogle = UIToggleComp.new(uiElemsBinder.duijuList[1], cfg.the_last, toggle_colors,function(is_select)
        cfg.the_last = is_select
        if is_select then
            self.allToggle:DisableEditor(false)
        else
            self.allToggle:DisableEditor(true)
        end
    end,self)

    self.allToggle = UIToggleComp.new(uiElemsBinder.duijuList[2], cfg.the_all, toggle_colors,function(is_select)
        cfg.the_all = is_select
        if is_select then
            self.theLastToogle:DisableEditor(false)
        else
            self.theLastToogle:DisableEditor(true)
        end
    end,self)

    
    if cfg.dong_feng == true and cfg.ban_zhuang == false then
        self.dongfengToggle:DisableEditor(true)
    end

    if cfg.dong_feng == false and cfg.ban_zhuang == true then
        self.banzhuangToggle:DisableEditor(true)
    end


    if cfg.the_all == true and cfg.the_last == false then
        self.allToggle:DisableEditor(true)
    end

    if cfg.the_all == false and cfg.the_last == true then
        self.theLastToogle:DisableEditor(true)
    end

    local tg = self:GetOnlyOneToggle()
    if tg then
        tg:DisableEditor(true)
    end
end

function M:GetOnlyOneToggle()
    
    local is_select0 = self.easyToggle:IsSelect()
    local is_select1 = self.middleToggle:IsSelect()
    local is_select2 = self.diffToggle:IsSelect()

    local toggle_count = 0
    local toggle = nil
    if is_select0 then
        toggle_count = toggle_count + 1
        toggle = self.easyToggle
    end

    if is_select1 then
        toggle_count = toggle_count + 1
        toggle = self.middleToggle
    end

    if is_select2 then
        toggle_count = toggle_count + 1
        toggle = self.diffToggle
    end

    if toggle_count == 1 then
        return toggle
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()

end

function M:OnClickOk()
    if self.call_back then
        self.call_back(self.cfgs)
    end
    self:OnClickClose()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
   local uiElemsBinder = self.uiElemsBinder
   uiElemsBinder.titleTxt.text = i18NStr.PROFILE_DATA_FILTER_1_0
   uiElemsBinder.titleText1.text = i18NStr.PROFILE_DATA_FILTER_1
   uiElemsBinder.titleText2.text = i18NStr.PROFILE_DATA_FILTER_2
   uiElemsBinder.titleText3.text = i18NStr.PROFILE_DATA_FILTER_3
   uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_QUEREN

   local dong_names = {
        [1] = i18NStr.PROFILE_DATA_FILTER_1_1,
        [2] = i18NStr.PROFILE_DATA_FILTER_1_2,
   }

   local change_names = {
        [1] = i18NStr.ai_study_academy_training_easy,
        [2] = i18NStr.ai_study_academy_training_normal,
        [3] = i18NStr.ai_study_academy_training_hard
   }

   local duiname = {
        [1] = i18NStr.PROFILE_DATA_FILTER_3_1,
        [2] = i18NStr.PROFILE_DATA_FILTER_3_3
   }

   for k,go in pairs(uiElemsBinder.dongfengList or {}) do
       local ele = CommonHelper.GetUIElemBinder(go)
       ele.name_txt.text = dong_names[k]
   end

   for k,go in pairs(uiElemsBinder.changciList or {}) do
       local ele = CommonHelper.GetUIElemBinder(go)
       ele.name_txt.text = change_names[k]
   end

   for k,go in pairs(uiElemsBinder.duijuList or {}) do
       local ele = CommonHelper.GetUIElemBinder(go)
       ele.name_txt.text = duiname[k]
   end

end

return M
