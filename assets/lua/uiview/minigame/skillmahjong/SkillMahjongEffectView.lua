--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/12/05 14:31:59
    Comment: 
]]
local TimerTable   = require "Common.TimerTable"
local UIViewBase   = require "Modules/UIView/UIViewBase"
local M            = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.effect_name          = ""
    self.start_pos            = nil
    self.timerTable           = nil
end

function M:OnShow(effet_name)
    self.effect_name = effet_name
    self.timerTable = TimerTable.new()
    self:Play()
    self.timerTable:Append(function ()
        self:Close()
    end,1,1)
end

--订阅事件
function M:OnInitEvent()

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Play()

    local uiElemsBinder = self.uiElemsBinder
    if self.effect_name == "PlayCoinEffect" then
        local effect_go = uiElemsBinder.coinEffectNode
        effect_go:SetActive(true)
        self.skillMahjongModel:PlayAudioEffect("sound_spendmoney")
    end

    if self.effect_name == "PlayCoinAndLostItemEffect" then
        uiElemsBinder.coinEffectNode:SetActive(true)
        uiElemsBinder.itemReduceEffectNode:SetActive(true)
        self.skillMahjongModel:PlayAudioEffect("sound_spendmoney")
    end

    if self.effect_name == "PackageEffect" then
        -- local triggerView = UIHelper.FindView(UIViewDef.SkillMahjongEventTrigger)
        -- if triggerView then
        --     local packPos = triggerView:GetPackPos()
        --     uiElemsBinder.packArrowNode.transform.position = packPos
        --     uiElemsBinder.packArrowNode:SetActive(true)
        -- end
    end

    if self.effect_name == "PlayLostHpEffectAndPackEffect" then
        -- local triggerView = UIHelper.FindView(UIViewDef.SkillMahjongEventTrigger)
        -- if triggerView then
        --     local packPos = triggerView:GetPackPos()
        --     uiElemsBinder.packArrowNode.transform.position = packPos
        --     uiElemsBinder.packArrowNode:SetActive(true)
        -- end 
        uiElemsBinder.hpReduceEffectNode:SetActive(true)
    end

end

function M:OnClose()

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    Event.Brocast(InternalEvt.skill_mahjong_effect_close)
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()

end


return M