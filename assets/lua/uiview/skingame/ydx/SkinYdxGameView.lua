--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/11/13 14:47:37
    Comment     : 元道雪皮肤游戏
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SpineRhythm  = require "UIView/SkinGame/Ydx/SpineRhythm"
local M = class(UIViewBase)

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.spineRhythm = SpineRhythm.new(uiElemsBinder,uiElemsBinder.rhythmNode,self)
    self.origin_local_pos = nil
    self.origin_local_scale = nil
    self.trigger_skeleton = self.trigger_skeleton
    self.go = nil
end

function M:OnShow(elemsBinder)
    local go = elemsBinder.go
    self.go = go
    self.origin_local_pos = go.transform.localPosition
    self.origin_local_scale = go.transform.localScale 
    go.transform.localPosition = Vector3.New(-1919,-907,0)
    go.transform.localScale = Vector3.New(1,1,1)
    self.spineRhythm:SetSpineBinder(elemsBinder)
    self.spineRhythm:GameStart()
    CommonHelper.GameFlowLog("skin_ur_yuandaoxue_hua_click")
    Event.Brocast(InternalEvt.hide_hall_vice_role,true)
end
--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.exitBtn, self.OnClickClose)
    Event.AddSelfListener(self, InternalEvt.skin_game_trigger, self.OnSkinGameTrigger)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    Event.Brocast(InternalEvt.hide_hall_vice_role)
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickClose()
    self.spineRhythm:GameEnd()
    self:Close()
end

function M:OnSkinGameTrigger(is_start,skin_id)
    if not is_start then
        --还原坐标
        local go = self.go
        go.transform.localPosition = self.origin_local_pos
        go.transform.localScale = self.origin_local_scale
        self:Close()
    end
end

function M:RefreshDisplay(boss_hp,player_hp)

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.hp.fillAmount = boss_hp / 90
    for idx,go in ipairs(uiElemsBinder.hearts) do
        local ele = CommonHelper.GetUIElemBinder(go)
        if idx <= player_hp then
            go:SetActive(true)
        else
            ele.animator:Play("HeartAnim")
        end
    end
end

function M:PlayQteSuccess()

end

function M:Stop()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
