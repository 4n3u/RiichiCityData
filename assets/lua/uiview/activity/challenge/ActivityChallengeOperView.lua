--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/9/9 21:36:02
    Comment: 燃魂操作确认界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(skill_id, room_info, ok_callback, cancle_callback)
    --self.timerTable = TimerTable.new()
    self.skill_id = skill_id
    self.ok_callback = ok_callback
    self.cancle_callback = cancle_callback
    local formate_str = i18NStr["ACT_BATTLE_USE_SKILL_TIPS"..skill_id]
    local skill_info
    for k, v in ipairs(room_info.arenaUserSkills) do
        if v.skill == skill_id then
            skill_info = v
            break
        end
    end
    if room_info.arenaUserRoomInfo.minAtkRandom == nil then
        room_info.arenaUserRoomInfo.minAtkRandom = 0.9
    end
    if room_info.arenaUserRoomInfo.maxAtkRandom == nil then
        room_info.arenaUserRoomInfo.maxAtkRandom = 1.1
    end
    local min_atk = math.floor(room_info.arenaUserRoomInfo.minAtkRandom * room_info.arenaUserRoomInfo.atk * skill_info.damageCoefficient + 0.5)
    local max_atk = math.floor(room_info.arenaUserRoomInfo.maxAtkRandom * room_info.arenaUserRoomInfo.atk * skill_info.damageCoefficient + 0.5)
    local tips_str
    if skill_id == 1 then
        tips_str = string.format(formate_str, min_atk, max_atk)
    elseif skill_id == 3 then
        tips_str = string.format(formate_str, min_atk, max_atk, math.floor(skill_info.reviveRatio * room_info.arenaUserRoomInfo.hitPoints + 0.5))
    else
        tips_str = string.format(formate_str, min_atk, max_atk, math.floor(skill_info.stunProb * 100), skill_info.stunRound)
    end
    
    self.uiElemsBinder.contentTxt.text = tips_str
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.buttonOk, self.OnClickOk)
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickOk()
    if self.ok_callback ~= nil then
        self.ok_callback()
    end
    self:Close()
end

function M:OnClickClose()
    if self.cancle_callback ~= nil then
        self.cancle_callback()
    end
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
