--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2025/9/23 17:27:18
    Comment: ...
]]
local TimerTable   = require "Common/TimerTable"
local UIViewBase   = require "Modules/UIView/UIViewBase"
local M            = class(UIViewBase)

local HandleType = {
	Pick = 0, -- 拾取
	Sell = 1, -- 出售
}

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.id                   = nil
    self.ctrl_type            = false
    self.net_id               = nil
    self.type                 = 0
    self.dValue               = ""
    self.coins                = 0
    self.in_pop_ctrl          = false
end

function M:OnShow(type,net_id,id,ctrl_type,pos,dValue,coins,in_pop_ctrl)
    local uiElemsBinder       = self.uiElemsBinder
    self.type        = type
    self.net_id      = net_id
    self.id          = id
    self.ctrl_type   = ctrl_type
    self.dValue      = dValue or ""
    self.coins       = coins or 0
    self.in_pop_ctrl = in_pop_ctrl

    if ctrl_type  == 1 then  --拾取、出售
        uiElemsBinder.ctrlNode:SetActive(true)
        uiElemsBinder.shopBtn:SetActive(true)
        uiElemsBinder.takeBtn:SetActive(true)
        uiElemsBinder.useBtn:SetActive(false)
    elseif ctrl_type == 2 then
        uiElemsBinder.ctrlNode:SetActive(true)
        uiElemsBinder.shopBtn:SetActive(true)
        uiElemsBinder.takeBtn:SetActive(false)
        uiElemsBinder.useBtn:SetActive(true)
    elseif ctrl_type == 3 or ctrl_type == 4 then
        uiElemsBinder.ctrlNode:SetActive(true)
        uiElemsBinder.shopBtn:SetActive(true)
        uiElemsBinder.takeBtn:SetActive(false)
        uiElemsBinder.useBtn:SetActive(false)
    elseif ctrl_type == 5 then
        --只有使用
        uiElemsBinder.ctrlNode:SetActive(true)
        uiElemsBinder.shopBtn:SetActive(false)
        uiElemsBinder.takeBtn:SetActive(false)
        uiElemsBinder.useBtn:SetActive(true)
    else
        uiElemsBinder.ctrlNode:SetActive(false)
    end
    local cfg = Configuration.skill_mahjong_config[id]
    uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongIcon(id)
    uiElemsBinder.name.text = i18NStr["act_4anniv_game_skill_name"..id]
    uiElemsBinder.info.text = type == 0 and i18NStr.act_4anniv_game_prop1_name or i18NStr.act_4anniv_game_prop2_name
    uiElemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongBigFrame(cfg.rarity)
    uiElemsBinder.effectDesc.text = self.skillMahjongModel:GetSkillDes(id,self.dValue)

    uiElemsBinder.cCount.text = self.coins
    if pos then
        uiElemsBinder.root.position = pos
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
      uiElemsBinder.mask.onPointEvent = function()
        self:Close()
    end
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopBtn, self.OnClickShop)
    UITools.AddSelfClickHandle(self, uiElemsBinder.useBtn, self.OnClickUse)
    UITools.AddSelfClickHandle(self, uiElemsBinder.takeBtn, self.OnClickTake)
    Event.AddSelfListener(self, NetEvt.balatroGameHandleGiftItem, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.balatroUsePropItem, self.OnClickClose)    
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    Event.Brocast(InternalEvt.skill_mahjong_iteminfo_close)
end

function M:OnClickClose()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animator:Play("SMIP_Close")
    self:DelayClose(0.2)
end

--界面销毁
function M:OnDestroy()
    
end

function M:OnClickShop(go)
    Event.Brocast(InternalEvt.on_skillmahjong_shop_item,self.type,self.net_id,self.id,self.ctrl_type,self.in_pop_ctrl)
    self:Close()
end

function M:OnClickUse(go)
    Event.Brocast(InternalEvt.on_skillmahjong_use_item,self.type,self.net_id,self.id)
    self:Close()
end

function M:OnClickTake()
    Event.Brocast(InternalEvt.on_skillmahjong_pick_item,self.type,self.net_id,self.id)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.useTxt.text    = i18NStr.act_4anniv_game_btn_005
    uiElemsBinder.shopTxt.text   = i18NStr.act_4anniv_game_shop_btn_002
    uiElemsBinder.effectTxt.text = i18NStr.act_4anniv_game_title_010
    uiElemsBinder.takeTxt.text   = i18NStr.act_4anniv_game_btn_006
end

return M
