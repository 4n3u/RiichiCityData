local UIViewBase = require "Modules/UIView/UIViewBase"

---@class ActivityCyberpunkGameEndView:UIViewBase
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityCyberpunkGameEndViewBinder
---@field tipText UnityEngine.UI.Text
---@field scoreText UnityEngine.UI.Text
---@field gameBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field mask UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ActivityCyberpunkGameEndViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type CyberpunkModel
    self.cyberpunkModel = GameModules.ModelMgr:GetModel(EModelType.CyberpunkModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.gameBtn, self.OnClickGame)

    Event.AddSelfListener(self, NetEvt.cyberGameRankAll, self.OnUpdateRank)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.fnOnCloseClick = nil
    self.fnOnReplayClick = nil
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

--region 注册事件

function M:OnClickClose()
    if self.fnOnCloseClick then
        self.fnOnCloseClick()
    end

    self:Close()
end

function M:OnClickGame()
    CommonHelper.GameFlowLog("activity_pixel_game_again_click")

    if self.fnOnReplayClick then
        self.fnOnReplayClick()
    end

    self:Close()
end

--endregion

--region 网络事件

function M:OnUpdateRank(data, req_data)
    local gameRankAllData = self.cyberpunkModel:GetGameRankAllData()
    local uiElemsBinder = self.uiElemsBinder
    for i = 1, 3 do
        local scoreName = uiElemsBinder.names[i]
        local scoreText = uiElemsBinder.scores[i]
        local info = gameRankAllData[i]
        if info then
            local colorStr = info.userId ~= self.userId and "%s" or "<color=#FFF04D>%s</color>"

            local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend, info)
            local playerName = string.format(colorStr, show_nick_name)
            UIHelper.SetCommNameTagShow(scoreName, self.uiResLoaderCmptCache, playerName, info.userTag, EnumDefine.NameTagLayoutType.Mid)

            scoreText.text = string.format(colorStr, info.score)
        end
    end
end

--endregion

function M:OnShow(finalScore, fnOnCloseClick, fnOnReplayClick)
    self.fnOnCloseClick = fnOnCloseClick
    self.fnOnReplayClick = fnOnReplayClick

    local uiElemsBinder = self.uiElemsBinder
    self.finalScore = finalScore
    uiElemsBinder.scoreText.text = finalScore
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.userId = playerModel:GetUserID()
    self.cyberpunkModel:cyberGameRankAll()
end

return M
