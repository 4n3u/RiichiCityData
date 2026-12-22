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
    self.bagPackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.call_back = nil
end

function M:OnShow(call_back)
    self.call_back = call_back
    self:RefreshBaseInfo()
end

function M:RefreshBaseInfo()
    local uiElemsBinder = self.uiElemsBinder
    local game_data = self.moGameModel:GetGameData()
    if game_data == nil then
        return
    end
    uiElemsBinder.before.text = game_data.rollDiceCostPower
    uiElemsBinder.after.text = 1
    uiElemsBinder.subTitle.text = string.format(i18NStr.act_mor_sugoroku_stamina_text2,game_data.rollDiceCostPower)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.cancelBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.okBtn,self.OnClickOk)
    UITools.AddSelfClickHandle(self,uiElemsBinder.icon.gameObject,self.OnClickGoods)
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

function M:OnClickClose()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk(go,item_info)
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    local game_data = self.moGameModel:GetGameData()
    if game_data == nil then
        return
    end
    --是否足够
    local cur_num = self.bagPackModel:GetItemNum(EnumDefine.ItemID.LoveValue)
    if cur_num >= game_data.rollDiceCostPower then
        if self.call_back then
            self.call_back()
        end
        self:OnClickClose()
    else
        local is_ex_time = false
        local act_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.RainMem)
        if act_data then
            local cur_time = act_data.currentTime
            local pass_time = Time.realtimeSinceStartup - act_data.recv_time
            if cur_time + pass_time >= act_data.endTime then
                is_ex_time = true
            end
        end
        if is_ex_time then
            CommonHelper.ShowTips(i18NStr.act_mor_hint_llp_2)
        else
            local tip = i18NStr.act_mor_hint_llp
            CommonHelper.ShowConfirm(tip,function ()
                self:OnClickClose()
                UIHelper.ShowView(UIViewDef.Matching,false,4)
            end)
        end
    end
end

function M:OnClickGoods(go)
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    local id = 10052
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.act_mor_sugoroku_stamina_text1
    uiElemsBinder.tipTxt.text = DateUtil.TransLocalTimeByStr(i18NStr.act_mor_sugoroku_stamina_text3)
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_OK
    uiElemsBinder.cancelTxt.text = i18NStr.COMMON_NAME_QUXIAO
end

return M
