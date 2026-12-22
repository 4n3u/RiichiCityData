local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local M = class(UIViewBase);
local language_idx_to_type = {
    [1] = LanguageType.Japanese,
    [2] = LanguageType.English,
    [3] = LanguageType.ChineseTraditional,
    [4] = LanguageType.ChineseSimplified,
    [5] = LanguageType.Korean,
}
function M:ctor( ... )
    self.select_idx = 1;
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self:GetCurLan()
    self.language_comp = MultiToggleComp.new(self.uiElemsBinder.lanList, self.select_idx, nil, self.OnLanguageSelect, self)
end

function M:OnShow()
    --Stove
    if  not csharp.Application.isMobilePlatform and AppInfo.Channel ~= ChannelName.stove then
        self.uiElemsBinder.lanList[5]:SetActive(false)
    else
        self.uiElemsBinder.lanList[5]:SetActive(true)
    end
end

function M:GetCurLan()
    local select_language = LocalizationUtil.GetLanguage()
    self.select_idx = 1
    for _, lan in ipairs(language_idx_to_type) do
        if lan == select_language then
            self.select_idx = _
            break
        end
    end
end

function M:OnLanguageSelect(idx, pre_select_idx)
    LocalizationUtil.ChangeLanguage(language_idx_to_type[idx])
    LocalizationUtil.SetChangType(1)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.lanCloseBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()

end

return M;