--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/2/26 14:31:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local VamAvatar   = require "UIView/Avatar/VamAvatar"

local M = class(UIViewBase)

local get_time_desc = function(timestamp)
    return os.date("%Y/%m/%d  %H:%M", timestamp)
end

local get_time_desc2 = function(timestamp)
    return os.date("%Y/%m/%d", timestamp)
end

function M:ctor()

end

local present = {

   [1] = 0,
   [2] = 0.5,
   [3] = 1
}

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.actVamAvatarModel = GameModules.ModelMgr:GetModel(EModelType.ActivityVamAvatarModel)
    self.goodsEle = {}
    self.prosEle = {}
    for k,go in pairs(uiElemsBinder.goods or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.goodsEle,ele)
    end

    for k,go in pairs(uiElemsBinder.progress or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.prosEle,ele)
    end
    self.activity_id = nil
    self.avatar_ins = {}
end

function M:OnShow(activity_data)
    local uiElemsBinder = self.uiElemsBinder
    if activity_data == nil then
        self:Close() 
        return
    end

    for k,go in pairs(uiElemsBinder.items) do
        local ins = VamAvatar.new(go,30428)
        local p = present[k]
        ins:RefreshDisplay(p)
        table.insert(self.avatar_ins,ins)
    end

    self.activity_id = activity_data.activityId
    self.actVamAvatarModel:roleCollectActivityInfo(self.activity_id)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goBtn, self.OnClickGo)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rewardBtn, self.OnClickReward)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.buyBtn, self.OnClickBuy)

    for k,ele in pairs(self.goodsEle or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickGoods,k) 
    end
    Event.AddSelfListener(self, NetEvt.roleCollectActivityInfo, self.OnRoleCollectActivityInfo)
    Event.AddSelfListener(self, NetEvt.roleCollectActivityReceive, self.OnRoleCollectActivityReceive)
    Event.AddSelfListener(self, NetEvt.userDraw, self.OnUserDraw)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    for k,v in pairs(self.avatar_ins or {} ) do
        v:Destroy()
    end
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickGo()
    UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.AKFemalePool)
end

function M:OnClickBuy()
    ItemHelper.router_25()
end

function M:OnClickReward()
    self.actVamAvatarModel:roleCollectActivityReceive(self.activity_id)
end

function M:OnClickTip(go)
    local tip = DateUtil.TransLocalTimeByStr(i18NStr.ACT_BLOODDEVIL_RULES)
    UIHelper.ShowView(UIViewDef.LeftDirectTips,tip, go.transform.position)
end

function M:OnClickGoods(go,idx)
    local id = 30428
    local p = present[idx]
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = 1}, go.transform.position,nil,p)
end

function M:OnRoleCollectActivityInfo(data,req_data)
    local main_page_data = self.actVamAvatarModel:GetMainPageData()
    if main_page_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    local state = main_page_data.state
    local collect_num = main_page_data.roleNum
    local need_num = main_page_data.needRoleNum
    local time_start = get_time_desc2(main_page_data.startTime)
    local time_close = get_time_desc(main_page_data.receiveEndTime)
    
    for idx, ele in ipairs(self.prosEle or {}) do
        if idx > collect_num then
            ele.normal:SetActive(true)
            ele.active:SetActive(false)
        else
            ele.normal:SetActive(false)
            ele.active:SetActive(true)
        end
    end
    uiElemsBinder.buyBtn:SetActive(state == 0)
    uiElemsBinder.goBtn:SetActive(state == 0)
    uiElemsBinder.rewardBtn:SetActive(state == 1)
    uiElemsBinder.doneBtn:SetActive(state == 2)
    uiElemsBinder.proTxt.text = string.format(i18NStr.ACT_BLOODDEVIL_PROGRESS,collect_num,need_num)
    uiElemsBinder.timeTxt.text = string.format("%s~%s",time_start,time_close)
end

function M:OnUserDraw()
    self.actVamAvatarModel:roleCollectActivityInfo(self.activity_id)
end


function M:OnRoleCollectActivityReceive(data,req_data)
    self:OnRoleCollectActivityInfo()
    CommonHelper.ShowReward({[1] = {itemID = 30428, num = 1}})
    self.activityModel:activityList()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.goTxt.text = i18NStr.ACT_DRAW_NOW
    uiElemsBinder.rewardTxt.text = i18NStr.ACT_BLOODDEVIL_GET_2
    uiElemsBinder.doneTxt.text = i18NStr.ACT_BLOODDEVIL_GET_3
    uiElemsBinder.buyTxt.text = i18NStr.ACT_BUY_NOW

    for k,v in pairs(self.goodsEle or {}) do
        v.name.text = i18NStr["ACT_BLOODDEVIL_NAME"..k]
    end

    local lan_type = LocalizationUtil.GetLanguage()
    if lan_type == LanguageType.Japanese then
        uiElemsBinder.titleRtf.localPosition = Vector3.New(200,383,0)

    else
        uiElemsBinder.titleRtf.localPosition = Vector3.New(300,383,0)
    end
   

end

return M
