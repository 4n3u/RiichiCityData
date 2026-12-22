--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/01/02 10:48:42
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.moGameModel = GameModules.ModelMgr:GetModel(EModelType.MOGameModel)
    self.role_id = 0
    self.call_back = nil
end

function M:OnShow(role_id,call_back)
    self.role_id = role_id
    self.call_back = call_back
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_popwin", SoundType.UIBg)
    self:RefreshInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.okBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.call_back then
        self.call_back()
    end
end

--界面销毁
function M:OnDestroy()

end

function M:RefreshInfo()
    local uiElemsBinder = self.uiElemsBinder
    local count = self.moGameModel:GetRoleMemoryNum(self.role_id)
    local cfg = self.moGameModel:GetRoleCfgByRoleId(self.role_id)
    if cfg then
        uiElemsBinder.role.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MiniGameMemoriesOfRain",cfg.head)
        uiElemsBinder.roleName.text = i18NStr[cfg.name]
    end
    uiElemsBinder.collect.text = string.format(i18NStr.act_mor_sugoroku_story_progress,count)

    if uiElemsBinder.icon then
        uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MiniGameMemoriesOfRain",cfg.fragment)
        uiElemsBinder.icon:SetNativeSize()
    end
end

function M:OnClickClose()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.act_mor_sugoroku_e1_text1
    uiElemsBinder.subTitle.text = i18NStr.act_mor_sugoroku_e1_text2
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_OK
end

return M
