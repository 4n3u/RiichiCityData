local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)

local UseType = {
    RoleDesc = 1,
    RoleSound = 2
}

local aim_skin_id = 1004102

local tab_clolors = {
    Color.New(132/255, 74/255, 61/255, 1),
    Color.New(117/255, 142/255, 166/255, 1),
}

local TabConfig = {
    [UseType.RoleDesc] = {
        {
            nameKey = "ROLE_TWINS_DETAILS_TWINS",
            skinId = nil,
            des = 10041,
            intro = 10041,
        },
        {
            nameKey = "ROLE_TWINS_DETAILS_FUJIWARA",
            skinId = 1004102,
            des = 1004102,
            intro = 1004102,
            lookTipsKey = "ROLE_TWINS_INFO_LOCK_1",
        },
    },
    [UseType.RoleSound] = {
        {
            nameKey = "ROLE_TWINS_DETAILS_SHIROKO",
            skinId = nil,
            soundSkinId = 0,
        },
        {
            nameKey = "ROLE_TWINS_DETAILS_KUROKO",
            skinId = nil,
            soundSkinId = 0,
        },
        {
            nameKey = "ROLE_TWINS_DETAILS_FUJIWARA",
            skinId = 1004102,
            soundSkinId = 1004102,
            lookTipsKey = "ROLE_TWINS_INFO_LOCK_1",
        },
    }
}

function M:ctor(go,parent,usetype)
    self.go = go
    self.switch_ele = {}
    self.tab_eles = {}
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.switch_tabs = nil
    self.role_info = nil
    self.cur_select = 1
    self.parent = parent
    self.usetype = usetype
    self.tabConfig = TabConfig[usetype]
    self.cur_model = 1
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
    for i, v in ipairs(self.tabConfig) do
        local eles = self.tab_eles[i]
        local skinId = v.skinId
        local isOwn = skinId == nil or self.playerModel:IsOwnSkin(EnumDefine.SpecialRole.Gemini, skinId)
        eles.locked:SetActive(not isOwn)
    end
end

function M:OnTabSelect(idx)
    if self.cur_select == idx then
        return
    end

    local config = self.tabConfig[idx]
    local skinId = config.skinId
    local isOwn = skinId == nil or self.playerModel:IsOwnSkin(EnumDefine.SpecialRole.Gemini, skinId)

    if isOwn then
        self.cur_select = idx
        if self.usetype == UseType.RoleDesc then
            self.parent:UpdateRoleInfo(self.role_info)
        end
        self:RefreshAnim()
    else
        self.switch_tabs:SetSelect(self.cur_select)
        if config.lookTipsKey then
            CommonHelper.ShowTips(i18NStr[config.lookTipsKey])
        end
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

function M:Refresh(role_info,ignore)
    if role_info == nil then
        return
    end

    self.role_info = role_info
    if role_info.roleID ~= EnumDefine.SpecialRole.Gemini then
        self.cur_select = 1
        self:SetActive(false)
    else
        self:SetActive(true)
        self:RefreshLookState()
    end

    if not ignore then
        self.switch_tabs:SetSelect(self.cur_select)
    end
end

function M:GetCurDesCfgId()
    return self.tabConfig[self.cur_select].des
end

function M:GetSoundSkinId()
    return self.tabConfig[self.cur_select].soundSkinId
end

function M:GetSoundModel(model)
    if self.cur_select == 1 then
        return EnumDefine.RoleModel.White
    else
        return model
    end
end

function M:GetCurIntro()
    local introId = self.tabConfig[self.cur_select].intro
    return i18NStr["role_intro_" .. introId]
end

function M:UpdateLanguage()
    local names = {}
    for i, v in ipairs(self.tabConfig) do
        table.insert(names, i18NStr[v.nameKey])
    end
    self.switch_tabs:UpdateName(names, true)
end

return M