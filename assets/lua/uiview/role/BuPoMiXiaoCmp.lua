local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)

local UseType = {
    RoleDesc = 1,
    RoleSound = 2
}

local idx_2_cfg = {
    [1] = {id = 10057,belong = {0,1005701,1005703}},
    [2] = {id = 10057001,belong = {0,1005701,1005703}},
    [3] = {id = 1005702,belong = {1005702}}
}

function M:ctor(go,parent,usetype)
    self.go = go
    self.switch_ele = {}
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    ---@type PlayerModel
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
                lock = not self.playerModel:IsOwnSkin(EnumDefine.SpecialRole.MiXiao,skin_id)
                if lock == false then
                    break
                end
            end
        end
        if lock then
            if idx == 3 then
                CommonHelper.ShowTips(i18NStr.ROLE_YAYOI_INFO_LOCK_1)
            end
            self.switch_tabs:SetSelect(self.cur_select)
        else
            self.cur_select = idx
            if self.usetype == UseType.RoleDesc then
                self.parent:UpdateRoleInfo(self.role_info)
            end
            self:RefreshAnim()
        end
        self:RefreshCallDisplay()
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
    if role_info.roleID ~= EnumDefine.SpecialRole.MiXiao then
        self.cur_select = 1
        self:SetActive(false)
        return
    end

    self:SetActive(true)

    if ignore ~= true then
        local select = 1
        if role_info.recentSkinId == 1005702 then
            select = 3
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
    if elemsBinder.callName == nil or elemsBinder.switchBtn == nil then
        return
    end
    if self.role_info == nil or not self.role_info.isOwn or self.cur_select == 3 then
        elemsBinder.switchBtn:SetActive(false)
    else
        local curVoiceModel = self.playerModel:GetMixiaoVoiceModel()
        elemsBinder.switchBtn:SetActive(true)
        local name = curVoiceModel == 0 and i18NStr.ROLE_YAYOI_NAME_2 or i18NStr.ROLE_YAYOI_NAME_5
        elemsBinder.callName.text = name
    end
end


function M:SetActive(flag)
    local elemsBinder = self.elemsBinder

    local width = 0
    local height = 0
    local x = 0
    local y = 0

    if self.usetype == UseType.RoleSound then
        width = 821.8
        x = 401.7

        if flag then
            height = 655.5
            y = 202
        else
            height = 753.5
            y = 300
        end
    elseif self.usetype == UseType.RoleDesc then
        width = 822.4141
        x = 18

        if flag then
            height = 657.50005
            y = 469.06965
        else
            height = 755
            y = 566.5696
        end
    end

    if elemsBinder.scrollViewRtf then
        elemsBinder.scrollViewRtf.sizeDelta = cache_vec3:Set(width,height,0)
        elemsBinder.scrollViewRtf.anchoredPosition = cache_vec3:Set(x,y,0)
    end

    self.go:SetActive(flag)
end

function M:RefreshChangeModel(model)
    self.cur_model = model
    if self.role_info and self.role_info.roleID == EnumDefine.SpecialRole.MiXiao then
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
        return
    end
    local curVoiceModel = self.playerModel:GetMixiaoVoiceModel()
    local curName = curVoiceModel == 0 and i18NStr.ROLE_YAYOI_NAME_2 or i18NStr.ROLE_YAYOI_NAME_3
    curVoiceModel = curVoiceModel == 0 and 1 or 0
    local changeedName = curVoiceModel == 0 and i18NStr.ROLE_YAYOI_NAME_2 or i18NStr.ROLE_YAYOI_NAME_3
    local tip = string.format(i18NStr.ROLE_YAYOI_VOICE_CHANGE_TIPS,curName,changeedName)
    CommonHelper.ShowConfirm(tip,function ()
        --切换形态
        self.playerModel:changeRoleVoiceModel(self.role_info.roleID, curVoiceModel)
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

function M:GetSoundModel(model)
    if self.cur_select == 2 then
        return 1
    else
        return 0
    end
end

function M:GetCurIntro()
    local introId = idx_2_cfg[self.cur_select].id
    return i18NStr["role_intro_" .. introId]
end

function M:UpdateLanguage()
    self.switch_tabs:UpdateName({i18NStr.ROLE_YAYOI_NAME_2,i18NStr.ROLE_YAYOI_NAME_3,i18NStr.ROLE_YAYOI_NAME_4})
end

function M:Destroy()
    Event.RemoveSelfListener(self)

end

return M