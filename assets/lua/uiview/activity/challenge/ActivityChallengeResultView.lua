--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/9/9 21:35:39
    Comment: 燃魂战斗结束界面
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
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(room_fight_result, room_info, close_callback)
    --self.timerTable = TimerTable.new()
    self.close_callback = close_callback
    local uiElemsBinder = self.uiElemsBinder
    if room_fight_result.isWin then
        uiElemsBinder.winNode:SetActive(true)
        uiElemsBinder.failNode:SetActive(false)
        SoundManager.Play(EnumDefine.SoundName.GameResultFinal, SoundType.UIBg)
    else
        uiElemsBinder.winNode:SetActive(false)
        uiElemsBinder.failNode:SetActive(true)

        if room_fight_result.arenaUserFightInfo.actPoints <= 0 then
            --行动点不足
            uiElemsBinder.failTips.text = i18NStr.ACT_BATTLE_FAIL_1
        else
            uiElemsBinder.failTips.text = i18NStr.ACT_BATTLE_FAIL_2
        end
        SoundManager.Play(EnumDefine.SoundName.LiuJu, SoundType.UIBg)
    end
    
    --显示奖励
    if room_fight_result.isWin and room_info.award ~= nil and #room_info.award > 0 then
        self.award_timer = Timer.New(function()
            self.award_timer = nil
            --称号不加入显示
            local res = {}
            for k, v in pairs(room_info.award or {}) do
                if v.category ~= EnumDefine.Category.Title then
                    table.insert(res,v)
                end
            end
            CommonHelper.ShowReward(res)
        end, 1.5, 1, true)
        self.award_timer:Start()
       
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfButtonClick(self, self.uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
end

function M:OnClose()
    if self.close_callback ~= nil then
        self.close_callback()
        self.close_callback = nil
    end
    if self.award_timer ~= nil then
        self.award_timer:Stop()
        self.award_timer = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)

    uiElemsBinder.eff_jpcn:SetActive(false)
    uiElemsBinder.eff_ko:SetActive(false)
    uiElemsBinder.eff_en:SetActive(false)
    local cur_lan = LocalizationUtil.GetLanguage()
    if cur_lan == LanguageType.Japanese or cur_lan == LanguageType.ChineseTraditional then
        uiElemsBinder.eff_jpcn:SetActive(true)
    elseif cur_lan == LanguageType.Korean then
        uiElemsBinder.eff_ko:SetActive(true)
    else
        uiElemsBinder.eff_en:SetActive(true)
    end 
end

return M
