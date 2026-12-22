--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/01/02 10:48:42
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)
local aim_time = 2

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.call_back = nil
    self.last_dice = nil --最后的点数
    self.timerTable = nil
end

function M:OnShow(dice,call_back)
    self.last_dice = dice
    self.call_back = call_back
    self.timerTable = TimerTable.new()
    local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("MiniGameMemoriesOfRain","christmas22_nunber_dice_"..self.last_dice)
    self.uiElemsBinder.num.sprite = spr
    self.timerTable:Append(function ()
        self:Close()
    end,aim_time,1)
    local aim_name = "Anim_Dice_"..self.last_dice
    self.uiElemsBinder.dice_Anim:Play(aim_name)
    self.uiElemsBinder.dice_Anim:Update(0)
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_dice", SoundType.UIBg)
end

--订阅事件
function M:OnInitEvent()

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.call_back then
        self.call_back(self.last_dice)
    end
end

--界面销毁
function M:OnDestroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
