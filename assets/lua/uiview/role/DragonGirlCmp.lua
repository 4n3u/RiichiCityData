local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)

local UseType = {
    RoleDesc = 1,
    RoleSound = 2
}

local idx_2_cfg = {
    [1] = {id = 10024,belong = {0,1002404}},
    [2] = {id = 1002401,belong = {1002401,1002402}},
    [3] = {id = 1002403,belong = {1002403}}
}

function M:ctor(go,parent,usetype)
    self.go = go
    self.switch_ele = {}
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.switch_tabs = nil
    self.role_info = nil
    self.cur_select = 1
    self.parent = parent
    self.usetype = usetype 
    self.cur_model = 1
    self:Init()
end

local single_toggle_colors = {
    [1] = Color.New(1,1,1),
    [2] = Color.New(1,1,1),
}

local tab_clolors = {
    Color.New(132/255, 74/255, 61/255, 1),
    Color.New(117/255, 142/255, 166/255, 1),
}


function M:Init()
    local elemsBinder = self.elemsBinder
    self.switch_tabs = MultiToggleComp.new(elemsBinder.tabs, self.cur_select, tab_clolors, self.OnTabSelect, self)
    if elemsBinder.switchBtn then
        UITools.AddSelfClickHandle(self,elemsBinder.switchBtn,self.OnClickSwitch)
    end
end

function M:OnTabSelect(idx)
    if self.cur_select ~= idx then
        local lock = false
        local cfg = idx_2_cfg[idx]
        for k,skin_id in pairs(cfg.belong or {}) do
            if skin_id == 0 then
                if lock == false then
                    break
                end
            else
                lock = not self.playerModel:IsOwnSkin(EnumDefine.SpecialRole.LongGirl,skin_id)
                if lock == false then
                    break
                end
            end
        end
        if lock then
            if idx == 3 then
                CommonHelper.ShowTips(i18NStr.ROLE_YUZO_INFO_LOCK_2)
            elseif idx == 2 then
                local skin_name = i18NStr.skin_name_1002402 or ""
                local tip = string.format(i18NStr.ROLE_YUZO_INFO_LOCK_1,skin_name)
                CommonHelper.ShowTips(tip)
            end
            self.switch_tabs:SetSelect(self.cur_select)
        else
            self.cur_select = idx
            if self.usetype == UseType.RoleDesc then
                self.parent:UpdateRoleInfo(self.role_info)
            end
            self:RefreshAnim()
        end
    end
end

function M:RefreshAnim()
    if self.elemsBinder.scrollViewAnim then
        self.elemsBinder.scrollViewAnim:Play("") 
        self.elemsBinder.scrollViewAnim:Play("SwitchNode") 
    end
end


function M:Refresh(role_info,ignore)
    local elemsBinder = self.elemsBinder
    if role_info == nil then
        return
    end
    self.role_info = role_info
    self.cur_model = role_info.model
    if role_info.roleID ~= EnumDefine.SpecialRole.LongGirl then
        elemsBinder.go:SetActive(false)
        self.cur_select = 1
        if self.usetype == UseType.RoleSound then
            if elemsBinder.scrollViewRtf then
                elemsBinder.scrollViewRtf.sizeDelta = cache_vec3:Set(821.8,753.5,0)
                elemsBinder.scrollViewRtf.anchoredPosition = cache_vec3:Set(401.7,300,0)
            end
        elseif self.usetype == UseType.RoleDesc then
            if elemsBinder.scrollViewRtf then
                elemsBinder.scrollViewRtf.sizeDelta = cache_vec3:Set(822.4141,755,0)
                elemsBinder.scrollViewRtf.anchoredPosition = cache_vec3:Set(18,566.5696,0)
            end
        end
        return
    end

    if self.cur_model == 0 then
        self.cur_model = EnumDefine.RoleModel.Father
        Event.Brocast(InternalEvt.local_change_role_model,self.cur_model)
    end

    elemsBinder.go:SetActive(true)
    if self.usetype == UseType.RoleSound then
        if elemsBinder.scrollViewRtf then
            elemsBinder.scrollViewRtf.sizeDelta = cache_vec3:Set(821.8,655.5,0)
            elemsBinder.scrollViewRtf.anchoredPosition = cache_vec3:Set(401.7,202,0)
        end
    elseif self.usetype == UseType.RoleDesc then
        if elemsBinder.scrollViewRtf then
            elemsBinder.scrollViewRtf.sizeDelta = cache_vec3:Set(822.4141,657.50005,0)
            elemsBinder.scrollViewRtf.anchoredPosition = cache_vec3:Set(18,469.06965,0)
        end
    end

    if ignore ~= true then
        local select = 3
        for idx,v in pairs(idx_2_cfg or {}) do
            for k,skin_id in pairs(v.belong or {}) do
                if skin_id == role_info.recentSkinId then
                    select = idx
                end
            end
        end
        self.cur_select = select
        self.switch_tabs:SetSelect(self.cur_select)
        elemsBinder.go:SetActive(true)
    end
    
    for idx,go in pairs(elemsBinder.tabs or {}) do
        local target_ele = self.switch_ele[idx]
        if target_ele == nil then
            local ele = CommonHelper.GetUIElemBinder(go)
            self.switch_ele[idx] = ele
            target_ele = ele
        end
        --是否激活
        if target_ele then
            local cfg = idx_2_cfg[idx]
            local lock = false
            for k,skin_id in pairs(cfg.belong or {}) do
                if skin_id == 0 then
                    if lock == false then
                        break
                    end
                else
                    lock = not self.playerModel:IsOwnSkin(role_info.roleID,skin_id)
                    if lock == false then
                        break
                    end
                end
            end
            target_ele.locked:SetActive(lock)
        end
    end
    self:RefreshCallDisplay()
end

function M:RefreshCallDisplay()
    local elemsBinder = self.elemsBinder
    if elemsBinder.callName == nil then
        return
    end
    local name = self.cur_model == EnumDefine.RoleModel.Mother and i18NStr.ROLE_YUZO_TITLE_MOTHER or i18NStr.ROLE_YUZO_TITLE_FATHER
    elemsBinder.callName.text = name
end

function M:RefreshChangeModel(model)
    self.cur_model = model
    if self.role_info and self.role_info.roleID == EnumDefine.SpecialRole.LongGirl then
        self.role_info.model = model
    end
    self:RefreshCallDisplay()
    self:RefreshAnim()
end

function M:OnClickSwitch()    
    if self.role_info == nil then
        return 
    end

    if not self.role_info.isOwn then
        self.cur_model = self.cur_model == EnumDefine.RoleModel.Father and EnumDefine.RoleModel.Mother or EnumDefine.RoleModel.Father
        if self.usetype == UseType.RoleSound then
            Event.Brocast(InternalEvt.local_change_role_model,self.cur_model)
        end
        self:RefreshCallDisplay()
        self:RefreshAnim()
        return
    end
    local call_name = self.cur_model == EnumDefine.RoleModel.Mother and i18NStr.ROLE_YUZO_TITLE_FATHER or i18NStr.ROLE_YUZO_TITLE_MOTHER
    local tip = string.format(i18NStr.ROLE_YUZO_TITLE_CHANGE,call_name)
    CommonHelper.ShowConfirm(tip,function ()
        --切换爸妈形态
        self.cur_model = self.cur_model == EnumDefine.RoleModel.Father and EnumDefine.RoleModel.Mother or EnumDefine.RoleModel.Father
        self.playerModel:updateRoleInfo(self.role_info.roleID, self.role_info.recentSkinId,self.cur_model)
    end)
end

--角色描述用到
function M:GetCurDesCfgId()
    local id = idx_2_cfg[self.cur_select].id
    return id
end

--角色语音用到
function M:GetSoundSkinId()
    local id = idx_2_cfg[self.cur_select].belong[1]
    return id
end

function M:UpdateLanguage()
    self.switch_tabs:UpdateName({i18NStr.ROLE_YUZO_DETAILS_LOLI,i18NStr.ROLE_YUZO_DETAILS_GIRL,i18NStr.ROLE_YUZO_DETAILS_LADY})
end

function M:Destroy()


end

return M