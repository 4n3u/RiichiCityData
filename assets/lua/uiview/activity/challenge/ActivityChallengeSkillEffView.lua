--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/9/9 21:36:19
    Comment: 燃魂技能效果展示界面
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

function M:OnShow(skill_id)
    --self.timerTable = TimerTable.new()
    self.uiElemsBinder.skill2:SetActive(false)
    self.uiElemsBinder.skill3:SetActive(false)
    self.uiElemsBinder["skill" .. skill_id]:SetActive(true)
    self.uiElemsBinder.animRoot:Play("SkillEff_ani")
    self.uiElemsBinder.animRoot:Update(0)

    SoundManager.Play(EnumDefine.SoundName.GameChiPengGang, SoundType.GameAct)
    if skill_id == 2 then
        SoundManager.PlayWithPath(EResType.Audios_blazingsoul, "yimada", SoundType.Voice)
    else
        SoundManager.PlayWithPath(EResType.Audios_blazingsoul, "youkumilu", SoundType.Voice)
    end
    

    self.close_timer = Timer.New(function()
        self.close_timer = nil
        self:Close()
    end, 4, 1, true)
    self.close_timer:Start()
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.close_timer ~= nil then
        self.close_timer:Stop()
        self.close_timer = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
