--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIToggleComp = require "UIView.Common.UIToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()

end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DRMiniGameModViewBinder
---@field closeBtn UnityEngine.GameObject
---@field title_txt UnityEngine.UI.Text
---@field animator UnityEngine.Animator
---@field mask UnityEngine.GameObject
---@field bonusTxt UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type DRMiniGameModViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type DRLinkageModel
    self.drModel = GameModules.ModelMgr:GetModel(EModelType.DRLinkageModel)
    self.modBinders = {};
    for i, v in ipairs(self.uiElemsBinder.modList) do
        self.modBinders[i] = CommonHelper.GetUIElemBinder(v);
        local state = self.drModel:GetDrMusicMod(i);
        self.modBinders[i].toggle = UIToggleComp.new(self.modBinders[i].toggleObj, state==1, nil, function(is_select,idx)
            self.drModel:SetDrMusicMod(i,is_select and 1 or 0);
            self:RefreshScoreBonus();
            Event.Brocast(InternalEvt.drMusicGameRefreshModRedPoint);
        end)
        UITools.AddSelfClickHandle(self,self.modBinders[i].lockObj, self.OnClickLock,i);
    end
end

function M:OnClickLock(go,i)
    local config = self.drModel:GetDrMusicConfig(i);
    local desc = string.format(i18NStr.dr_music_rule_20,config.lockScore);
    CommonHelper.ShowTips(desc);
end

function M:RefreshModState()
    for i, v in ipairs(self.modBinders) do
        local config = self.drModel:GetDrMusicConfig(i);
        if config.lockScore <= self.drModel.drGameInfoData.score then
            v.lockObj:SetActive(false);
            v.toggleObj:SetActive(true);
        else
            v.lockObj:SetActive(true);
            v.toggleObj:SetActive(false);
        end
        local state = self.drModel:GetDrMusicMod(i);
        self.modBinders[i].toggle:SetSelect(state==1);
    end
    self.drModel:DrMusicReadModRedPoint();
    self:RefreshScoreBonus();
end

function M:RefreshScoreBonus()
    self.uiElemsBinder.bonusTxt.text = i18NStr["dr_music_rule_16"].."x"..self.drModel:GetDrMusicScoreRadio();
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self:RefreshModState();
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closeBtn, self.OnClickClose)
end

function M:OnClickClose()
    self:Close();
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
