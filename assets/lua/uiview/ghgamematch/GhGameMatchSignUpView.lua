--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/10/21 14:31:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local GHNavCmp = require "UIView/GHGameMatch/GHNavCmp"
local M = class(UIViewBase)

function M:ctor()
    
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.ghGameMatchModel = GameModules.ModelMgr:GetModel(EModelType.GhGameMatchModel)
    self.navcmp = {}
    self.navcmp[1] = GHNavCmp.new(uiElemsBinder.navGo1,self)
    self.navcmp[2] = GHNavCmp.new(uiElemsBinder.navGo2,self)
    self.navcmp[3] = GHNavCmp.new(uiElemsBinder.navGo3,self)
    self.navcmp[1]:SetUnSeletName(i18NStr.GH_Festival_Activity_Register_Select6)
    self.navcmp[2]:SetUnSeletName(i18NStr.GH_Festival_Activity_Register_Select6)
    self.navcmp[3]:SetUnSeletName(i18NStr.GH_Festival_Activity_Register_Select6)
    
    self.navcmp[1]:BindSelectEvent(self,self.OnNavSelect1)
    self.navcmp[2]:BindSelectEvent(self,self.OnNavSelect2)
    self.navcmp[3]:BindSelectEvent(self,self.OnNavSelect3)
    self.navcmp[1]:BindExpandEvent(self,self.OnNavExpand1)
    self.navcmp[2]:BindExpandEvent(self,self.OnNavExpand2)
    self.navcmp[3]:BindExpandEvent(self,self.OnNavExpand3)
    self.activity_id = nil
    self.select_1 = nil
    self.select_2 = nil
    self.select_3 = nil
    self.total_options = nil
end

function M:OnShow(activity_id)
    self.activity_id = activity_id
    local uiElemsBinder = self.uiElemsBinder
    local navs1 = {
        {
            id   = 1,
            name = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Register_Select1)
        },
        {
            id   = 2,
            name = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Register_Select2)
        },
        {
            id   = 3,
            name = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Register_Select3)
        },
        {
            id   = 4,
            name = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Register_Select4)
        },
        {   
            id   = 5,
            name =  DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Register_Select5)
        }
    }
    self.total_options = navs1
    self.navcmp[1]:SetNavs(navs1)
    self.navcmp[2]:SetNavs(navs1)
    self.navcmp[3]:SetNavs(navs1)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOK)
    Event.AddSelfListener(self, NetEvt.ghMatchActivitySign,self.OnGhMatchActivitySign)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    
end

--界面销毁
function M:OnDestroy()
    self.navcmp[1]:Destroy()
    self.navcmp[2]:Destroy()
    self.navcmp[3]:Destroy()
end

function M:OnNavSelect1(idx,data)
    self.select_1 = data.id
    local options2 = self:GetUnSelectOptions({self.select_1,self.select_3})
    local options3 = self:GetUnSelectOptions({self.select_1,self.select_2})
    self.navcmp[2]:SetNavs(options2)
    self.navcmp[3]:SetNavs(options3)
end


function M:OnNavSelect2(idx,data)
    self.select_2 = data.id
    local options1 = self:GetUnSelectOptions({self.select_2,self.select_3})
    local options3 = self:GetUnSelectOptions({self.select_1,self.select_2})
    self.navcmp[1]:SetNavs(options1)
    self.navcmp[3]:SetNavs(options3)
end

function M:OnNavSelect3(idx,data)
    self.select_3 = data.id
    local options2 = self:GetUnSelectOptions({self.select_1,self.select_3})
    local options1 = self:GetUnSelectOptions({self.select_2,self.select_3})
    self.navcmp[1]:SetNavs(options1)
    self.navcmp[2]:SetNavs(options2)
end

function M:OnNavExpand1()
   
    self.navcmp[2]:HideExpand()
    self.navcmp[3]:HideExpand()
end

function M:OnNavExpand2()
    self.navcmp[1]:HideExpand()
    self.navcmp[3]:HideExpand()
end

function M:OnNavExpand3()
    self.navcmp[1]:HideExpand()
    self.navcmp[2]:HideExpand()
end

function M:GetUnSelectOptions(list)
    local new_list = {}
    local kv_list = {}
    for k,v in pairs(list or {}) do
        kv_list[v] = true
    end
    for k,v in ipairs(self.total_options or {}) do
        if not kv_list[v.id] then
            table.insert(new_list,v)
        end
    end
    return new_list
end

function M:OnClickOK()

    if self.select_1 == nil or self.select_2 == nil or self.select_3 == nil then
        CommonHelper.ShowTips(i18NStr.GH_Festival_Activity_Register_Error1)
        return
    end
    local tip = i18NStr.GH_Festival_Activity_Register_Tips6
    CommonHelper.ShowConfirm(tip,function ()
        self.ghGameMatchModel:ghMatchActivitySign(self.activity_id,self.select_1,self.select_2,self.select_3)
    end)
end

function M:OnGhMatchActivitySign()
    self:OnClickClose()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_OK
    uiElemsBinder.title.text = i18NStr.GH_Festival_Activity_Register_Title
    uiElemsBinder.subTitle.text = i18NStr.GH_Festival_Activity_Register_Tips1
    uiElemsBinder.desc.text = i18NStr.GH_Festival_Activity_Register_Tips5
    self.navcmp[1]:SetName(i18NStr.GH_Festival_Activity_Register_Tips2)
    self.navcmp[2]:SetName(i18NStr.GH_Festival_Activity_Register_Tips3)
    self.navcmp[3]:SetName(i18NStr.GH_Festival_Activity_Register_Tips4)
end

return M
