--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2025/9/23 17:27:18
    Comment: ...
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.endData              = nil
end

function M:OnShow(endData)
    self.endData = endData
    self:RefreshDisplay()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickBack)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    Event.Brocast(InternalEvt.on_skillmahjong_settlement_close)
end

function M:OnClickBack()
    local mahjongTable = self.skillMahjongModel:GetGameTable()
    mahjongTable:Release()
    UIHelper.ShowView(UIViewDef.SkillMahjongMap,true)
end

function M:RefreshDisplay()
    local uiElemsBinder = self.uiElemsBinder
    local is_win = self.endData.isWin
    
    if is_win then
        self.skillMahjongModel:PlayAudioEffect("sound_win")
    else
        self.skillMahjongModel:PlayAudioEffect("sound_lose")
    end
    uiElemsBinder.winNode:SetActive(is_win)
    uiElemsBinder.failNode:SetActive(not is_win)
end

--界面销毁
function M:OnDestroy()
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)  
end


return M
