
local M = class()

local stateConfig = {
    
    [AILogConsistentState.None] = {
        name   = "ai_study_review_opponets_turn",
        icon   = "righ_icon3",
        bubble = "righ_bubble3",
        i18    = true,
    },
    [AILogConsistentState.Same] = {
        name   = "ai_study_review_same",
        icon   = "righ_icon1",
        bubble = "righ_bubble2",
        i18    = true,
    },
    [AILogConsistentState.Diff] = {
        name   = "ai_study_review_different",
        icon   = "righ_icon2",
        bubble = "righ_bubble1",
        i18    = true,
    },
    [AILogConsistentState.MeButNone] = {
        name   = "--",
        icon   = "righ_icon3",
        bubble = "righ_bubble3",
        i18    = false,
    },
    [AILogConsistentState.Special] = {
        name   = "ai_study_review_special",
        icon   = "righ_icon3",
        bubble = "righ_bubble3",
        i18    = true,
    },
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.state                = nil
    self.binder               = nil
    self.call_back            = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    
end

function M:InitEvent()

    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.stateIcon.gameObject, self.OnClickStateIcon)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

--刷新ai一致与否的表现，新的一版优化需要考虑，是否纳入一致率计算
-- notStats 
function M:SetState(state,notStats)
    
    if notStats == true then --不纳入计算
        state = AILogConsistentState.Special
    end
    self.state = state
    
    local state_cfg = stateConfig[state]
    if state_cfg == nil then
        return
    end
    local elemsBinder = self.elemsBinder
    elemsBinder.stateIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("LogAnalyze",state_cfg.icon)
    elemsBinder.bubble.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("LogAnalyze",state_cfg.bubble)
    if state_cfg.i18 then
        elemsBinder.stateTxt.text = i18NStr[state_cfg.name]
    else
        elemsBinder.stateTxt.text = state_cfg.name
    end
    elemsBinder.stateIcon:SetNativeSize()
end

function M:BindClickStateCall(binder,callback)
    self.binder = binder
    self.call_back = callback
end

function M:OnClickStateIcon()
    if self.call_back then
        self.call_back(self.binder,self.state)
    end
end

function M:UpdateLanguage()
    if self.state then
        local elemsBinder = self.elemsBinder
        local state_cfg = stateConfig[self.state]
        if state_cfg == nil then
            return
        end
        elemsBinder.stateTxt.text = i18NStr[state_cfg.name]
    end
end

function M:Destroy()

end

return M
