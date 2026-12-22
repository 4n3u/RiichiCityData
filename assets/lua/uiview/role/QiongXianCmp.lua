local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)

local UseType = {
    RoleDesc  = 1,
    RoleSound = 2
}

function M:ctor(go,parent,usetype)
    self.go          = go
    self.switch_ele  = {}
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.role_info   = nil
    self.parent      = parent
    self.usetype     = usetype
    self.cur_lan     = "jp"
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    local cacheValue = self.playerModel:GetRoleAudioLanCode(10065)
    if cacheValue == "zh-hk" or cacheValue == "zh" or cacheValue == "chs" or cacheValue == "cn" then
        self.cur_lan = "chs"
    else
        self.cur_lan = "jp"
    end
    UITools.AddSelfClickHandle(self,elemsBinder.switchBtn,self.OnClickSwitch)
    self:RefreshLanName()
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

function M:Refresh(role_info,ignore,recentSkinId)
    if role_info == nil then
        return
    end
    self.role_info = role_info
    if role_info.roleID ~= EnumDefine.SpecialRole.QiongXian then
        self:SetActive(false)
    else
        self:SetActive(true)
    end
    self:RefreshLanName()
end

function M:RefreshLanName()
    local name = self:IsChinese() and i18NStr.ROLE_VOICE_10065_BUTTON_CN or i18NStr.ROLE_VOICE_10065_BUTTON_JP
    self.elemsBinder.callName.text = name
end

function M:GetCurDesCfgId()
    return nil
end

function M:GetSoundSkinId()
    return nil
end

function M:GetSoundModel(model)
    return model
end

function M:GetCurIntro()

    return nil
end

function M:OnClickSwitch()
    if self.role_info == nil then
        return 
    end
    
    local tip = self:IsChinese() and i18NStr.ROLE_VOICE_10065_CHANGE_JP or i18NStr.ROLE_VOICE_10065_CHANGE_CN
    CommonHelper.ShowConfirm(tip,function ()
        --切换爸妈形态
        self.cur_lan = self:IsChinese() and "jp" or "chs"
        self:RefreshLanName()
        self:RefreshAnim()
        self.playerModel:SetRoleAudioLanCode(10065,self.cur_lan)
    end)
end

function M:IsChinese()
    return self.cur_lan == "chs" or self.cur_lan == "cn" or self.cur_lan == "zh-hk" or self.cur_lan == "zh"
end

function M:RefreshAnim()
    if self.elemsBinder.scrollViewAnim then
        self.elemsBinder.scrollViewAnim:Play("") 
        self.elemsBinder.scrollViewAnim:Play("SwitchNode") 
    end
end

function M:UpdateLanguage()
end

return M