--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2025/9/23 17:27:18
    Comment: ...
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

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
    self.type                 = nil
end

function M:OnShow(net_id,id,ctrl_type,type)
    local uiElemsBinder       = self.uiElemsBinder
    self.type   = type
    self.net_id = net_id
    self.id = id
    self.ctrl_type = ctrl_type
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
    else
        uiElemsBinder.ctrlNode:SetActive(false)
    end
    local cfg = Configuration.skill_mahjong_config[id]
    uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongIcon(id)
    uiElemsBinder.name.text = "道具"..id
    uiElemsBinder.exInfo.text = "none"
    uiElemsBinder.desc.text = cfg.remark1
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

end

function M:OnClickClose()
    self:Close()
end

--界面销毁
function M:OnDestroy()
    
end

function M:OnClickShop(go)
    local saveId = self.skillMahjongModel:GetSaveId()
    Event.Brocast(InternalEvt.on_skillmahjong_shop_item,saveId,self.net_id,self.id,self.ctrl_type)
    self:Close()
end

function M:OnClickUse(go)
    Event.Brocast(InternalEvt.on_skillmahjong_use_item,self.net_id,self.id)
    self:Close()
end

function M:OnClickTake()
    local saveId = self.skillMahjongModel:GetSaveId()
    Event.Brocast(InternalEvt.on_skillmahjong_pick_item,saveId,self.net_id,self.id,)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.useTxt.text = "使用"
    uiElemsBinder.shopTxt.text = "出售"
end

return M
