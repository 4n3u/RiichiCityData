--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/3/12 14:47:37
    Comment     : 指令记录界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local DirectiveCardWreck = require "UIView/Room/Common/DirectiveCardWreck"
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(UIViewBase)

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.prefabLoader = PrefabLoader.new()
    self.directiveMiddleModel = GameModules.ModelMgr:GetModel(EModelType.DirectiveMiddleModel)
    self.normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    self.card_ins = {}
    self.directive_states = nil
    self.enter_room_data = nil
    self.select_card = nil
    self.call_back = nil
end

function M:OnShow(enter_room_data,directive_states,call_back)
    self.enter_room_data = enter_room_data
    self.directive_states = directive_states
    self.call_back = call_back
    self:RefreshBaseInfo()
    self:RefreshBtnState()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancelBtn, self.OnClickCancel)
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
    for k,card in pairs(self.card_ins or {}) do
        card:Destroy()
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickOk()
    local to_category = nil
    local to_card_idx = nil
    if self.select_card then
        to_category = self.select_card:GetEffectType()
        to_card_idx = self.select_card:GetCardIdx()
    end
    if self.call_back then
        self.call_back(to_category,to_card_idx)
    end
    self:Close()
end

function M:OnClickCancel()
    if self.call_back then
        self.call_back(nil,nil)
    end
    self:Close()
end

function M:RefreshBaseInfo()
    if self.directive_states == nil then
        return
    end
    local show_cards = GameHelper.GetShowDirectiveCards(self.directive_states)
    local uiElemsBinder = self.uiElemsBinder
    --创建卡
    for idx,trans in ipairs(uiElemsBinder.card_nodes or {}) do
        if idx > #show_cards then
            trans.gameObject:SetActive(false)
        end
    end
    csharp.Util.ForceRebuildLayoutImmediate(uiElemsBinder.layout)
    local select_one = false
    for idx,data in ipairs(show_cards or {}) do
        local trans = uiElemsBinder.card_nodes[idx]
        if trans then     
            local card_pf = self.prefabLoader:Load(EResType.Room,GameParam.DirectiveCardName)
            local card_go = FunctionUtil.newObject(card_pf,uiElemsBinder.center.transform)
            card_go.transform.localScale = cache_vec3:Set(0.75,0.75,0.75)
            card_go.transform.position = trans.position
            local ins = DirectiveCardWreck.new(card_go,self.uiResLoaderCmptCache,self)
            ins:SetCardIdx(data.idx)
            ins:SetVrIdx(idx)
            if data.trap then
                ins:SetTrapDisplay()
            else
                ins:SetCardDisplay(data.data)
            end
            ins:BindWreckEvent(self.WreckEvent,self)
            self.card_ins[idx] = ins
            if select_one == false then
                self:WreckEvent(true,idx,data.idx)
                select_one = true
            end
        end
    end
end

function M:WreckEvent(is_select,vrIdx,cardIndex)

    --要破坏的牌
    local target = self.card_ins[vrIdx]
    if self.select_card == nil then
        target:SetGoldHighLight(true)
        self.select_card = target
        self:RefreshBtnState()
        return
    end

    self.select_card:SetGoldHighLight(false)
    if self.select_card:GetVrIdx() == vrIdx then
        self.select_card = nil
        self:RefreshBtnState()
        return
    end
    target:SetGoldHighLight(true)
    self.select_card = target
    self:RefreshBtnState()
end

function M:RefreshBtnState()
    local uiElemsBinder  = self.uiElemsBinder

    if self.select_card == nil then
        uiElemsBinder.okBtn:SetState(EnumDefine.ButtonState.Gray)
    else
        uiElemsBinder.okBtn:SetState(EnumDefine.ButtonState.Normal)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.command_card_text_card_4003_1
    uiElemsBinder.okTxt.text = i18NStr.command_card_text_card_4003_2
    uiElemsBinder.cancelTxt.text = i18NStr.COMMON_NAME_QUXIAO
end

return M
