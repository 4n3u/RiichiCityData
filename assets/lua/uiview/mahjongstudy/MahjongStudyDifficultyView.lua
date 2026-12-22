--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/21 14:31:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.mahjongStudyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.call_back = nil
    self.reduce_num = 1
end

function M:OnShow(content,reduce_num,call_back)
   local uiElemsBinder = self.uiElemsBinder
   local less_num = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AiLogCoin)
   uiElemsBinder.contentTxt.text = content
   self.reduce_num = reduce_num
   uiElemsBinder.lessNum.text = less_num
   uiElemsBinder.reduce.text = string.format("-%s",reduce_num)
   self.call_back = call_back
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefershView)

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

function M:RefershView()
    local less_num = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AiLogCoin)
    self.uiElemsBinder.lessNum.text = less_num
end

function M:OnClickOk()
    local less_num = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AiLogCoin)
    local cost_num = self.reduce_num
    if less_num >= cost_num then
        if self.call_back then
            self.call_back()
            self:OnClickClose()
        end
    else
        UIHelper.ShowView(UIViewDef.AILogPop)
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
   local uiElemsBinder = self.uiElemsBinder
   uiElemsBinder.title_txt.text = i18NStr.PROMPT_TITLE
   uiElemsBinder.lessTxt.text = i18NStr.ai_study_popup_text
   uiElemsBinder.ok_txt.text = i18NStr.ai_study_academy_exercise_btn_start
   uiElemsBinder.contentTxt2.text = i18NStr.ai_study_academy_crystal_popup_text
end

return M
