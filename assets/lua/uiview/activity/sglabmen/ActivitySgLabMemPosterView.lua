--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/5/27 14:31:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local aim_goods = 14195

local get_time_desc = function(timestamp)
    return os.date("%Y/%m/%d  %H:%M", timestamp)
end

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.sgLabMemModel = GameModules.ModelMgr:GetModel(EModelType.SgLabMemModel)
    self.loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    self.my_user_id = nil
    self.activity_data = nil
    self.questionsActivity = nil
end

function M:OnShow(activity_data)
    self.activity_data = activity_data
    local uiElemsBinder = self.uiElemsBinder
    self.my_user_id = self.loginModel:GetUserID()
    local item_cfg = Configuration.item_config[aim_goods]
    if item_cfg then
        uiElemsBinder.goodsIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        uiElemsBinder.goodsIcon:SetNativeSize()
    end

    if self.activity_data.questionsActivity then
        self.questionsActivity = self.activity_data.questionsActivity[1]
    end
    local time_start = get_time_desc(activity_data.startTime)
    local time_close = get_time_desc(activity_data.currentTime)
    log(string.format("%s ~ %s",time_start,time_close))
    CommonHelper.GameFlowLog("activity_sg_test_tab_click")
    self:RefreshDisplay()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goBtn, self.OnClickGo)
    UITools.AddSelfClickHandle(self, uiElemsBinder.goodsIcon.gameObject, self.OnClickGoods)
    Event.AddSelfListener(self, InternalEvt.webShareMarkJump, self.OnWebShareMarkJump)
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

function M:RefreshDisplay()
    if self.questionsActivity == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    local isAward = self.questionsActivity.isAward
    local bestScore = self.questionsActivity.bestScore
    if isAward then
        local is_full = bestScore >= 100
        if is_full then
           --满分 
           uiElemsBinder.passicon:SetActive(true)
           uiElemsBinder.goodsIcon.gameObject:SetActive(false)
           uiElemsBinder.fullTxt.text = i18NStr.sg_activity_h5_fullpass
           uiElemsBinder.goodsFrame:SetActive(false)
        else
            uiElemsBinder.emptyicon:SetActive(true)
            uiElemsBinder.goodsIcon.gameObject:SetActive(false)
            uiElemsBinder.fullTxt.text = i18NStr.sg_activity_h5_pass
            uiElemsBinder.goodsFrame:SetActive(false)
        end
        uiElemsBinder.frame:SetActive(false)
        uiElemsBinder.progress.text = string.format("<color=#fffff>%s</color> %s/%s",i18NStr.sg_activity_h5_progress,self.questionsActivity.finishNum,self.questionsActivity.questionsNum)
    else
        uiElemsBinder.goodsIcon.gameObject:SetActive(true)
        uiElemsBinder.frame:SetActive(true)
        uiElemsBinder.emptyicon:SetActive(false)
        uiElemsBinder.passicon:SetActive(false)
        uiElemsBinder.fullTxt.text = ""
        uiElemsBinder.progress.text = i18NStr.sg_activity_h5_qualified_2
        uiElemsBinder.progressName.text = i18NStr.sg_activity_h5_qualified_1
        uiElemsBinder.goodsFrame:SetActive(true)
    end
    uiElemsBinder.goodsTxt.text = i18NStr.sg_activity_h5_props
end

function M:OnClickGo()
    if self.activity_data == nil then
        return
    end
    CommonHelper.GameFlowLog("activity_sg_test_gamein_click")
    self.sgLabMemModel:webShareMarkJump(self.activity_data.activityId)
end

function M:OnClickGoods(go)
    local id = aim_goods
    if id then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = 1}, go.transform.position)
    end
end

function M:OnWebShareMarkJump(token,req_data)
    csharp.Application.OpenURL(token)   
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.desc.text = i18NStr.sg_activity_h5_invite
    uiElemsBinder.actTime.text = DateUtil.TransLocalTimeByStr(i18NStr.sg_activity_h5_time)
end

return M
