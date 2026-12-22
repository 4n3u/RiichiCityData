local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)

local tab_clolors = {
    Color.New(132/255, 74/255, 61/255, 1),
    Color.New(117/255, 142/255, 166/255, 1),
}

local aim_skin_id = 1003502

function M:ctor(go,parent)
    self.go = go
    self.tab_eles = {}
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.switch_tabs = nil
    self.role_info = nil
    self.cur_select = 1
    self.parent = parent
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.switch_tabs = MultiToggleComp.new(elemsBinder.tabs, self.cur_select, tab_clolors, self.OnTabSelect, self)
    for idx,go in pairs(elemsBinder.tabs or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        self.tab_eles[idx] = ele
    end
    self:RefreshLookState()
end

function M:RefreshLookState()
    local elemsBinder = self.elemsBinder
    local is_own = self:CheckIsUnLocked()
    local ele1 = self.tab_eles[1]
    local ele2 = self.tab_eles[2]
    ele1.locked:SetActive(false) 
    if is_own then
        ele2.locked:SetActive(false) 
    else
        ele2.locked:SetActive(true) 
    end
end

function M:CheckIsUnLocked()
    local is_own = self.playerModel:IsOwnSkin(EnumDefine.SpecialRole.RuYueLiSha,aim_skin_id)
    return is_own
end

function M:OnTabSelect(idx,pre_idx)
    if self.cur_select == idx then
        return
    end
    self.cur_select = idx
    if idx == 2 then
        local is_own = self:CheckIsUnLocked()
        if not is_own then
            self.cur_select = 1
            self.switch_tabs:SetSelect(1)
            CommonHelper.ShowTips(i18NStr.ROLE_Kisaragi_Lisa_INFO_LOCK_1)
        else
            self:RefreshAnim()
        end
    else
        self:RefreshAnim()
    end
end

function M:RefreshAnim()
    if self.elemsBinder.scrollViewAnim then
        self.elemsBinder.scrollViewAnim:Play("")
        self.elemsBinder.scrollViewAnim:Play("SwitchNode")
    end
end

function M:SetActive(flag)
    local elemsBinder = self.elemsBinder
    if flag then
        if elemsBinder.scrollViewRtf then
            elemsBinder.scrollViewRtf.sizeDelta = cache_vec3:Set(821.8,655.5,0)
            elemsBinder.scrollViewRtf.anchoredPosition = cache_vec3:Set(401.7,202,0)
        end
    else
        if elemsBinder.scrollViewRtf then
            elemsBinder.scrollViewRtf.sizeDelta = cache_vec3:Set(821.8,753.5,0)
            elemsBinder.scrollViewRtf.anchoredPosition = cache_vec3:Set(401.7,300,0)
        end
    end
    self.go:SetActive(flag)
end

function M:Refresh(role_info,ignore)
   
    if role_info == nil then
        return 
    end
    if role_info.roleID ~= EnumDefine.SpecialRole.RuYueLiSha then
        self:SetActive(false)
    else
        self:SetActive(true)
        self:RefreshLookState()
    end   
end

function M:GetSoundSkinId()
    if self.cur_select == 1 then
        return 0
    else
        return aim_skin_id
    end
end

function M:UpdateLanguage()
    self.switch_tabs:UpdateName({i18NStr.skin_name_src,i18NStr.ROLE_Kisaragi_Awakened})
end

function M:Destroy()

end

return M