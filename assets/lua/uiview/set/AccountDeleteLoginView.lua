local UIViewBase = require "Modules/UIView/UIViewBase"

---@class AccountDeleteLoginView : UIViewBase
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class AccountDeleteLoginViewBinder
---@field closeBtn ButtonAnimation
---@field animator UnityEngine.Animator
---@field mask UnityEngine.GameObject
---@field titleTxt UnityEngine.UI.Text
---@field startBtn ButtonAnimation
---@field cancleBtn ButtonAnimation
---@field startBtnTxt UnityEngine.RectTransform
---@field cancleBtnTxt UnityEngine.RectTransform
function M:OnBindVariable()
    ---@type AccountDeleteLoginViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(callback)
    self.callback = callback
    self.opType = 0
    local uiElemsBinder = self.uiElemsBinder
    ---@type SDKModel
    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    uiElemsBinder.contentTxt1.text = string.format("%s:%s\n%s:%s", "UID", sdkModel.userID, i18NStr.SET_ACCOUNT_INFO_NICKNAME, sdkModel.nickname)
    uiElemsBinder.contentTxt2.text = string.format(i18NStr.ACCOUNT2_DELETE_ATTENTION_1, DateUtil.Date("%Y-%m-%d %H:%M:%S", sdkModel.accountTimeStart),
            DateUtil.Date("%Y-%m-%d %H:%M:%S", sdkModel.accountTimeEnd))
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.cancleBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.startBtn, self.OnClickStartBtn)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.titleTxt.text = i18NStr.ACCOUNT2_DELETE_ATTENTION_TITLE
    uiElemsBinder.startBtnTxt.text = i18NStr.ACCOUNT2_DELETE_ATTENTION_BUTTON_1
    uiElemsBinder.cancleBtnTxt.text = i18NStr.ACCOUNT2_DELETE_ATTENTION_BUTTON_2
    uiElemsBinder.contentTxt3.text = i18NStr.ACCOUNT2_DELETE_ATTENTION_2
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
    if self.opType == 1 then
        if self.callback then
            self.callback()
        end
    else
        ServerConnecter.StopConnect()
        Event.Brocast(InternalEvt.on_login_switch)
    end
end

function M:OnClickStartBtn()
    self.opType = 1
    self:OnClickClose()
end

return M
