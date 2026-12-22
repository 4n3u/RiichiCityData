--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/10/17 14:47:37
    Comment     : 台麻风位
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)

local DelayTime = 2

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.cards = {}
    for k,go in ipairs(uiElemsBinder.fengs or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.cards,ele)
    end
    self.timerTable = TimerTable.new()
    self.enter_room_data = nil
    self.game_start_data = nil
    self.callback = nil
end

function M:OnShow(enter_room_data,game_start_data,callback)
    self.enter_room_data = enter_room_data
    self.game_start_data = game_start_data
    self.callback = callback
    self:RefreshCardBg()
    self:RefreshSeat()
    self.timerTable:Append(function()
        self:CloseAndCallNext()        
    end,DelayTime,1)
end

--订阅事件
function M:OnInitEvent()

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil 
    end
end

function M:CloseAndCallNext()
    self:Close()
    if self.callback then
        self.callback()
    end
end

--刷新牌背
function M:RefreshCardBg()
    local wear_card_id = self.bagpackModel:GetEquipID(EnumDefine.ItemType.CardBack)
    local card_bg_res = "back_white_" .. wear_card_id
    local cardBg = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CardsBg, card_bg_res)
    for k,ele in pairs(self.cards or {}) do
        ele.back.sprite = cardBg
    end
end

--刷新风位
function M:RefreshSeat()
    local flag = 1
    local wear_flag_id = self.bagpackModel:GetEquipID(EnumDefine.ItemType.CardFace)
    local path = EnumDefine.AtlasName.Cards.."/card_"..wear_flag_id
    for k,ele in pairs(self.cards or {}) do
        ele.flag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path, GameHelper.GetTexNameByFlag(flag))
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
