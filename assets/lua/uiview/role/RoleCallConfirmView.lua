--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/01/02 10:48:42
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.call_tabs = MultiToggleComp.new(uiElemsBinder.calls, self.cur_call_select, nil, self.OnCallSelect, self)
    self.cur_call_select = 1
    self.cur_select_model = EnumDefine.RoleModel.Father
    self.call_back = nil
    self.role_id = nil
end

function M:OnShow(role_id,call_back)
    self.role_id = role_id
    self.call_back = call_back
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.call_back then
        self.call_back(self.cur_select_model)
    end
end

function M:OnCallSelect(idx)
    self.cur_call_select = idx
end

function M:OnClickOk()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    local model = self.cur_call_select == 1 and EnumDefine.RoleModel.Father or EnumDefine.RoleModel.Mother
    self.cur_select_model = model
    self.playerModel:changeRoleModel(self.role_id,model)
    self:Close()
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.ROLE_YUZO_TITLE_CHOICE_TIPS_1
    uiElemsBinder.subTitle.text = i18NStr.ROLE_YUZO_TITLE_CHOICE_TIPS_2
    uiElemsBinder.tipTxt.text = i18NStr.ROLE_YUZO_TITLE_CHOICE_TIPS_3
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_QUEREN
    self.call_tabs:UpdateName({i18NStr.ROLE_YUZO_TITLE_FATHER,i18NStr.ROLE_YUZO_TITLE_MOTHER})
end

return M
