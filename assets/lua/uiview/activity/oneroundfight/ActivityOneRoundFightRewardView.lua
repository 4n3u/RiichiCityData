local UIViewBase = require "Modules/UIView/UIViewBase"

---@class ActivityOneRoundFightRewardView : UIViewBase
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityOneRoundFightRewardViewBinder
---@field activityOneRoundFightRewardView UnityEngine.GameObject
---@field btnSure UnityEngine.GameObject
---@field btnScreenshot UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ActivityOneRoundFightRewardViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.viewUiElemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.activityOneRoundFightRewardView)
end

function M:OnShow(data, back_handler)
    self.back_handler = back_handler
    self.resultData = data;
    SoundManager.Play("superjackpot", SoundType.UI)
    local award = data.itemList[1]
    if award ~= nil then
        self.viewUiElemsBinder.rewardIcon.sprite = UIHelper.LoadCostIcon(award.itemID, self.uiResLoaderCmptCache)
        self.viewUiElemsBinder.rewardIcon:SetNativeSize()
        self.viewUiElemsBinder.rewardCount.text = award.num
    end

    if data.sizeType == EnumDefine.HuSizeType.YiMan then
        SoundManager.Play("jackpot", SoundType.UI)
    elseif data.sizeType == EnumDefine.HuSizeType.TwoYiMan then
        SoundManager.Play("superjackpot", SoundType.UI)
    end

    self.viewUiElemsBinder.imgJackpot:SetActive(data.sizeType == EnumDefine.HuSizeType.YiMan)
    self.viewUiElemsBinder.imgSuperJackpot:SetActive(data.sizeType == EnumDefine.HuSizeType.TwoYiMan)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.btnSure, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.btnScreenshot, self.OnClickScreenshot)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.back_handler then
        self.back_handler()
        self.back_handler = nil
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickScreenshot()
    CommonHelper.CaptureScreenshot()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    self.uiElemsBinder.textSure.text = i18NStr.ACHIEVE_BAT_011
end

return M
