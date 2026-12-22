--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/3/12 14:47:37
    Comment     : 补牌
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local DirectiveCardBase = require "UIView/Room/Common/DirectiveCardBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(UIViewBase)


local cache_vec3 = Vector3.New(0, 0, 0)

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.prefabLoader = PrefabLoader.new()
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.state_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.cardNode, self.OnInitCardItem, self.OnUpdateCardItem, self)
    self.look_user_id = nil
    self.states = nil
    self.is_master = false
end

function M:OnShow(look_user_id,states,is_master)
    log("指令状态信息：%s",TableUtil.ToString(states))
    self.is_master = is_master
    self.look_user_id = look_user_id
    self.states = states
    if self.states == nil then
        self:Close()
        return
    end
    self:RefreshBaseInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOK)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickOK()
    self:Close()
end

function M:RefreshBaseInfo()
    local list = {}
    if self.is_master then
        list = GameHelper.GetShowDirectiveCardsInMe(self.states)
    else
        list = GameHelper.GetShowDirectiveCards(self.states)
    end
    self.state_list_view:UpdateListData(list)
    if #list <= 0 then
        self:Close()
    end
end

function M:OnInitCardItem(item_info)

end

function M:OnUpdateCardItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local card_pf = self.prefabLoader:Load(EResType.Room,GameParam.DirectiveCardName)
    local card_go = FunctionUtil.newObject(card_pf,elemsBinder.go.transform)
    local card_ins = DirectiveCardBase.new(card_go,self.uiResLoaderCmptCache,self)
    card_ins:SetLocalScale(cache_vec3:Set(0.7,0.7,0.7))
    --陷阱卡？
    if data.trap then
        card_ins:SetTrapDisplay()
    else
        card_ins:SetCardDisplay(data.data)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.okTxt.text = i18NStr.REGIST_SETPASSWORD_BTN_RET
end

return M
