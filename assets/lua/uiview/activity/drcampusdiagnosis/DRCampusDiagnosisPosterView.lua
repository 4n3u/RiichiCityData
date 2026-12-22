--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/5/27 14:31:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local aim_goods = 14149

local get_time_desc = function(timestamp)
    return os.date("%Y/%m/%d  %H:%M", timestamp)
end

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.dRCampusDiagnosisModel = GameModules.ModelMgr:GetModel(EModelType.DRCampusDiagnosisModel)
    self.loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    self.my_user_id = nil
    self.activity_data = nil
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

function M:OnClickGo()
    if self.activity_data == nil then
        return
    end
    CommonHelper.GameFlowLog("activity_dr_test_gamein_click")
    self.dRCampusDiagnosisModel:webShareMarkJump(self.activity_data.activityId)
end

function M:OnClickGoods(go)
    local id = aim_goods
    if id then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = 1}, go.transform.position)
    end
end

function M:OnWebShareMarkJump(token,req_data)
    CommonHelper.OpenURL(token)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.goodsDes.text = i18NStr.DR_TEST_DESCRIPTION_1
    uiElemsBinder.actDesc.text = i18NStr.DR_TEST_DESCRIPTION_2
    uiElemsBinder.timeTxt.text = DateUtil.TransLocalTimeByStr(i18NStr.DR_TEST_DESCRIPTION_4)
end

return M
