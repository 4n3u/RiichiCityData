--[[
    %@des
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

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ShiningLadderFinalSettlementViewBinder
---@field printscreenButton UnityEngine.GameObject
---@field resumeButton UnityEngine.GameObject

function M:OnBindVariable()
    ---@type ShiningLadderFinalSettlementViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.uiElemsBinder.animator:Update(0)
end

function M:OnShow(roleList)
    --self.timerTable = TimerTable.new()
    ---@type sparkleRoleRankInfo[]
    self.roleList = roleList
    for i, v in pairs(self.uiElemsBinder.playerList) do
        local data = self.roleList[i];
        if data then
            v:SetActive(true);
            local binder = CommonHelper.GetUIElemBinder(v);
            binder.scoreTxt.text = data.value;
            binder.nickNameTxt.text = i18NStr["role_name_" .. data.roleID];
            UIHelper.LoadRoleImg(data.roleID, 0,0, self.uiResLoaderCmptCache, binder.role, EnumDefine.ShowRolePanel.FriendRoomReady)
        else
            v:SetActive(false);
        end
    end
    SoundManager.Play("shining_ladder_top5",SoundType.UIBg)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.resumeButton, self.OnContinue)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.printscreenButton, self.OnPrintscreenButton)
end

function M:OnContinue()
    self:Close();
    UIHelper.ShowView(UIViewDef.ShiningLadderFirstPoster,self.roleList[1])
end

function M:OnPrintscreenButton()
    CommonHelper.CaptureScreenshot()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

return M
